# Thiết lập môi trường phát triển · Development environment setup

| Tiếng Việt | English |
| --- | --- |
| Sau khi clone hoặc fork, dùng hướng dẫn này để chuẩn bị máy và [hướng dẫn build](app-build.md) để chọn đích CMake. Demo mặc định chạy với cuộc gọi mô phỏng. Khi tác vụ cần đầu vào riêng, dùng [hồ sơ cấu hình](configuration.md) tương ứng. | After cloning or forking, use this guide to prepare your workstation and the [build guide](app-build.md) to select a CMake target. The default demo uses simulated calls. When a task needs private inputs, use the matching [configuration profile](configuration.md). |

| Tiếng Việt | English |
| --- | --- |
| Khi dùng chung ổ dữ liệu cho Windows Boot Camp và macOS, theo [hướng dẫn setup Boot Camp](boot-camp-setup.md) để tách SDK, cache và workspace theo hệ điều hành. | When sharing a data volume between Boot Camp Windows and macOS, use the [Boot Camp setup guide](boot-camp-setup.md) to isolate SDKs, caches, and workspaces by operating system. |

<a id="workstation-tool-sources"></a>

## Nguồn cài công cụ trên máy phát triển · Workstation tool sources

| Nền tảng / Platform | Tiếng Việt | English |
| --- | --- | --- |
| Chung / Shared | Ưu tiên CLI của hệ điều hành và gói phù hợp từ store hoặc kho chính thức của hệ điều hành. Xác minh mã gói, nhà phát hành và phiên bản trước khi đưa vào bootstrap. Nếu nguồn đó thiếu gói hoặc phiên bản cần thiết, dùng CLI hay bộ cài chính thức của nhà phát hành. Đây là nguồn cho công cụ trên máy. Dependency khai báo bởi dự án tuân thủ quy tắc GitHub Packages. | Prefer the operating system CLI and a compatible package from the official OS store or repositories. Verify the package ID, publisher, and version before adding it to bootstrap. If that source lacks the package or version required, use the publisher’s official CLI or installer. This covers tools installed on the workstation. Project-declared dependencies follow the GitHub Packages policy. |
| Windows | Khi có đúng gói trên Microsoft Store, dùng `winget install --id <StoreId> --exact --source msstore`. Với thành phần tích hợp Windows, dùng công cụ quản lý tương ứng của Windows. | When Microsoft Store offers the required package, use `winget install --id <StoreId> --exact --source msstore`. For Windows components, use the corresponding Windows management tool. |
| macOS | Dùng `xcode-select --install` cho Command Line Tools và `softwareupdate` cho các bản cập nhật Apple tương ứng. Khi build iOS hoặc macOS cần Xcode đầy đủ, lấy bản phù hợp từ Mac App Store hoặc Apple Developer. | Use `xcode-select --install` for Command Line Tools and `softwareupdate` for the corresponding Apple updates. For iOS or macOS builds requiring full Xcode, obtain a compatible release from the Mac App Store or Apple Developer. |
| Ubuntu | Dùng `apt` cho lệnh tương tác hoặc `apt-get` trong bootstrap với gói từ kho chính thức của Ubuntu. Khi build qua WSL2, dùng kho của bản Ubuntu trong guest. | Use `apt` interactively or `apt-get` in bootstrap for packages from the official Ubuntu repositories. For WSL2 builds, use the repositories of the Ubuntu distribution running in the guest. |

