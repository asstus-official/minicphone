# Bắt đầu trên MacBook dùng Boot Camp · Getting started on a Boot Camp MacBook

| Vị trí / Location | Tiếng Việt | English |
| --- | --- | --- |
| exFAT chung / Shared exFAT | Đặt checkout Git, nguồn và gói đã build trên volume chung. Windows gắn volume này ở `F:`. macOS gắn volume dưới `/Volumes/`. Dùng đường dẫn mount thực tế của từng hệ điều hành. | Put the Git checkout, source, and exported packages on the shared volume. Windows mounts it at `F:`. macOS mounts it under `/Volumes/`. Use the actual mount path on each host. |
| Windows | Vị trí dự kiến cho Flutter, CMake, JDK, Android SDK và cache Gradle là `.toolchains/windows/` ở gốc repo. Cache Pub, thư mục tạm và workspace dùng hồ sơ Windows trên NTFS. | The planned location for Windows Flutter, CMake, JDK, the Android SDK, and the Gradle cache is `.toolchains/windows/` at the repository root. The Pub cache, temporary directory, and workspaces use the Windows profile on NTFS. |
| macOS | Cài Flutter và cache riêng trên APFS. Đặt workspace Flutter/Xcode trên APFS bằng `APP_WORKSPACES_DIR`. SDK Android trên Mac, nếu cần, dùng SDK và AVD của Mac. | Install macOS Flutter and its caches on APFS. Put the Flutter/Xcode workspace on APFS using `APP_WORKSPACES_DIR`. If Android development is needed on Mac, install its macOS SDK and AVD there. |
| Đầu ra / Outputs | CMake phân workspace mặc định theo host và đích. Gói xuất vẫn ở `src/app/build/<đích>/` nên có thể lấy từ cả hai hệ điều hành. Giữ gói có tên theo phiên bản và thời gian build. | CMake separates default workspaces by host and target. Exported packages remain under `src/app/build/<target>/` for access from either system. Keep the versioned and timestamped package names. |
| Git | Dùng một checkout exFAT khi lần lượt boot hai OS. Chọn Gitleaks qua `PATH` của phiên trên từng OS. Root `.gitattributes` giữ LF cho hook shell. | Use the same exFAT checkout when booting one OS at a time. Resolve Gitleaks through each OS session's `PATH`. The root `.gitattributes` keeps shell hooks on LF. |

| Tiếng Việt | English |
| --- | --- |
| Khi đổi hệ điều hành, nạp môi trường của host mới trước. Nếu VS Code cần phân giải package trong checkout dùng chung, chạy `flutter pub get` tại `src/app/` để tạo lại metadata IDE của host đó. Build qua CMake dùng workspace riêng. Đặt đường dẫn Flutter tuyệt đối trong User Settings của VS Code trên từng OS. | When switching OS, load the new host environment first. If VS Code needs packages in the shared checkout, run `flutter pub get` from `src/app/` to regenerate editor metadata for that host. CMake builds use separate workspaces. Put absolute Flutter paths in VS Code User Settings for each OS. |

