#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('build', 'test', 'dev', 'init')]
    [string]$Phase,
    [switch]$Log
)

$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script in PowerShell on Windows.'
}

# Resolve project-managed tools from this checkout, regardless of its drive.
$toolchain = Join-Path $PSScriptRoot 'windows'
$programFilesX86 = [Environment]::GetFolderPath('ProgramFilesX86')
if (-not $programFilesX86) { $programFilesX86 = $env:ProgramFiles }
$systemDirectory = [Environment]::SystemDirectory

function Write-RunLog([string]$Message) {
    if ($logFile) {
        Add-Content -LiteralPath $logFile -Encoding UTF8 -Value "$([DateTimeOffset]::UtcNow.ToString('o')) $Message"
    }
}

function Read-BootstrapInput([string]$Prompt) {
    Write-RunLog "Waiting for input: $Prompt"
    $answer = Read-Host $Prompt
    if ($null -eq $answer) {
        throw "Input ended while waiting for '$Prompt'. Run window.bat in an interactive terminal or supply the remaining answers."
    }
    $answer.Trim()
}

function Join-ConfiguredPath([string]$Root, [string]$Child) {
    if ($Root) {
        Join-Path $Root $Child -ErrorAction SilentlyContinue
    }
}

function Get-PropertyValue([string]$Path, [string]$Key) {
    $pattern = '^\s*' + [regex]::Escape($Key) + '\s*=\s*(.+)$'
    $match = Select-String -LiteralPath $Path -Pattern $pattern -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($match) {
        $match.Matches[0].Groups[1].Value.Trim()
    }
}

function New-CheckResult($Name, $Status, $Version, $Found, $Expected, $PathCheck) {
    [pscustomobject]@{
        Name = $Name
        Status = $Status
        Version = $Version
        Found = $Found
        Expected = $Expected
        PathCheck = $PathCheck
    }
}

function Add-CheckDetails {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateSet('Required', 'Optional')]
        [string]$Requirement,
        [Parameter(Mandatory, Position = 1)]
        [string]$Impacts,
        [Parameter(Mandatory, ValueFromPipeline)]
        [pscustomobject]$Check
    )

    process {
        $Check | Add-Member -NotePropertyMembers @{ Requirement = $Requirement; Impacts = $Impacts } -PassThru
    }
}