[Microsoft WinGet](https://learn.microsoft.com/en-us/windows/package-manager/winget/install) · [Apple Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools) · [Nguồn tải Xcode / Xcode downloads](https://developer.apple.com/xcode/resources/) · [Ubuntu APT](https://ubuntu.com/server/docs/how-to/software/package-management/)

## Ma trận cài đặt đề xuất · Proposed installation matrix

| Tiếng Việt | English |
| --- | --- |
| Cột là OS máy đang sử dụng. Ô có VM hoặc WSL2 nghĩa là cài bộ công cụ và chạy lệnh trong guest trên cùng máy. `none` nghĩa là không có cách được hỗ trợ trong phạm vi này. Các dòng kiểm thử và phát triển ghi phần cần thêm so với dòng build của cùng đích. | Columns identify the host OS. A VM or WSL2 cell means the tools and commands run inside a guest on the same computer. `none` means no supported route in this scope. Test and development rows list additions to the matching build row. |
| Bộ công cụ theo repo hiện dùng Flutter 3.50.3 kèm Dart và CMake 3.21 trở lên. Android dùng Gradle Wrapper của repo, JDK 17, SDK API 36, Build-Tools 36.0.0 và NDK 28.2.13676358. Cấu hình Android trong bảng dùng Command-Line Tools, Platform-Tools và giấy phép SDK. | The repository uses Flutter 3.50.3 with Dart and CMake 3.21 or later. Android uses the repository Gradle Wrapper, JDK 17, SDK API 36, Build-Tools 36.0.0 and NDK 28.2.13676358. Android setups in the matrix use Command-Line Tools, Platform-Tools, and SDK licenses. |

| install based os | macOS | Windows | Ubuntu |
| --- | --- | --- | --- |
| Build Android | Flutter, CMake, JDK 17, Android SDK | Flutter, CMake, JDK 17, Android SDK | Flutter, CMake, JDK 17, Android SDK |
| Build iOS | Flutter, CMake, Xcode kèm iOS SDK / with iOS SDK | none | none |
| Build Windows | Windows VM đúng kiến trúc / matching ABI, Flutter, CMake, Build Tools 2022, MSVC và Windows SDK trong guest / in guest | Flutter, CMake, Visual Studio Build Tools 2022, workload Desktop C++, MSVC, Windows SDK | KVM/QEMU và Windows VM, Flutter, CMake, Build Tools 2022, MSVC và Windows SDK trong guest / in guest |
| Build macOS | Flutter, CMake, Xcode kèm macOS SDK / with macOS SDK | none | none |
| Build Ubuntu | Ubuntu VM đúng kiến trúc / matching ABI, Flutter, CMake, Clang, Ninja, pkg-config, GTK dev, C++ dev trong guest / in guest | Ubuntu WSL2, Flutter Linux, CMake, Clang, Ninja, pkg-config, GTK dev, C++ dev trong WSL / in WSL | Flutter, CMake, Clang, Ninja, pkg-config, GTK dev, C++ dev |
| Test Android | Android Emulator, AVD/image đúng ABI / matching ABI, ADB, Hypervisor.Framework | Android Emulator, AVD/image đúng ABI / matching ABI, ADB, WHPX | Android Emulator, AVD/image đúng ABI / matching ABI, ADB, KVM |
| Test iOS | Xcode Simulator và iOS runtime / Xcode Simulator and iOS runtime, build cho Simulator / Simulator build | none | none |
| Test Windows | Windows VM ở trên, VC++ runtime nếu thiếu / VM above, VC++ runtime if missing | Chạy `.exe` cùng DLL và data, VC++ runtime nếu thiếu / Run `.exe` with DLLs and data, VC++ runtime if missing | Windows VM ở trên, VC++ runtime nếu thiếu / VM above, VC++ runtime if missing |
| Test macOS | Chạy `.app` trực tiếp / Run `.app` locally | none | none |
| Test Ubuntu | Ubuntu Desktop trong VM, GTK runtime / Ubuntu Desktop in VM, GTK runtime | WSLg và GTK runtime, hoặc Ubuntu Desktop VM để kiểm cả phiên desktop / WSLg and GTK runtime, or Ubuntu Desktop VM for a full desktop session | Môi trường GUI X11/Wayland và GTK runtime / X11/Wayland desktop and GTK runtime |
| Dev Android | Dart/Flutter extension, Flutter debugger, `adb logcat` | Dart/Flutter extension, Flutter debugger, `adb logcat` | Dart/Flutter extension, Flutter debugger, `adb logcat` |
| Dev iOS | Dart/Flutter extension, Xcode và LLDB cho mã native / for native code | none | none |
| Dev Windows | Dart/Flutter và C++ debugger trong Windows VM / in Windows VM | Dart/Flutter và C++ debugger, ví dụ / e.g. VS Code C/C++ | Dart/Flutter và C++ debugger trong Windows VM / in Windows VM |
| Dev macOS | Dart/Flutter extension, Xcode và LLDB cho mã native / for native code | none | none |
| Dev Ubuntu | Dart/Flutter và GDB/LLDB trong Ubuntu VM / in Ubuntu VM | VS Code WSL nếu dùng VS Code, Dart/Flutter và GDB/LLDB trong guest / VS Code WSL if using VS Code, Dart/Flutter and GDB/LLDB in guest | Dart/Flutter và GDB/LLDB |
| Mặc định trước clone / Before cloning | Git, VS Code hoặc editor tương đương / or equivalent editor, shell sẵn có / system shell | Git for Windows, VS Code hoặc editor tương đương / or equivalent editor, PowerShell | Git, VS Code hoặc editor tương đương / or equivalent editor, Bash |

| Tiếng Việt | English |
| --- | --- |
| Git dùng để clone và làm việc với mã nguồn. `gh` là tùy chọn cho PR, xem kết quả Actions, quản lý release và gọi API GitHub từ terminal. Build, chạy app, CMake và hook local không cần `gh`. | Git is used to clone and work with the source. `gh` is optional for PRs, Actions checks, release management, and the GitHub API from the terminal. Builds, app execution, CMake, and local hooks do not require `gh`. |
| Trên Ubuntu, các gói bổ sung cho runner desktop gồm `clang`, `ninja-build`, `pkg-config`, `libgtk-3-dev` và bộ header C++ tương ứng với bản distro, chẳng hạn `libstdc++-12-dev`. | On Ubuntu, desktop runner packages include `clang`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, and the C++ headers for the distribution, such as `libstdc++-12-dev`. |
| Chỉ cài toolchain hoặc hypervisor theo đích đã chọn. Khi tương thích hệ thống tệp, đặt SDK và công cụ portable trong `.toolchains`. Với Boot Camp exFAT, dùng NTFS cho Pub và workspace Android, APFS cho toolchain/workspace Mac, và ext4 trong guest Ubuntu. Gitleaks thuộc bộ kiểm tra đóng góp của repo. | Install toolchains or hypervisors only for selected targets. Keep portable SDKs and tools under `.toolchains` where the filesystem supports them. With Boot Camp exFAT, use NTFS for Pub and Android workspaces, APFS for Mac tools/workspaces, and ext4 inside the Ubuntu guest. Gitleaks is part of the repository contribution checks. |
| Bản Windows hiện đã kiểm thử trên x64. Windows Arm VM trên Mac Apple Silicon cần bộ công cụ và runner tương thích Arm64 trước khi đưa vào nghiệm thu. Với MacBookPro11,3, kiểm tra phiên bản macOS thực tế. Big Sur không đáp ứng yêu cầu Xcode của Flutter hiện tại. | The Windows target has been tested on x64. A Windows Arm VM on Apple Silicon needs Arm64-compatible tooling and runners before acceptance. Check the actual macOS version on MacBookPro11,3. Big Sur does not meet the current Flutter Xcode requirement. |

[Flutter Android](https://docs.flutter.dev/platform-integration/android/setup) · [Flutter Windows](https://docs.flutter.dev/platform-integration/windows/setup) · [Flutter Linux](https://docs.flutter.dev/platform-integration/linux/setup) · [Flutter macOS](https://docs.flutter.dev/platform-integration/macos/setup) · [Flutter iOS](https://docs.flutter.dev/platform-integration/ios/setup) · [Android Emulator](https://developer.android.com/studio/run/emulator-acceleration) · [WSLg](https://learn.microsoft.com/en-us/windows/wsl/tutorials/gui-apps) · [Linux VM trên Mac](https://developer.apple.com/documentation/virtualization/running-gui-linux-in-a-virtual-machine-on-a-mac) · [MacBookPro11,3](https://support.apple.com/en-us/108052) · [Xcode](https://developer.apple.com/xcode/system-requirements/)

## Kiểm soát commit trên máy local · Local commit checks

| Tiếng Việt | English |
| --- | --- |
| Cài [Gitleaks](https://github.com/gitleaks/gitleaks/releases) và dùng Git Bash trên Windows hoặc Bash trên Ubuntu/macOS. Cho scanner vào `PATH` hoặc chạy `git config --local app.gitleaksPath "<đường-dẫn-gitleaks>"`. Sau đó chạy `bash src/app/tooling/git/install_hooks.sh` ở gốc repo. Kiểm tra `.git/hooks/pre-commit` và `.git/hooks/pre-push`. | Install [Gitleaks](https://github.com/gitleaks/gitleaks/releases) and use Git Bash on Windows or Bash on Ubuntu/macOS. Put the scanner on `PATH` or run `git config --local app.gitleaksPath "<gitleaks-path>"`. Run `bash src/app/tooling/git/install_hooks.sh` at the repository root. Verify `.git/hooks/pre-commit` and `.git/hooks/pre-push`. |
| Pre-commit kiểm whitespace, đường dẫn và secret trong phần staged. Pre-push kiểm file bị bỏ qua trong lịch sử sắp gửi và chặn push trực tiếp vào `dev`, `test`, `main`. Hook local bảo vệ thao tác trên checkout đã cài. Các kiểm tra trên GitHub sẽ áp dụng quy định cho cả repo. | Pre-commit checks whitespace, paths, and staged content for secrets. Pre-push checks outgoing history for ignored files and blocks direct pushes to `dev`, `test`, and `main`. Local hooks apply to installed checkouts. GitHub checks will enforce the rules across the repository. |

## Thiết lập môi trường trên laptop Windows · Windows laptop development setup

| Tiếng Việt | English |
| --- | --- |
| Cài Flutter SDK có Dart tương thích với `pubspec.yaml`, Git và CMake từ 3.21. Kiểm tra bằng `flutter doctor -v`, `flutter devices` và `cmake --version`. | Install a Flutter SDK with a Dart version compatible with `pubspec.yaml`, Git, and CMake 3.21 or later. Verify with `flutter doctor -v`, `flutter devices`, and `cmake --version`. |
| Để build Windows native, cài **Visual Studio Build Tools** với workload **Desktop development with C++**, MSVC x64/x86, CMake tools và Windows SDK. Bộ cài cần quyền quản trị. Phiên đã kiểm chứng dùng Build Tools 2022. Xác nhận mục **Visual Studio - develop Windows apps** trong `flutter doctor -v` đã sẵn sàng. [Hướng dẫn Flutter cho Windows](https://docs.flutter.dev/platform-integration/windows/setup) | For a native Windows build, install **Visual Studio Build Tools** with **Desktop development with C++**, MSVC x64/x86, CMake tools, and a Windows SDK. Installation requires administrator privileges. The verified setup uses Build Tools 2022. Verify that **Visual Studio - develop Windows apps** is ready in `flutter doctor -v`. [Flutter Windows setup](https://docs.flutter.dev/platform-integration/windows/setup) |
| Khi Flutter đã nhận bộ công cụ Windows, dùng `-DAPP_PLATFORM=windows` với lệnh CMake trong [hướng dẫn build](app-build.md). Chạy `phone_client.exe` trong thư mục gói có `flutter_windows.dll` và `data/` đi cùng. | Once Flutter recognizes the Windows toolchain, use `-DAPP_PLATFORM=windows` with the CMake command in the [build guide](app-build.md). Run `phone_client.exe` from the bundle directory containing `flutter_windows.dll` and `data/`. |
| Để build và kiểm thử Android, cài Android SDK, Platform-Tools, Command-line Tools và Android Emulator. Dùng JDK 17 cho cấu hình đã kiểm chứng. Chạy `flutter doctor --android-licenses` khi còn giấy phép cần chấp nhận. Dùng `emulator -accel-check` để kiểm tra Windows Hypervisor Platform (WHPX). [Tăng tốc Android Emulator](https://developer.android.com/studio/run/emulator-acceleration) | For Android builds and tests, install the Android SDK, Platform-Tools, Command-line Tools, and Android Emulator. Use JDK 17 for the verified setup. Run `flutter doctor --android-licenses` when SDK licenses still need acceptance. Use `emulator -accel-check` to verify Windows Hypervisor Platform (WHPX). [Android Emulator acceleration](https://developer.android.com/studio/run/emulator-acceleration) |
| Khi có ổ dữ liệu riêng, đặt repo, Flutter SDK, cache `GRADLE_USER_HOME`, `PUB_CACHE` và dữ liệu máy ảo `ANDROID_AVD_HOME` trên ổ đó. Máy đã kiểm chứng sử dụng ổ F cho các đường dẫn này. Chọn ổ phù hợp với máy của bạn. `ANDROID_HOME` trỏ tới Android SDK đã cài. Đặt `ANDROID_AVD_HOME` trước khi tạo AVD để cấu hình và đĩa ghi của AVD nằm đúng ổ. [Biến môi trường Android](https://developer.android.com/tools/variables) | When a separate data drive is available, store the repository, Flutter SDK, `GRADLE_USER_HOME`, `PUB_CACHE`, and `ANDROID_AVD_HOME` on it. The tested workstation uses drive F for these paths. Choose the appropriate drive on your machine. Point `ANDROID_HOME` at the installed Android SDK. Set `ANDROID_AVD_HOME` before creating an AVD so its configuration and writable disks land on the intended drive. [Android environment variables](https://developer.android.com/tools/variables) |
| Kiểm tra dung lượng trống của cả ổ hệ thống và ổ build trước khi bắt đầu. Nếu đặt `TEMP` và `TMP` cho phiên build, chọn thư mục riêng bên ngoài workspace và nơi xuất gói. Trên laptop hạn chế RAM, hoàn tất build trước khi mở trình giả lập hoặc chạy tác vụ nặng trong WSL. | Check free space on both the system and build drives before starting. If you set `TEMP` and `TMP` for the build session, use a dedicated directory outside the workspace and artifact directories. On memory-constrained laptops, finish the build before starting the emulator or a heavy WSL task. |

| Tiếng Việt | English |
| --- | --- |
| Để cài SDK, JDK và AVD mới trên ổ dữ liệu, dùng [quy trình cài lại khi Android chiếm ổ C](kcs/app/android-sdk-avd-on-system-drive.md). Đối chiếu SDK, AVD, cache và phiên bản từng công cụ trước khi chạy bản build đầu. | Use the [Android system-drive recovery procedure](kcs/app/android-sdk-avd-on-system-drive.md) to install a fresh SDK, JDK, and AVD on the data drive. Verify the SDK, AVD, caches, and tool versions before the first build. |

### Kiểm thử Android trên máy ảo · Testing Android in an emulator

| Tiếng Việt | English |
| --- | --- |
| Tạo hoặc chọn AVD kiểu điện thoại với image phù hợp kiến trúc thiết bị. Trên máy Windows x64 này dùng image Android 34 Google APIs x86_64 và tùy chọn Flutter `android-x64`. Xác nhận bằng `adb -s <serial> shell getprop ro.product.cpu.abi` nếu chưa rõ kiến trúc. [Tạo và quản lý AVD](https://developer.android.com/studio/run/managing-avds) | Create or select a phone AVD with the matching system image. This x64 Windows machine uses an Android 34 Google APIs x86_64 image and Flutter's `android-x64` target. When unsure, confirm the ABI with `adb -s <serial> shell getprop ro.product.cpu.abi`. [Create and manage AVDs](https://developer.android.com/studio/run/managing-avds) |
| Chạy lệnh build từ gốc repo. Sau khi máy ảo xuất hiện ở trạng thái `device` trong `adb devices -l`, đợi `adb -s <serial> shell getprop sys.boot_completed` trả về `1` rồi dùng `adb -s <serial> install -r "src/app/build/android/<tên-build>.apk"`. Thay serial và tên APK bằng giá trị thực tế rồi mở ứng dụng trên máy ảo. | Run the build from the repository root. Once the emulator shows as `device` in `adb devices -l`, wait for `adb -s <serial> shell getprop sys.boot_completed` to return `1`, then use `adb -s <serial> install -r "src/app/build/android/<build-name>.apk"`. Substitute the actual serial and APK filename, then open the app on the emulator. |

```powershell
cmake -DAPP_PLATFORM=android "-DAPP_FLUTTER_OPTIONS=--target-platform=android-x64" -P src/app/tooling/cmake/build.cmake
```

### Thu log phiên kiểm thử Android · Capture Android test session logs

```powershell
cmake -DAPP_PLATFORM=android -DAPP_TEST_ANDROID=ON -P src/app/tooling/cmake/build.cmake
```

| Tiếng Việt | English |
| --- | --- |
| Chạy từ gốc repo khi máy ảo đã khởi động xong. `APP_TEST_ANDROID` bật chế độ chạy Flutter debug và ghi log từng phiên vào `src/app/logs/android/`. Tên tệp gồm thời gian UTC và serial của máy ảo. Nhấn `q` rồi Enter để kết thúc phiên và đóng tệp log. | Run from the repository root after the emulator has finished booting. `APP_TEST_ANDROID` runs Flutter in debug mode and records each session under `src/app/logs/android/`. The filename includes a UTC timestamp and the emulator serial. Press `q` and Enter to end the session and close the log file. |
| Nếu có nhiều máy ảo, dùng `-DAPP_ANDROID_EMULATOR=emulator-5556` và thay bằng serial phù hợp. Để mở APK debug đã build, truyền `-DAPP_ANDROID_APK=<đường-dẫn-apk>`. | If several emulators are running, pass `-DAPP_ANDROID_EMULATOR=emulator-5556` with the desired serial. To run an existing debug APK, pass `-DAPP_ANDROID_APK=<apk-path>`. |
| Log nhận đầu ra của phiên Flutter debug kể từ khi chạy lệnh. CMake truyền thư mục đích qua `APP_TEST_LOG_DIR` cho công cụ build nội bộ. Git bỏ qua thư mục log. Chỉ đưa đoạn log đã lọc credential, thông tin nhận dạng thiết bị và dữ liệu nhạy cảm vào Issue, PR hoặc KCS. | The log records Flutter debug session output from the start of the command. CMake passes the destination through `APP_TEST_LOG_DIR` to the internal build tool. Git ignores the log directory. Share only excerpts with credentials, device identifiers, and sensitive data removed in issues, PRs, or KCS articles. |

### Thu log phiên native · Capture native session logs

```sh
cmake -DAPP_PLATFORM=windows -DAPP_TEST=ON -P src/app/tooling/cmake/build.cmake
cmake -DAPP_PLATFORM=ubuntu -DAPP_TEST=ON -P src/app/tooling/cmake/build.cmake
cmake -DAPP_PLATFORM=macos -DAPP_TEST=ON -P src/app/tooling/cmake/build.cmake
cmake -DAPP_PLATFORM=ios -DAPP_TEST=ON "-DAPP_TEST_DEVICE=<device-id>" -P src/app/tooling/cmake/build.cmake
```

| Tiếng Việt | English |
| --- | --- |
| Chạy mỗi lệnh trên máy hoặc guest tương thích. Với iOS, lấy ID thiết bị từ `flutter devices` trên Mac. Các lệnh mở Flutter debug native, thu đầu ra và các mốc Dart entry, call runtime, first frame. Log ở `src/app/logs/windows/`, `linux/`, `macos/` hoặc `ios/`. Android dùng `APP_TEST=ON` hoặc cờ `APP_TEST_ANDROID=ON` hiện có. | Run each command on the compatible host or guest. For iOS, get the device ID with `flutter devices` on Mac. The commands launch a native debug session and record output along with Dart entry, call runtime, and first-frame milestones. Logs are under `src/app/logs/windows/`, `linux/`, `macos/`, or `ios/`. Android accepts `APP_TEST=ON` or the existing `APP_TEST_ANDROID=ON` flag. |
| Dùng `q` rồi Enter để kết thúc phiên. Đây là log phiên khởi chạy bằng CMake. Khi mở gói từ Explorer hoặc Finder, dùng công cụ của hệ điều hành để chẩn đoán nếu tiến trình lỗi trước khi Dart chạy. | Press `q` and Enter to end the session. This captures sessions launched through CMake. When opening a package from Explorer or Finder, use OS diagnostics if the process fails before Dart starts. |