[Định dạng ổ đĩa của Apple · Apple file-system formats](https://support.apple.com/guide/disk-utility/file-system-formats-dsku19ed921c/mac) · [Flutter hỗ trợ nền tảng · Flutter platform support](https://docs.flutter.dev/platform-integration)

## Windows mới · Fresh Windows setup

| Tiếng Việt | English |
| --- | --- |
| Mở CMD hoặc PowerShell và chạy lệnh bên dưới. Chọn pha **cần kiểm tra** theo số `1` build, `2` test, `3` dev, `4` init. Nhập `1,3` để kiểm tra hai pha hoặc `1,2,3,4` để kiểm tra cả bốn. Dùng `-Phase init` để kiểm tra riêng pha init. | Open CMD or PowerShell and run a command below. Select phases **to check** by number `1` build, `2` test, `3` dev, `4` init. Enter `1,3` to check two phases or `1,2,3,4` to check all four. Use `-Phase init` to check the init phase directly. |
| Khi chuyển gốc repo hoặc đổi ký tự ổ đĩa, giữ `window.bat` và `window.ps1` cùng nhau trong `.toolchains/`. Bạn có thể gọi một trong hai tệp bằng đường dẫn đầy đủ từ thư mục làm việc bất kỳ. Script xác định thư mục công cụ của dự án từ vị trí tệp. | When moving the repository or changing its drive letter, keep `window.bat` and `window.ps1` together in `.toolchains/`. You can call either file by its full path from any working directory. The script locates project tools relative to its own file. |
| Báo cáo chung có `Phase`, `Requirement` và `Impacts`, cùng số thứ tự cho từng công cụ. `Required` áp dụng cho quy trình nêu trong `Impacts`. `Optional` là công cụ hỗ trợ hoặc có phương án thay thế. Trên terminal hẹp, báo cáo dùng cùng số thứ tự giữa các bảng để đối chiếu công cụ, tác động và đường dẫn. | The combined report includes `Phase`, `Requirement`, and `Impacts`, with a unique item number for each tool. `Required` applies to the workflow described in `Impacts`. `Optional` tools support the workflow or have an alternative. In narrow terminals, use the same item number across tables to match checks, impacts, and paths. |
| Sau báo cáo nhiều pha, chọn pha **cần xử lý** bằng số ban đầu. Có thể gõ `3` trước `1`, nhập tất cả các số còn lại, hoặc nhập `0` để kết thúc. Với từng pha xử lý, chọn `a` để cài mục thiếu và cài lại mục hư, `b` để cài mục thiếu, `c` để cài lại cả pha, hoặc `d` để chọn các công cụ theo số trong báo cáo của pha đó. Bản kiểm thử in `over` sau mỗi lựa chọn hợp lệ. | After a report with multiple phases, select the phases **to process** by their original numbers. You can choose `3` before `1`, enter all remaining numbers, or enter `0` to finish. For each phase you process, choose `a` to install missing items and reinstall broken items, `b` to install missing items, `c` to reinstall the entire phase, or `d` to select tools by their item numbers in that phase. The preview prints `over` after each valid selection. |
| Khi cần debug, thêm `-Log`. Script in đường dẫn tệp `.log` trong `.toolchains/logs/windows/` ở gốc repo. Log ghi các pha đã chọn, kết quả kiểm tra với đường dẫn đầy đủ, lựa chọn hợp lệ và lỗi phát sinh. Git bỏ qua tệp log. | To debug a run, add `-Log`. The script prints the path of the `.log` file under `.toolchains/logs/windows/` at the repository root. The log records selected phases, check results with full paths, valid selections, and errors. Git ignores log files. |
| Nếu chính sách PowerShell chặn chạy script, dùng `Set-ExecutionPolicy -Scope Process RemoteSigned` trong terminal đang chạy. Thiết lập này hết hiệu lực khi đóng terminal. | If the PowerShell execution policy blocks the script, use `Set-ExecutionPolicy -Scope Process RemoteSigned` in the current terminal. The setting expires when the terminal closes. |

```bat
.\.toolchains\window.bat
.\.toolchains\window.bat -Phase init
.\.toolchains\window.bat -Log
```

```powershell
& ./.toolchains/window.ps1
& ./.toolchains/window.ps1 -Phase init
```

| Tiếng Việt | English |
| --- | --- |
| Để kiểm tra checkout sạch trước setup, mở đúng thư mục repo. Tạm chọn **Disable (Workspace)** cho **Gradle for Java** và **Language Support for Java** nếu chúng tự import Android khi mở cửa sổ. Bật lại khi cần debug Java/Gradle. Các terminal VS Code đã mở có thể còn giữ biến môi trường cũ của tiến trình cha. | To verify a clean checkout before setup, open the repository folder itself. Temporarily select **Disable (Workspace)** for **Gradle for Java** and **Language Support for Java** if they import Android when the window opens. Re-enable them for Java/Gradle debugging. Existing VS Code terminals may retain the old environment of their parent process. |

[Chính sách PowerShell · PowerShell execution policies](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1)

### Quy trình thủ công đã kiểm chứng trước bootstrap · Previously verified manual setup

| Tiếng Việt | English |
| --- | --- |
| Các bước bên dưới ghi lại lần cài đặt thủ công trước đây và bố cục bộ công cụ cạnh repo được dùng trong lần đó. | The steps below record an earlier manual installation and the sibling toolchain layout used at the time. |

| Tiếng Việt | English |
| --- | --- |
| Cài Git for Windows và GitHub CLI để clone. Với đích Windows native, cài Visual Studio Build Tools 2022 với workload Desktop development with C++, MSVC x64/x86 và Windows SDK. Bước này cần quyền quản trị. Kiểm tra bằng `flutter doctor -v` sau khi cài Flutter. | Install Git for Windows and GitHub CLI to clone. For Windows native, install Visual Studio Build Tools 2022 with the Desktop development with C++ workload, MSVC x64/x86, and a Windows SDK. This step requires administrator access. Verify with `flutter doctor -v` after installing Flutter. |
| Chạy từ gốc repo. Trong ví dụ, repo là thư mục con của đường dẫn chứa `.toolchains`. Dùng cùng thư mục vì thiết lập và các lệnh build bên dưới dựa vào bố cục này. | Run from the repository root. In this example the repository is next to `.toolchains`. Keep that layout for the setup and build commands below. |

[Git for Windows](https://git-scm.com/download/win) · [GitHub CLI](https://cli.github.com/) · [Flutter Windows setup](https://docs.flutter.dev/platform-integration/windows/setup)

Máy Windows mới cần cài bộ biên dịch bằng PowerShell chạy với quyền quản trị. Dùng trình cài Build Tools 2022 của Microsoft với các thành phần cần cho CMake và Flutter Windows.

On a fresh Windows host, install the compiler from an elevated PowerShell session. Use Microsoft's Build Tools 2022 installer with the components required by CMake and Flutter Windows.

```powershell
$installer = Join-Path $env:TEMP 'vs_BuildTools.exe'
curl.exe --fail --location --output $installer 'https://aka.ms/vs/17/release/vs_BuildTools.exe'
if ($LASTEXITCODE -ne 0) { throw 'Visual Studio Build Tools download failed' }
$signature = Get-AuthenticodeSignature -LiteralPath $installer
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
  throw 'Microsoft installer signature could not be verified'
}
$arguments = @(
  '--passive', '--wait', '--norestart',
  '--add', 'Microsoft.VisualStudio.Workload.VCTools',
  '--add', 'Microsoft.VisualStudio.Component.VC.Tools.x86.x64',
  '--add', 'Microsoft.VisualStudio.Component.VC.CMake.Project',
  '--add', 'Microsoft.VisualStudio.Component.Windows11SDK.26100'
)
$setup = Start-Process -FilePath $installer -ArgumentList $arguments -Wait -PassThru
if ($setup.ExitCode -eq 3010) {
  Write-Output 'Build Tools installed. Restart Windows before continuing.'
} elseif ($setup.ExitCode -ne 0) {
  throw "Visual Studio Build Tools installation failed ($($setup.ExitCode))"
}
```

[Tùy chọn cài Visual Studio · Visual Studio installer options](https://learn.microsoft.com/en-us/visualstudio/install/use-command-line-parameters-to-install-visual-studio?view=vs-2022) · [Thành phần Visual Studio Build Tools · Visual Studio Build Tools components](https://learn.microsoft.com/en-us/visualstudio/install/workload-component-id-vs-build-tools?view=vs-2022)

```powershell
$checkout = (git rev-parse --show-toplevel).Trim().Replace('\','/')
$windows = (Join-Path (Split-Path -Parent $checkout) '.toolchains/windows').Replace('\','/')
$downloads = "$windows/downloads"
$env:TEMP = "$windows/temp"
$env:TMP = $env:TEMP
$nativeState = (Join-Path $env:LOCALAPPDATA 'toolchains/asstus/windows').Replace('\','/')
$env:PUB_CACHE = "$nativeState/cache/pub"
$env:GRADLE_USER_HOME = "$windows/cache/gradle"
New-Item -ItemType Directory -Force -Path $downloads,$env:TEMP | Out-Null

gh repo clone flutter/flutter "$windows/flutter" -- --depth 1 --branch 3.50.3 --single-branch
if ($LASTEXITCODE -ne 0 -or (git -C "$windows/flutter" rev-parse HEAD) -ne '493b58a7f990b9f69491a0116208c713946ece77') {
  throw 'Flutter checkout does not match the expected release'
}

gh release download v3.31.8 --repo Kitware/CMake --pattern cmake-3.31.8-windows-x86_64.zip --dir $downloads
$cmakeZip = "$downloads/cmake-3.31.8-windows-x86_64.zip"
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $cmakeZip).Hash -ne '81aa9964dbabd71fe02e7ec50472fd3ad56138c49944515ece9001efbff8d719') {
  throw 'CMake download or checksum failed'
}
Expand-Archive -LiteralPath $cmakeZip -DestinationPath $windows

gh release download v8.30.1 --repo gitleaks/gitleaks --pattern gitleaks_8.30.1_windows_x64.zip --dir $downloads
$gitleaksZip = "$downloads/gitleaks_8.30.1_windows_x64.zip"
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $gitleaksZip).Hash -ne 'd29144deff3a68aa93ced33dddf84b7fdc26070add4aa0f4513094c8332afc4e') {
  throw 'Gitleaks download or checksum failed'
}
Expand-Archive -LiteralPath $gitleaksZip -DestinationPath "$windows/gitleaks"
```

| Tiếng Việt | English |
| --- | --- |
| Cài SDK Platform API 36, Platform-Tools, Build-Tools 36.0.0 và NDK 28.2.13676358 để build. Các lệnh dưới đây đặt JDK và Android SDK trong vùng Windows, rồi giải nén trực tiếp Build-Tools để xử lý lỗi đã gặp khi SDK Manager dọn thư mục tạm trên F. | Install API 36 SDK Platform, Platform-Tools, Build-Tools 36.0.0, and NDK 28.2.13676358 for builds. The commands below put the JDK and Android SDK in the Windows area and extract Build-Tools directly to handle the temporary directory cleanup error seen with SDK Manager on F. |

| Tiếng Việt | English |
| --- | --- |
| Trên ổ F của máy này, lần tải mới báo `Pub failed to rename directory because access was denied` khi cache Pub nằm trên exFAT. Trước lần gọi Flutter đầu tiên, đặt `PUB_CACHE` trên NTFS để thao tác ghi cache diễn ra trong môi trường Windows. | On this workstation's F volume, a cold download reported `Pub failed to rename directory because access was denied` with the Pub cache on exFAT. Set `PUB_CACHE` on NTFS before the first Flutter invocation so package writes use the Windows filesystem. |

### Cài SDK Android trong Windows · Install the Windows Android SDK

```powershell
$jdkName = 'OpenJDK17U-jdk_x64_windows_hotspot_17.0.21.1_2.zip'
gh release download 'jdk-17.0.21.1+2' --repo adoptium/temurin17-binaries --pattern $jdkName --dir $downloads
$jdkZip = "$downloads/$jdkName"
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $jdkZip).Hash -ne 'eafba0944f777abdc74d5aad16049c9b5a1275b6ce99e2939ba9f7f3e6f08c87') {
  throw 'JDK download or checksum failed'
}
Expand-Archive -LiteralPath $jdkZip -DestinationPath "$windows/java"

$cliZip = "$downloads/commandlinetools-win-15859902_latest.zip"
curl.exe --fail --location --output $cliZip 'https://dl.google.com/android/repository/commandlinetools-win-15859902_latest.zip'
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $cliZip -Algorithm SHA1).Hash -ne 'b9862337a13e2809a5159dc3a08d058091bd59f6') {
  throw 'Android Command-Line Tools download or checksum failed'
}
$stage = "$downloads/android-cli-22"
Expand-Archive -LiteralPath $cliZip -DestinationPath $stage
$sdk = "$windows/android/sdk"
$cli = "$sdk/cmdline-tools/latest"
New-Item -ItemType Directory -Force -Path $cli | Out-Null
Get-ChildItem -LiteralPath "$stage/cmdline-tools" | ForEach-Object {
  Copy-Item -LiteralPath $_.FullName -Destination $cli -Recurse
}
$env:JAVA_HOME = "$windows/java/jdk-17.0.21.1+2"
$env:ANDROID_HOME = $sdk
$env:ANDROID_USER_HOME = "$windows/android/user"
New-Item -ItemType Directory -Force -Path $env:ANDROID_USER_HOME | Out-Null
& "$cli/bin/sdkmanager.bat" "--sdk_root=$sdk" --licenses
if ($LASTEXITCODE -ne 0) { throw 'Android SDK license setup failed' }
& "$cli/bin/sdkmanager.bat" "--sdk_root=$sdk" --install 'platform-tools' 'platforms;android-36' 'ndk;28.2.13676358'
if ($LASTEXITCODE -ne 0) { throw 'Android SDK package installation failed' }

$buildToolsZip = "$downloads/build-tools_r36_windows.zip"
curl.exe --fail --location --output $buildToolsZip 'https://dl.google.com/android/repository/build-tools_r36_windows.zip'
if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath $buildToolsZip -Algorithm SHA1).Hash -ne 'f16ccffd34de8790dede813a6c7d8e2c11a27b50') {
  throw 'Android Build-Tools download or checksum failed'
}
$buildToolsStage = "$downloads/build-tools-36-stage"
Expand-Archive -LiteralPath $buildToolsZip -DestinationPath $buildToolsStage
$target = "$sdk/build-tools/36.0.0"
New-Item -ItemType Directory -Force -Path $target | Out-Null
Get-ChildItem -LiteralPath "$buildToolsStage/android-16" -Force | ForEach-Object {
  Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse
}
& "$cli/bin/sdkmanager.bat" "--sdk_root=$sdk" --list_installed
```

[KCS Android · Android setup incident](kcs/app/android-sdk-avd-on-system-drive.md#sdk-manager-d%E1%BB%ABng-%E1%BB%9F-build-tools--sdk-manager-stops-at-build-tools)

### Nạp môi trường Windows · Load the Windows environment

```powershell
$checkout = (git rev-parse --show-toplevel).Trim().Replace('\','/')
$windows = (Join-Path (Split-Path -Parent $checkout) '.toolchains/windows').Replace('\','/')
$env:FLUTTER_ROOT = "$windows/flutter"
$nativeState = (Join-Path $env:LOCALAPPDATA 'toolchains/asstus/windows').Replace('\','/')
$env:PUB_CACHE = "$nativeState/cache/pub"
$env:GRADLE_USER_HOME = "$windows/cache/gradle"
$env:TEMP = "$windows/temp"
$env:TMP = $env:TEMP
$env:APP_WORKSPACES_DIR = "$windows/workspaces/$(Split-Path -Leaf $checkout)"
$env:JAVA_HOME = "$windows/java/jdk-17.0.21.1+2"
Remove-Item Env:ANDROID_SDK_HOME,Env:ANDROID_PREFS_ROOT,Env:ANDROID_SDK_ROOT -ErrorAction SilentlyContinue
$env:ANDROID_HOME = "$windows/android/sdk"
$env:ANDROID_USER_HOME = "$windows/android/user"
$env:ANDROID_EMULATOR_HOME = $env:ANDROID_USER_HOME
$env:ANDROID_AVD_HOME = "$windows/android/avd"
New-Item -ItemType Directory -Force -Path $env:TEMP,$env:ANDROID_USER_HOME,$env:ANDROID_AVD_HOME | Out-Null
$paths = @(
  "$env:FLUTTER_ROOT/bin"
  "$windows/cmake-3.31.8-windows-x86_64/bin"
  "$windows/gitleaks"
  "$env:JAVA_HOME/bin"
  "$env:ANDROID_HOME/platform-tools"
  "$env:ANDROID_HOME/emulator"
  "$env:ANDROID_HOME/cmdline-tools/latest/bin"
)
$env:Path = (@($paths + ($env:Path -split ';')) | Select-Object -Unique) -join ';'
flutter config --android-sdk "$env:ANDROID_HOME" --jdk-dir "$env:JAVA_HOME"
flutter doctor -v
```

| Tiếng Việt | English |
| --- | --- |
| Khi cấu hình lại trong terminal VS Code đã mở, nạp lại khối trên. Tiến trình cũ có thể vẫn giữ `ANDROID_SDK_HOME` dù đã xóa biến ở cấp người dùng. Lần kiểm chứng Gradle đã báo xung đột giữa `ANDROID_SDK_HOME=C:\Android` và `ANDROID_USER_HOME` mới cho đến khi xóa biến cũ trong phiên. | When reconfiguring from an already open VS Code terminal, reload the block above. The old process can retain `ANDROID_SDK_HOME` after its user-level value is removed. Gradle reported a conflict between `ANDROID_SDK_HOME=C:\Android` and the new `ANDROID_USER_HOME` until the old variable was cleared in the session. |
| Nạp khối trên trong phiên PowerShell của repo sau khi cài các công cụ. Dùng Git Bash chạy lệnh cài hook với Gitleaks trên `PATH`. Máy đang chuyển từ đường dẫn cũ cần bỏ cấu hình `app.gitleaksPath` trong repo nếu giá trị đó là đường dẫn tuyệt đối của Windows cũ. | Load the block above in the repository's PowerShell session after installation. Use Git Bash to install hooks with Gitleaks on `PATH`. When migrating this checkout, clear `app.gitleaksPath` if it points to the old absolute Windows path. |
| Build các đích cần kiểm tra bằng CMake. `APP_WORKSPACES_DIR` theo tên checkout giúp bản clone kiểm chứng và checkout đang làm việc dùng workspace riêng. | Build the targets you need with CMake. Deriving `APP_WORKSPACES_DIR` from the checkout name keeps a verification clone and the working checkout separate. |
| Khi workspace Android nằm trên F, Gradle báo `Cannot snapshot output property 'outputDirectory'` ở bước biên dịch Java. Đặt workspace Android và `TEMP` của phiên build trên NTFS. Android SDK, cache Gradle, mã nguồn và APK xuất ra vẫn ở F. | With the Android workspace on F, Gradle reported `Cannot snapshot output property 'outputDirectory'` during Java compilation. Put the Android workspace and the build session's `TEMP` on NTFS. The Android SDK, Gradle cache, source, and exported APK stay on F. |

```powershell
$gitBash = Join-Path $env:ProgramFiles 'Git/bin/bash.exe'
& $gitBash src/app/tooling/git/install_hooks.sh
$dart = "$env:FLUTTER_ROOT/bin/cache/dart-sdk/bin/dart.exe"
cmake -DAPP_PLATFORM=windows "-DAPP_DART_EXECUTABLE=$dart" -P src/app/tooling/cmake/build.cmake
```

```powershell
$env:APP_WORKSPACES_DIR = "$nativeState/workspaces/$(Split-Path -Leaf $checkout)"
$env:TEMP = "$nativeState/temp"
$env:TMP = $env:TEMP
New-Item -ItemType Directory -Force -Path $env:TEMP | Out-Null
cmake -DAPP_PLATFORM=android "-DAPP_DART_EXECUTABLE=$dart" "-DAPP_FLUTTER_OPTIONS=--target-platform=android-x64" -P src/app/tooling/cmake/build.cmake
```

| Tiếng Việt | English |
| --- | --- |
| Khi cần kiểm thử qua máy ảo, dùng SDK Manager của Windows để cài `emulator` và image API 34 x86_64, rồi tạo AVD trong `ANDROID_AVD_HOME`. Kiểm tra dung lượng sau khi cài image. Lần chạy trước trên máy này cần khoảng 7,2 GiB trống trên F để AVD boot lần đầu. Xem bước thu log và chẩn đoán dung lượng trong KCS. | For emulator tests, use the Windows SDK Manager to install `emulator` and the API 34 x86_64 image, then create an AVD in `ANDROID_AVD_HOME`. Check free space after installing the image. The previous run on this machine needed about 7.2 GiB free on F for first boot. See the KCS for log collection and disk-space diagnostics. |

```powershell
$sdkTools = "$env:ANDROID_HOME/cmdline-tools/latest/bin"
$image = 'system-images;android-34;google_apis;x86_64'
& "$sdkTools/sdkmanager.bat" "--sdk_root=$env:ANDROID_HOME" --install 'emulator' $image
if ($LASTEXITCODE -ne 0) { throw 'Android emulator package installation failed' }
'no' | & "$sdkTools/avdmanager.bat" create avd --name app_api34 --package $image --device pixel_5
```

[KCS kiểm thử AVD · AVD test and diagnostics](kcs/app/android-sdk-avd-on-system-drive.md#build-r%E1%BB%93i-ch%E1%BA%A1y-avd--build-then-run-the-avd)

## Chuyển sang macOS · Switch to macOS

| Tiếng Việt | English |
| --- | --- |
| Boot sang macOS, mở repo dưới `/Volumes/…` rồi kiểm tra `sw_vers`, `uname -m` và `xcodebuild -version`. Flutter 3.50.3 yêu cầu Xcode 15 trở lên và runner macOS của dự án có đích tối thiểu macOS 12. Apple công bố macOS Big Sur 11 là phiên bản mới nhất cho `MacBookPro11,3`. Nếu máy vẫn chạy Big Sur, cần một máy Mac với macOS và Xcode tương thích để tiếp tục kiểm thử hai đích Apple. | Boot macOS, open the repository under `/Volumes/…`, then check `sw_vers`, `uname -m`, and `xcodebuild -version`. Flutter 3.50.3 requires Xcode 15 or newer, and this project's macOS runner targets macOS 12 or newer. Apple lists macOS Big Sur 11 as the newest release for `MacBookPro11,3`. If this machine still runs Big Sur, use a Mac with compatible macOS and Xcode versions to test both Apple targets. |
| Trên máy đáp ứng yêu cầu, chọn Xcode bằng `xcode-select` và chạy `xcodebuild -runFirstLaunch` nếu Xcode mới cài. Chọn gói Flutter x64 khi cài từ archive trên Mac Intel. | On a compatible Mac, select Xcode with `xcode-select` and run `xcodebuild -runFirstLaunch` for a fresh Xcode installation. Choose the x64 Flutter archive on an Intel Mac. |
| Đặt Flutter, Pub cache và workspace trên APFS, ví dụ dưới `$HOME/Library/Developer/toolchains/macos`. Cài CMake và Gitleaks dành cho macOS vào `PATH` của terminal Mac. Kiểm tra Xcode bằng `flutter doctor -v` và chọn simulator trên Mac khi build iOS. | Put Flutter, the Pub cache, and the workspace on APFS, for example under `$HOME/Library/Developer/toolchains/macos`. Install macOS CMake and Gitleaks on the Mac terminal's `PATH`. Check Xcode with `flutter doctor -v` and select a simulator on Mac when building iOS. |

```sh
checkout=$(git rev-parse --show-toplevel)
mac_tools="$HOME/Library/Developer/toolchains/macos"
mkdir -p "$mac_tools"
gh repo clone flutter/flutter "$mac_tools/flutter" -- --depth 1 --branch 3.50.3 --single-branch

export FLUTTER_ROOT="$mac_tools/flutter"
export PUB_CACHE="$mac_tools/cache/pub"
export GRADLE_USER_HOME="$mac_tools/cache/gradle"
export APP_WORKSPACES_DIR="$mac_tools/workspaces/$(basename "$checkout")"
export PATH="$FLUTTER_ROOT/bin:$PATH"

flutter doctor -v
bash src/app/tooling/git/install_hooks.sh
cmake -DAPP_PLATFORM=macos -P src/app/tooling/cmake/build.cmake
cmake -DAPP_PLATFORM=ios "-DAPP_FLUTTER_OPTIONS=--simulator" -P src/app/tooling/cmake/build.cmake
```

[Flutter macOS setup](https://docs.flutter.dev/platform-integration/macos/setup) · [Flutter iOS setup](https://docs.flutter.dev/platform-integration/ios/setup) · [Tương thích Xcode và macOS · Xcode and macOS compatibility](https://developer.apple.com/xcode/system-requirements/) · [Danh sách MacBook Pro của Apple · Apple MacBook Pro model list](https://support.apple.com/en-us/108052)