function Get-PathCheck {
    param(
        [string]$Name,
        [string[]]$ExpectedPaths,
        [string[]]$OtherPaths,
        [string]$Command,
        [scriptblock]$ReadVersion = { param($item) $item.VersionInfo.ProductVersion },
        [scriptblock]$HasRequiredFiles = { $true },
        [string]$RequiredVersion,
        [version]$MinimumVersion
    )

    $commandPath = if ($Command) {
        (Get-Command $Command -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    }
    $expected = $ExpectedPaths -join ' or '
    $normalizedExpected = $ExpectedPaths.Replace('/', '\')
    $deniedPath = $null
    foreach ($candidate in @($commandPath) + $OtherPaths + $ExpectedPaths) {
        if (-not $candidate) { continue }
        try {
            $item = Get-Item -LiteralPath $candidate -ErrorAction Stop
        } catch {
            if ($_.CategoryInfo.Category -ne 'ObjectNotFound') { $deniedPath = $candidate }
            continue
        }

        $status = 'Present'
        $version = $null
        try {
            $version = & $ReadVersion $item
            if (-not (& $HasRequiredFiles $item)) {
                $status = 'Incomplete'
            } elseif ($RequiredVersion -and $version -and $version -notmatch $RequiredVersion) {
                $status = 'Version mismatch'
            } elseif ($MinimumVersion -and $version) {
                $parsedVersion = $null
                if (-not [version]::TryParse($version, [ref]$parsedVersion)) {
                    $status = 'Unverified'
                } elseif ($parsedVersion -lt $MinimumVersion) {
                    $status = 'Version mismatch'
                }
            }
        } catch {
            $status = 'Unverified'
        }

        if (-not $version) {
            $version = 'Unknown'
            if ($status -eq 'Present') { $status = 'Unverified' }
        }

        $pathCheck = if ($item.FullName -in $normalizedExpected) { 'Expected' } else { 'Different' }
        if ($Command) {
            $pathCheck += if ($item.FullName -eq $commandPath) { ' (PATH)' } else { ' (not on PATH)' }
        }
        return New-CheckResult $Name $status $version $item.FullName $expected $pathCheck
    }

    if ($deniedPath) {
        return New-CheckResult $Name 'Unverified' 'Unknown' $deniedPath $expected 'Unverified'
    }
    New-CheckResult $Name 'Missing' '-' '-' $expected '-'
}

function Get-VisualStudioChecks {
    $vswhere = Join-Path $programFilesX86 'Microsoft Visual Studio/Installer/vswhere.exe'
    $expected = 'Visual Studio 2022 registered install directory'
    $buildToolsImpact = 'Provides the Windows C++ toolchain. The desktop build cannot configure without it.'
    $compilerImpact = 'Compiles the Windows x64 runner. The desktop build stops without it.'
    $instance = $null
    $status = 'Missing'
    try {
        if (Test-Path -LiteralPath $vswhere -PathType Leaf) {
            $result = & $vswhere -version '[17.0,18.0)' -products '*' -all -latest -format json
            if ($LASTEXITCODE -ne 0) { throw 'vswhere query failed.' }
            $instance = $result -join [Environment]::NewLine | ConvertFrom-Json
        }
    } catch {
        $status = 'Unverified'
    }

    if ($instance) {
        $installPath = $instance.installationPath
        $pathCheck = if (Test-Path -LiteralPath $installPath -PathType Container) { 'Expected' } else { 'Missing' }
        $status = if ($instance.isComplete -and $pathCheck -eq 'Expected') { 'Present' } else { 'Incomplete' }
        New-CheckResult 'Visual Studio 2022 / Build Tools' $status $instance.installationVersion $installPath $expected $pathCheck |
            Add-CheckDetails Required $buildToolsImpact
        $versionFile = Join-Path $installPath 'VC/Auxiliary/Build/Microsoft.VCToolsVersion.default.txt'
        $msvcVersion = Get-Content -LiteralPath $versionFile -TotalCount 1 -ErrorAction SilentlyContinue
        if ($msvcVersion) {
            $compiler = Join-Path $installPath "VC/Tools/MSVC/$($msvcVersion.Trim())/bin/Hostx64/x64/cl.exe"
            Get-PathCheck -Name 'MSVC x64 compiler' -ExpectedPaths $compiler |
                Add-CheckDetails Required $compilerImpact
            return
        }
        $status = 'Incomplete'
    } else {
        New-CheckResult 'Visual Studio 2022 / Build Tools' $status '-' '-' $expected '-' |
            Add-CheckDetails Required $buildToolsImpact
    }
    New-CheckResult 'MSVC x64 compiler' $status '-' '-' 'VC/Tools/MSVC within Visual Studio 2022' '-' |
        Add-CheckDetails Required $compilerImpact
}

function Get-WindowsSdkCheck {
    $kits = (Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots' -ErrorAction SilentlyContinue).KitsRoot10
    if (-not $kits) { $kits = Join-Path $programFilesX86 'Windows Kits/10' }
    $include = Join-Path $kits 'Include'
    $versions = Get-ChildItem -LiteralPath $include -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^10\.\d+\.\d+\.\d+$' } |
        Sort-Object { [version]$_.Name } -Descending
    $installed = $versions | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'um/Windows.h') } |
        Select-Object -First 1
    if (-not $installed) { $installed = $versions | Select-Object -First 1 }
    if (-not $installed) {
        New-CheckResult 'Windows SDK' 'Missing' '-' '-' $include '-'
        return
    }
    Get-PathCheck -Name 'Windows SDK' -ExpectedPaths $installed.FullName -ReadVersion { param($item) $item.Name } -HasRequiredFiles {
        param($item)
        (Test-Path -LiteralPath (Join-Path $item.FullName 'um/Windows.h') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $kits "Lib/$($item.Name)/um/x64/kernel32.lib") -PathType Leaf)
    }
}

function Get-FeatureCheck([string]$Name, [string]$FeatureName) {
    $status = 'Unverified'
    try {
        $feature = Get-CimInstance -ClassName Win32_OptionalFeature -Filter "Name='$FeatureName'" -OperationTimeoutSec 5
        $status = switch ($feature.InstallState) {
            1 { 'Enabled' }
            2 { 'Disabled' }
            3 { 'Missing' }
            default { 'Unverified' }
        }
    } catch {
        $status = 'Unverified'
    }
    New-CheckResult $Name $status '-' $FeatureName 'Windows optional feature' 'Managed by Windows'
}

