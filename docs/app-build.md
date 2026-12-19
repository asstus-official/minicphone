# Ứng dụng Flutter · Flutter application

| Tiếng Việt | English |
| --- | --- |
| `src/app/` là gốc của một app Flutter. `lib/`, `3rd/`, `test/` và `pubspec.yaml` dùng chung cho năm nền tảng. Runner Android và iOS nằm trong `mobile/`. Runner Windows, macOS và Ubuntu nằm trong `desktop/`. Flutter dùng tên `linux/` cho runner Ubuntu. | `src/app/` is the root of one Flutter app. `lib/`, `3rd/`, `test/`, and `pubspec.yaml` are shared across five platforms. Android and iOS runners are under `mobile/`. Windows, macOS, and Ubuntu runners are under `desktop/`. Flutter uses `linux/` for the Ubuntu runner. |
| Đặt phần tích hợp native vào runner tương ứng. Đặt adapter và thư viện dùng chung trong `3rd/`. Chạy kiểm tra Dart và widget test từ thư mục này. | Put native integration in its corresponding runner. Keep shared adapters and libraries under `3rd/`. Run Dart checks and widget tests from this directory. |
| Xem [hướng dẫn thiết lập môi trường phát triển](development-environment.md) để cài toolchain, chọn thiết bị và thu log phiên kiểm thử. | See the [development environment setup guide](development-environment.md) for toolchains, device selection, and test session logs. |
| Dùng [hồ sơ cấu hình ở gốc repo](configuration.md) để cung cấp file riêng và các giá trị môi trường trước khi build. | Use the [repository-root configuration profiles](configuration.md) to supply private files and environment values before building. |

## Bản build theo nền tảng · Platform build artifacts

```sh
cmake -DAPP_PLATFORM=android -P src/app/tooling/cmake/build.cmake
```

| Tiếng Việt | English |
| --- | --- |
| Chạy lệnh trên từ gốc repo bằng CMake 3.21 trở lên. Chọn `APP_PLATFORM` là `android`, `ios`, `windows`, `macos`, `linux` hoặc `ubuntu` (cùng runner Linux). Mặc định build debug. Dùng `-DAPP_BUILD_MODE=release` khi đã có cấu hình phát hành phù hợp. | Run the command from the repository root with CMake 3.21 or newer. Set `APP_PLATFORM` to `android`, `ios`, `windows`, `macos`, `linux`, or `ubuntu` (the same Linux runner). The default is debug. Use `-DAPP_BUILD_MODE=release` when release configuration is available. |
| CMake chuẩn bị workspace riêng ở `build/workspaces/hosts/<host>/<platform>/` với đúng runner Flutter cùng mã dùng chung. Dùng `-DAPP_PREPARE_ONLY=ON` để kiểm tra bước chuẩn bị. Khi Dart SDK nằm ngoài PATH, truyền `-DAPP_DART_EXECUTABLE=<đường-dẫn>`. | CMake prepares a separate workspace under `build/workspaces/hosts/<host>/<platform>/` with the selected Flutter runner and shared code. Use `-DAPP_PREPARE_ONLY=ON` to check preparation. If the Dart SDK is outside PATH, pass `-DAPP_DART_EXECUTABLE=<path>`. |
| Khi cần đặt file trung gian trên ổ khác, đặt biến môi trường `APP_WORKSPACES_DIR` hoặc truyền `-DAPP_WORKSPACES_DIR=<đường-dẫn-tuyệt-đối>`. Tham số CMake có ưu tiên cao hơn biến môi trường. Gói xuất vẫn nằm trong `src/app/build/<platform>/`. | To put intermediates on another drive, set the `APP_WORKSPACES_DIR` environment variable or pass `-DAPP_WORKSPACES_DIR=<absolute-path>`. A CMake argument takes precedence over the environment. Exports still go to `src/app/build/<platform>/`. |
| Truyền tùy chọn Flutter qua `-DAPP_FLUTTER_OPTIONS=...`, phân tách bằng dấu chấm phẩy khi có nhiều tùy chọn. Ví dụ, `-DAPP_FLUTTER_OPTIONS=--simulator` để build iOS simulator trên macOS. | Pass Flutter switches through `-DAPP_FLUTTER_OPTIONS=...`, separated by semicolons for multiple switches. For example, use `-DAPP_FLUTTER_OPTIONS=--simulator` for an iOS simulator build on macOS. |
| Lấy APK từ `build/android/` và gói ứng dụng từ `build/windows/`, `build/macos/`, `build/ios/` hoặc `build/linux/`. | Find APKs in `build/android/` and application archives in `build/windows/`, `build/macos/`, `build/ios/`, or `build/linux/`. |
| File xuất dùng mẫu `YYMMMDD-HHMM-versionNumber` theo giờ của máy chạy lệnh, với tháng tiếng Anh viết hoa. Ví dụ `26DEC12-1525-0.1.0+1.apk`. Phiên bản lấy từ `pubspec.yaml` và áp dụng `--build-name`, `--build-number` nếu có. Khi gom một bản cũ, truyền đúng phiên bản nếu bản đó được build bằng giá trị khác. | Exports use `YYMMMDD-HHMM-versionNumber` in the command host's local time, with uppercase English month names. For example, `26DEC12-1525-0.1.0+1.apk`. The version comes from `pubspec.yaml` with any `--build-name` and `--build-number` overrides. When collecting an older build, pass the corresponding version if its build used different values. |
| Flutter vẫn dùng đường dẫn trung gian của từng runner. Lệnh trên gom APK hoặc đóng gói đủ các file của app sau khi build. Gói iOS cho simulator nằm trong `build/ios/simulator/`. | Flutter retains its runner-specific intermediate paths. The command collects an APK or archives the complete app after building. iOS simulator archives go into `build/ios/simulator/`. |
| Sau khi clone hoặc fork, chạy `bash src/app/tooling/git/install_hooks.sh` từ gốc repo bằng Git Bash hoặc Bash. Hook kiểm tra phần staged và lịch sử sắp push. Cài Gitleaks theo [hướng dẫn thiết lập](development-environment.md). Giữ `pubspec.lock` và các file khai báo runner để người khác tái lập build. | After cloning or forking, run `bash src/app/tooling/git/install_hooks.sh` at the repository root using Git Bash or Bash. The hooks check staged changes and outgoing history. Install Gitleaks using the [environment guide](development-environment.md). Keep `pubspec.lock` and runner declarations for reproducible builds. |

## Ảnh khởi động iOS · iOS launch screen assets

| Tiếng Việt | English |
| --- | --- |
| Thay ảnh trong [LaunchImage.imageset](../src/app/mobile/ios/Runner/Assets.xcassets/LaunchImage.imageset/) để tùy chỉnh màn hình khởi động. Trên macOS, chạy `open src/app/mobile/ios/Runner.xcworkspace` từ gốc repo. Trong Project Navigator, chọn `Runner/Assets.xcassets` và thay ảnh của bộ `LaunchImage`. | Replace the images in [LaunchImage.imageset](../src/app/mobile/ios/Runner/Assets.xcassets/LaunchImage.imageset/) to customize the launch screen. On macOS, run `open src/app/mobile/ios/Runner.xcworkspace` from the repository root. In the Project Navigator, select `Runner/Assets.xcassets` and replace the images in the `LaunchImage` set. |