function Get-UbuntuCheck {
    $registrations = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
    $expected = 'Ubuntu on WSL 2 (current Windows account)'
    try {
        $ubuntu = Get-ChildItem -LiteralPath $registrations |
            Get-ItemProperty |
            Where-Object DistributionName -Like 'Ubuntu*' |
            Sort-Object Version -Descending |
            Select-Object -First 1
    } catch {
        if ($_.CategoryInfo.Category -ne 'ObjectNotFound') {
            New-CheckResult 'Ubuntu on WSL' 'Unverified' 'Unknown' $registrations $expected 'Unverified'
            return
        }
    }
    if (-not $ubuntu) {
        New-CheckResult 'Ubuntu on WSL' 'Missing' '-' '-' $expected '-'
        return
    }
    $status = if ($ubuntu.Version -eq 2) { 'Present' } else { 'Version mismatch' }
    $pathCheck = if (Test-Path -LiteralPath $ubuntu.BasePath -PathType Container -ErrorAction SilentlyContinue) {
        'Registered'
    } else {
        $status = 'Unverified'
        'Unverified'
    }
    New-CheckResult 'Ubuntu on WSL' $status "$($ubuntu.DistributionName) (WSL $($ubuntu.Version))" $ubuntu.BasePath $expected $pathCheck
}

function Get-CodeExtensionCheck([string]$Name, [string]$ExtensionId) {
    $extensions = Join-Path $env:USERPROFILE '.vscode/extensions'
    $registrationFile = Join-Path $extensions 'extensions.json'
    $expected = Join-Path $extensions "$ExtensionId-<version>"
    try {
        if (Test-Path -LiteralPath $registrationFile -PathType Leaf) {
            $registered = Get-Content -LiteralPath $registrationFile -Raw | ConvertFrom-Json
            $extension = $registered | Where-Object { $_.identifier.id -eq $ExtensionId } | Select-Object -First 1
            if ($extension) {
                $path = Join-Path $extensions $extension.relativeLocation
                $status = if (Test-Path -LiteralPath (Join-Path $path 'package.json') -PathType Leaf) { 'Present' } else { 'Incomplete' }
                New-CheckResult $Name $status $extension.version $path $expected 'Registered'
                return
            }
        }
    } catch {
        New-CheckResult $Name 'Unverified' 'Unknown' $registrationFile $expected 'Unverified'
        return
    }
    New-CheckResult $Name 'Missing' '-' '-' $expected '-'
}

function Get-AndroidPackageCheck([string]$Name, [string]$Folder, [string]$Marker, [string]$VersionPattern) {
    Get-PathCheck -Name $Name -ExpectedPaths (Join-Path $expectedSdk $Folder) `
        -OtherPaths @(
            Join-ConfiguredPath $configuredSdk $Folder
            Join-Path $expectedSdk $Folder
            Join-Path $defaultSdk $Folder
        ) -RequiredVersion $VersionPattern `
        -ReadVersion { param($item) Get-PropertyValue (Join-Path $item.FullName 'source.properties') 'Pkg.Revision' } `
        -HasRequiredFiles { param($item) Test-Path -LiteralPath (Join-Path $item.FullName $Marker) -PathType Leaf }
}

function Read-NumberSelection([string]$Prompt, [int[]]$AllowedNumbers) {
    do {
        $inputNumbers = Read-BootstrapInput $Prompt
        $valid = $inputNumbers -match '^[0-9]+(?:[\s,;]+[0-9]+)*$'
        $numbers = @()
        if ($valid) {
            foreach ($number in ($inputNumbers -split '[\s,;]+')) {
                $itemNumber = 0
                if (-not [int]::TryParse($number, [ref]$itemNumber) -or $itemNumber -notin $AllowedNumbers) {
                    $valid = $false
                    break
                }
                $numbers += $itemNumber
            }
        }
        if (0 -in $numbers -and $numbers.Count -gt 1) {
            $valid = $false
        }
        if (-not $valid) {
            $allowed = $AllowedNumbers -join ', '
            Write-Host "Choose from $allowed. Separate multiple numbers with commas or spaces." -ForegroundColor Yellow
            Write-RunLog "Rejected number selection. Allowed numbers: $allowed."
        }
    } until ($valid)

    $numbers | Select-Object -Unique
}

$expectedSdk = Join-Path $toolchain 'android/sdk'
$defaultSdk = Join-Path $env:LOCALAPPDATA 'Android/Sdk'
$configuredSdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { $env:ANDROID_SDK_ROOT }

function Get-PhaseChecks([string]$SelectedPhase) {
    switch ($selectedPhase) {
        'build' {
            $flutterCommand = Get-Command flutter.bat -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
            $flutterRoot = if ($flutterCommand) { Split-Path -Parent (Split-Path -Parent $flutterCommand.Source) }
            Get-PathCheck -Name 'Flutter SDK with Dart (3.50.3)' -ExpectedPaths (Join-Path $toolchain 'flutter') `
                -OtherPaths @($flutterRoot, $env:FLUTTER_ROOT) -RequiredVersion '^3\.50\.3$' `
                -ReadVersion {
                    param($item)
                    $metadata = Join-Path $item.FullName 'bin/cache/flutter.version.json'
                    if (Test-Path -LiteralPath $metadata) { (Get-Content -LiteralPath $metadata -Raw | ConvertFrom-Json).frameworkVersion }
                    else { Get-Content -LiteralPath (Join-Path $item.FullName 'version') -TotalCount 1 -ErrorAction SilentlyContinue }
                } -HasRequiredFiles {
                    param($item)
                    (Test-Path -LiteralPath (Join-Path $item.FullName 'bin/flutter.bat') -PathType Leaf) -and
                    (Test-Path -LiteralPath (Join-Path $item.FullName 'bin/cache/dart-sdk/bin/dart.exe') -PathType Leaf)
                } | Add-CheckDetails Required 'Provides Flutter and Dart. Windows and Android app builds cannot start without them.'
            Get-PathCheck -Name 'CMake (3.21+)' -Command cmake.exe `
                -ExpectedPaths (Join-Path $toolchain 'cmake-3.31.8-windows-x86_64/bin/cmake.exe') `
                -OtherPaths @(
                    Join-Path $toolchain 'cmake-3.31.8-windows-x86_64/bin/cmake.exe'
                    Join-Path $env:ProgramFiles 'CMake/bin/cmake.exe'
                    Join-Path $programFilesX86 'CMake/bin/cmake.exe'
                ) `
                -MinimumVersion 3.21 |
                Add-CheckDetails Required 'Runs the project build entry point. The CMake build command is unavailable without it.'
            Get-VisualStudioChecks
            Get-WindowsSdkCheck |
                Add-CheckDetails Required 'Provides Windows headers and libraries. The Windows runner cannot compile or link without them.'

            $jdkPath = if ($env:JAVA_HOME) { Join-ConfiguredPath $env:JAVA_HOME 'bin/java.exe' }
            Get-PathCheck -Name 'Android JDK (17)' -ExpectedPaths (Join-Path $toolchain 'java/jdk-17.0.21.1+2/bin/java.exe') `
                -OtherPaths @(if ($jdkPath) { $jdkPath } else { (Get-Command java.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source }) `
                -RequiredVersion '^17(?:[.+-]|$)' -ReadVersion {
                    param($item)
                    $release = Join-Path $item.Directory.Parent.FullName 'release'
                    $version = Get-PropertyValue $release 'JAVA_VERSION'
                    if ($version) { $version.Trim('"') } else { $item.VersionInfo.ProductVersion }
                } -HasRequiredFiles { param($item) Test-Path -LiteralPath (Join-Path $item.DirectoryName 'javac.exe') -PathType Leaf } |
                Add-CheckDetails Required 'Runs Gradle and compiles Java. The Android APK build cannot start without a compatible JDK.'

            Get-AndroidPackageCheck 'Android SDK command-line tools' 'cmdline-tools/latest' 'bin/sdkmanager.bat' |
                Add-CheckDetails Required 'Manages Android SDK components. CLI setup and license acceptance are unavailable without it.'
            Get-AndroidPackageCheck 'Android SDK Platform API 36' 'platforms/android-36' 'android.jar' |
                Add-CheckDetails Required 'Supplies the Android API 36 compile target. Gradle cannot compile against it if missing.'
            Get-AndroidPackageCheck 'Android SDK Build-Tools 36.0.0' 'build-tools/36.0.0' 'aapt2.exe' '^36\.0\.0$' |
                Add-CheckDetails Required 'Processes Android resources and packages the APK. Those build steps can fail without it.'
            Get-AndroidPackageCheck 'Android NDK 28.2.13676358' 'ndk/28.2.13676358' 'ndk-build.cmd' '^28\.2\.13676358$' |
                Add-CheckDetails Required 'Supplies the Android native toolchain. The configured NDK cannot be resolved if missing.'
            Get-AndroidPackageCheck 'Android Platform-Tools (ADB)' 'platform-tools' 'adb.exe' |
                Add-CheckDetails Required 'Supplies ADB for the Android SDK setup. Flutter Android toolchain checks can fail without it.'
            $licenseFile = 'licenses/android-sdk-license'
            Get-PathCheck -Name 'Android SDK license file' -ExpectedPaths (Join-Path $expectedSdk $licenseFile) `
                -OtherPaths @(
                    Join-ConfiguredPath $configuredSdk $licenseFile
                    Join-Path $expectedSdk $licenseFile
                    Join-Path $defaultSdk $licenseFile
                ) -ReadVersion { 'Not versioned' } -HasRequiredFiles { param($item) $item.Length -gt 0 } |
                Add-CheckDetails Required 'Records SDK license acceptance. Provisioning can stop when Gradle needs more SDK components.'
            Get-UbuntuCheck |
                Add-CheckDetails Required 'Provides the Ubuntu build guest. The Ubuntu build via WSL2 cannot run without it.'
        }
        'test' {
            Get-AndroidPackageCheck 'Android Emulator' 'emulator' 'emulator.exe' |
                Add-CheckDetails Required 'Runs Android virtual devices. Emulator testing is unavailable without it.'
            Get-AndroidPackageCheck 'Android 34 Google APIs x86_64 image' 'system-images/android-34/google_apis/x86_64' 'system.img' |
                Add-CheckDetails Required 'Provides Android API 34 for the test AVD. That AVD cannot boot if the image is missing.'
            Get-AndroidPackageCheck 'Android Platform-Tools (ADB)' 'platform-tools' 'adb.exe' |
                Add-CheckDetails Required 'Connects to test devices. APK installation, logcat and the CMake emulator test need ADB.'
            $expectedAvd = Join-Path $toolchain 'android/avd'
            Get-PathCheck -Name 'Android virtual device (AVD)' -ExpectedPaths $expectedAvd -OtherPaths @(
                $env:ANDROID_AVD_HOME
                Join-ConfiguredPath $env:ANDROID_EMULATOR_HOME 'avd'
                Join-ConfiguredPath $env:ANDROID_USER_HOME 'avd'
                $expectedAvd
                Join-Path $env:USERPROFILE '.android/avd'
            ) -ReadVersion {
                param($item)
                $avd = Get-ChildItem -LiteralPath $item.FullName -File -Filter '*.ini' | Select-Object -First 1
                if ($avd) {
                    $location = Get-PropertyValue $avd.FullName 'path'
                    $config = Join-ConfiguredPath $location 'config.ini'
                    if ($config -and (Test-Path -LiteralPath $config -PathType Leaf)) {
                        Get-PropertyValue $config 'image.sysdir.1'
                    }
                }
            } | Add-CheckDetails Required 'Defines the virtual test device. The emulator test needs a configured AVD.'
            Get-FeatureCheck 'Windows Hypervisor Platform (WHPX)' 'HypervisorPlatform' |
                Add-CheckDetails Required 'Accelerates the x64 Android emulator on Windows. The documented WHPX test setup needs it.'
            Get-PathCheck -Name 'Visual C++ runtime (x64)' -ExpectedPaths (Join-Path $systemDirectory 'vcruntime140.dll') `
                -HasRequiredFiles { param($item) Test-Path -LiteralPath (Join-Path $item.DirectoryName 'msvcp140.dll') -PathType Leaf } |
                Add-CheckDetails Required 'Supplies C++ runtime DLLs. The Windows app may fail to start if it cannot load them.'
            Get-UbuntuCheck |
                Add-CheckDetails Required 'Runs the Ubuntu app on Windows. Testing in the WSL guest needs this distribution.'
            $wslg = Join-Path $env:ProgramFiles 'WSL/wslg.exe'
            Get-PathCheck -Name 'WSLg (Ubuntu GUI)' -ExpectedPaths $wslg |
                Add-CheckDetails Required 'Displays the Ubuntu app in WSL. GUI testing through WSLg is unavailable without it.'
        }
        'dev' {
            Get-PathCheck -Name 'Gitleaks' -Command gitleaks.exe -ExpectedPaths (Join-Path $toolchain 'gitleaks/gitleaks.exe') |
                Add-CheckDetails Required 'Scans staged changes for secrets. The local pre-commit hook blocks commits without it.'
            Get-CodeExtensionCheck 'VS Code Dart' 'Dart-Code.dart-code' |
                Add-CheckDetails Optional 'Adds Dart analysis in VS Code. Dart CLI checks remain available.'
            Get-CodeExtensionCheck 'VS Code Flutter' 'Dart-Code.flutter' |
                Add-CheckDetails Optional 'Adds Flutter run and debug support in VS Code. The Flutter CLI remains available.'
            Get-CodeExtensionCheck 'VS Code C/C++ (native debug)' 'ms-vscode.cpptools' |
                Add-CheckDetails Optional 'Adds native C++ debugging in VS Code. Use another native debugger if absent.'
            Get-CodeExtensionCheck 'VS Code WSL (Ubuntu development)' 'ms-vscode-remote.remote-wsl' |
                Add-CheckDetails Optional 'Opens the workspace in WSL from VS Code. WSL terminal workflows remain available.'
        }
        'init' {
            $gitPaths = @(
                Join-Path $env:ProgramFiles 'Git/cmd/git.exe'
                Join-Path $programFilesX86 'Git/cmd/git.exe'
                Join-Path $env:LOCALAPPDATA 'Programs/Git/cmd/git.exe'
            )
            $git = Get-PathCheck -Name 'Git for Windows' -Command git.exe -ExpectedPaths $gitPaths
            $git | Add-CheckDetails Required 'Clones and manages the repository. Git operations are unavailable without it.'
            $gitBash = $gitPaths | ForEach-Object { Join-Path (Split-Path -Parent (Split-Path -Parent $_)) 'bin/bash.exe' }
            $activeBash = if ($git.Found -ne '-') { Join-Path (Split-Path -Parent (Split-Path -Parent $git.Found)) 'bin/bash.exe' }
            Get-PathCheck -Name 'Git Bash (bundled with Git for Windows)' -ExpectedPaths $gitBash -OtherPaths @($activeBash) |
                Add-CheckDetails Required 'Runs the Windows Git hook scripts. The documented local hook setup requires Bash.'
            $codeCommand = Get-Command code.cmd -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
            $codeExe = if ($codeCommand) { Join-Path (Split-Path -Parent (Split-Path -Parent $codeCommand.Source)) 'Code.exe' }
            Get-PathCheck -Name 'Visual Studio Code' -OtherPaths @($codeExe) -ExpectedPaths @(
                Join-Path $env:LOCALAPPDATA 'Programs/Microsoft VS Code/Code.exe'
                Join-Path $env:ProgramFiles 'Microsoft VS Code/Code.exe'
                Join-Path $programFilesX86 'Microsoft VS Code/Code.exe'
            ) | Add-CheckDetails Optional 'Provides the VS Code editor. You can use another editor if absent.'
            Get-PathCheck -Name 'GitHub CLI' -Command gh.exe -ExpectedPaths @(
                Join-Path $env:ProgramFiles 'GitHub CLI/gh.exe'
                Join-Path $env:LOCALAPPDATA 'Programs/GitHub CLI/gh.exe'
            ) | Add-CheckDetails Optional 'Manages GitHub PRs and releases from the terminal. The web interface remains available.'
        }
    }
}

function Show-PhaseReport([object[]]$Checks) {
    $rows = foreach ($check in $Checks) {
        [pscustomobject]@{
            Number = $check.Number
            Phase = $check.Phase
            Tool = $check.Name
            Requirement = $check.Requirement
            Status = $check.Status
            Version = $check.Version
            Impacts = $check.Impacts
            Found = if ($check.PathCheck -eq '-') {
                $check.Found
            } else {
                $check.Found + [Environment]::NewLine + "Path: $($check.PathCheck)"
            }
            Expected = $check.Expected
        }
    }

    $width = try { $Host.UI.RawUI.WindowSize.Width } catch { 120 }
    if ($width -le 0) { $width = 120 }
    $width = [Math]::Max(48, $width)
    $compact = $width -lt 96
    $showPathsTogether = $width -ge 170
    Write-RunLog "Rendering report: width=$width, paths in main table=$showPathsTogether."
    $statusWidth = if ($compact) { 12 } else { 16 }
    $toolWidth = if ($compact) { [Math]::Min(26, $width - $statusWidth - 26) } else { 25 }
    $identityColumns = @(
        @{ Label = '#'; Expression = 'Number'; Width = 2 }
        @{ Expression = 'Phase'; Width = 8 }
    )
    $columns = $identityColumns + @(
        @{ Expression = 'Tool'; Width = $toolWidth }
        @{ Expression = 'Requirement'; Width = 11 }
        @{ Expression = 'Status'; Width = $statusWidth }
    )
    $impactsWidth = if ($compact) {
        $width - 31
    } elseif ($showPathsTogether) {
        30
    } else {
        $width - $toolWidth - $statusWidth - 45
    }
    $detailColumns = @(
        @{ Expression = 'Version'; Width = 17 }
        @{ Expression = 'Impacts'; Width = $impactsWidth }
    )
    if (-not $compact) {
        $columns += $detailColumns
    }
    $pathSpace = if ($showPathsTogether) { $width - $toolWidth - $statusWidth - $impactsWidth - 47 } else { $width - 14 }
    $foundWidth = [int][Math]::Floor($pathSpace / 2)
    $pathColumns = @(
        @{ Expression = 'Found'; Width = $foundWidth }
        @{ Expression = 'Expected'; Width = $pathSpace - $foundWidth }
    )
    if ($showPathsTogether) {
        $columns += $pathColumns
    }

    $table = $rows | Format-Table -Property $columns -Wrap | Out-String -Stream -Width $width
    foreach ($line in $table) {
        if ($line -match '^ ?(?<number>[0-9]{1,2})\s') {
            $check = $Checks[[int]$Matches.number - 1]
            $color = switch ($check.Status) {
                { $_ -in 'Incomplete', 'Version mismatch' } { 'Red' }
                { $_ -in 'Present', 'Enabled' -and $check.PathCheck -notmatch '^(Different|Missing|Unverified)' } { 'Green' }
                default { 'Yellow' }
            }
            Write-Host $line.TrimEnd() -ForegroundColor $color
        } else {
            Write-Host $line.TrimEnd()
        }
    }

    if ($compact) {
        $rows | Format-Table -Property ($identityColumns + $detailColumns) -Wrap |
            Out-String -Stream -Width $width | ForEach-Object { Write-Host $_.TrimEnd() }
    }
    if (-not $showPathsTogether) {
        $rows | Format-Table -Property ($identityColumns + $pathColumns) -Wrap |
            Out-String -Stream -Width $width | ForEach-Object { Write-Host $_.TrimEnd() }
    }
}

function Invoke-PhasePreview($Report) {
    $phaseName = $Report.Name
    Write-Host "[3/3] Actions for phase $($Report.Number) ($phaseName)" -ForegroundColor Cyan
    Write-Host 'a. Install missing items and reinstall broken items'
    Write-Host 'b. Install missing items only'
    Write-Host 'c. Reinstall everything in this phase'
    Write-Host 'd. Install selected items and reinstall any that already exist'
    do {
        $choice = Read-BootstrapInput "Choose a, b, c, or d for $phaseName"
        if ($choice -notin 'a', 'b', 'c', 'd') {
            Write-Host 'Enter a, b, c, or d.' -ForegroundColor Yellow
            Write-RunLog "Rejected action for $phaseName."
        }
    } until ($choice -in 'a', 'b', 'c', 'd')

    Write-RunLog "Selected action for $($phaseName): $choice."
    if ($choice -eq 'd') {
        $itemNumbers = $Report.Checks.Number
        $selectedItems = Read-NumberSelection -Prompt "Enter item numbers for $phaseName ($($itemNumbers -join ', '))" -AllowedNumbers $itemNumbers
        Write-RunLog "Selected items for $($phaseName): $($selectedItems -join ', ')."
    }

    Write-RunLog "Completed phase $($phaseName): over."
    Write-Output 'over'
}

$logFile = $null
if ($Log) {
    $logDirectory = Join-Path $PSScriptRoot 'logs/windows'
    $null = [IO.Directory]::CreateDirectory($logDirectory)
    $logName = 'bootstrap-{0}-{1}.log' -f [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss-fff'), $PID
    $logFile = Join-Path $logDirectory $logName
    Write-RunLog "Started preview: script=$PSCommandPath; directory=$((Get-Location).Path); PowerShell=$($PSVersionTable.PSVersion); host=$($Host.Name)."
    Write-Host "Log: $logFile" -ForegroundColor Cyan
}

try {
    Write-Host 'Preview: prerequisite checks and action selection.' -ForegroundColor Cyan
    $phases = @('build', 'test', 'dev', 'init')
    $selectedPhases = if ($Phase) {
        $Phase.ToLowerInvariant()
    } else {
        Write-Host 'Select phases to check' -ForegroundColor Cyan
        for ($index = 0; $index -lt $phases.Count; $index++) {
            Write-Host ('{0}. {1}' -f ($index + 1), $phases[$index])
        }
        $phaseNumbers = Read-NumberSelection -Prompt 'Enter phase numbers (1,2,3,4 for all)' -AllowedNumbers (1..$phases.Count)
        foreach ($phaseNumber in $phaseNumbers) {
            $phases[$phaseNumber - 1]
        }
    }
    Write-RunLog "Selected phases: $($selectedPhases -join ', ')."

    $itemNumber = 0
    $reports = @(foreach ($selectedPhase in $selectedPhases) {
        $phaseNumber = [Array]::IndexOf($phases, $selectedPhase) + 1
        Write-RunLog "Checking phase $phaseNumber ($selectedPhase)."
        Write-Host "[1/3] Checking $selectedPhase prerequisites" -ForegroundColor Cyan
        $checks = @(foreach ($check in (Get-PhaseChecks $selectedPhase)) {
            $itemNumber++
            $check | Add-Member -NotePropertyMembers @{ Number = $itemNumber; Phase = "$phaseNumber $selectedPhase" } -PassThru
            if ($logFile) {
                Write-RunLog ("{0}. {1}: {2}; requirement={3}; impacts={4}; version={5}; found={6}; expected={7}; path check={8}" -f
                    $itemNumber, $check.Name, $check.Status, $check.Requirement, $check.Impacts,
                    $check.Version, $check.Found, $check.Expected, $check.PathCheck)
            }
        })
        [pscustomobject]@{ Number = $phaseNumber; Name = $selectedPhase; Checks = $checks }
    })

    Write-Host '[2/3] Report for selected phases' -ForegroundColor Cyan
    Show-PhaseReport @($reports | ForEach-Object { $_.Checks })
    if ('build' -in $selectedPhases -or 'test' -in $selectedPhases) {
        Write-Host 'Ubuntu packages and versions are checked inside the guest. This report reads WSL registration on Windows.'
    }

    $pending = $reports
    while ($pending.Count -gt 0) {
        $phaseNumbersToProcess = if ($reports.Count -eq 1) {
            $reports[0].Number
        } else {
            Write-Host 'Select phases to process' -ForegroundColor Cyan
            foreach ($report in $pending) {
                Write-Host "$($report.Number). $($report.Name)"
            }
            Write-Host '0. Finish (enter by itself)'
            $remainingNumbers = @($pending.Number)
            Read-NumberSelection -Prompt "Enter phase numbers ($($remainingNumbers -join ',') for all remaining, or 0 to finish)" `
                -AllowedNumbers (@(0) + $remainingNumbers)
        }
        if (0 -in $phaseNumbersToProcess) {
            Write-RunLog 'Finished action selection.'
            break
        }

        Write-RunLog "Selected phase numbers to process: $($phaseNumbersToProcess -join ', ')."
        foreach ($phaseNumber in $phaseNumbersToProcess) {
            $report = $pending | Where-Object Number -EQ $phaseNumber
            Invoke-PhasePreview $report
            $pending = @($pending | Where-Object Number -NE $phaseNumber)
        }
    }
    Write-RunLog 'Preview finished.'
} catch {
    Write-RunLog "ERROR $($_.FullyQualifiedErrorId): $($_.Exception.Message)"
    Write-RunLog $_.ScriptStackTrace
    throw
}
