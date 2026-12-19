# Cấu hình riêng và thiết lập qua CLI · Private configuration and CLI setup

## Quy tắc Git · Git policy

| Tiếng Việt | English |
| --- | --- |
| Giữ toàn bộ `config/` ngoài Git. Trước khi commit, rà soát file và nội dung sắp đưa vào Git. Chuyển dữ liệu nhạy cảm sang đúng profile và đường dẫn trong `config/`. Với tài liệu, test hoặc lỗi cần chia sẻ, dùng giá trị mẫu hoặc nội dung đã lọc. | Keep the entire `config/` directory out of Git. Before committing, review the staged files and contents. Move sensitive material into the matching profile and path under `config/`. Use placeholders or sanitized material in documentation, tests, and bug reports. |
| Nếu cần lưu cấu hình trên Git remote, chỉ đưa file `config.tar.gpg` ở gốc repo. Nén phần cần chia sẻ thành tar rồi mã hóa bằng GPG với passphrase. Kiểm tra giải mã bằng passphrase trước khi thêm file mã hóa. Giữ các bản tar và file đã giải mã ngoài Git. | If configuration needs to be stored on a Git remote, include only the root `config.tar.gpg` archive. Pack the files that need sharing into a tar archive and encrypt it with a GPG passphrase. Verify decryption with the passphrase before adding the encrypted file. Keep plaintext archives and extracted files out of Git. |
| `config.tar.gpg` được ignore mặc định. Khi cần chia sẻ, chỉ thêm đích danh file đã mã hóa. Trao đổi passphrase qua kênh riêng như trình quản lý mật khẩu. Giữ passphrase ngoài repo, archive, dòng lệnh và log. | `config.tar.gpg` is ignored by default. When sharing is needed, add only that specific encrypted file. Share its passphrase through a separate channel such as a password manager. Keep the passphrase out of the repository, archive, command line, and logs. |
| Hook pre-push hiện kiểm tra tệp bị ignore dưới `src/app/`. Trước commit, rà phần đã stage trên toàn repo bằng `git diff --cached` và kiểm tra cả tệp đính kèm trước khi chia sẻ Issue hoặc PR. Khi bổ sung kiểm tra Git ở cấp repo, giữ ngoại lệ dành riêng cho `config.tar.gpg` đã xác minh mã hóa. | The current pre-push hook checks ignored files under `src/app/`. Before committing, review staged content across the repository with `git diff --cached`. Review attachments before sharing them in an issue or PR. When adding repository-wide Git checks, preserve the exception for `config.tar.gpg` after its encryption has been verified. |

## Cấu trúc theo môi trường và đường dẫn · Layout by profile and path

```text
repo/
├── src/
│   └── app/
│       ├── mobile/
│       │   ├── android/
│       │   └── ios/
│       ├── desktop/
│       │   ├── macos/
│       │   ├── linux/
│       │   └── windows/
│       └── tooling/cmake/
└── config/
    ├── dev/
    │   ├── values.env
    │   └── src/app/mobile/
    │       ├── android/app/google-services.json
    │       └── ios/Runner/GoogleService-Info.plist
    ├── test/
    │   └── values.env
    └── release/
        └── values.env
```

| Tiếng Việt | English |
| --- | --- |
| Cây trên minh họa bố cục đích. `config/` là nguồn cấu hình riêng cho phát triển, build và vận hành. Mỗi người hoặc CI tạo các profile cần dùng. `dev`, `test` và `release` là ví dụ về profile cấu hình. | The tree illustrates the target layout. `config/` is the private configuration source for development, builds, and operations. Contributors and CI create the profiles they need. `dev`, `test`, and `release` are example configuration profiles. |
| Với đầu vào cho runner, đặt dưới `config/<profile>/src/<dự-án>/` và giữ các thư mục con tương ứng với nơi dùng. Ví dụ, `config/dev/src/app/mobile/android/app/google-services.json` thuộc Android runner. Bước chuẩn bị CMake sao chép tệp vào `android/app/google-services.json` bên trong workspace Android khi cấu hình này được tích hợp. | Put runner inputs under `config/<profile>/src/<project>/` and mirror the folders where they are used. For example, `config/dev/src/app/mobile/android/app/google-services.json` belongs to the Android runner. CMake preparation copies it to `android/app/google-services.json` inside the Android workspace once this integration is implemented. |
| Với giá trị đơn lẻ, dùng **một `config/<profile>/values.env`** cho mỗi profile, mỗi dòng theo dạng `KEY=value`. Nhóm key theo tiền tố dự án, hiện tại là `APP_`. Chọn profile từ CLI hoặc CI trước khi đọc file giá trị. Profile cấu hình được chọn độc lập với nhánh Git và kênh nội dung Blue/Green. | Store scalar values in **one `config/<profile>/values.env`** per profile, one `KEY=value` entry per line. Group keys by project prefix, currently `APP_`. Select the profile through the CLI or CI before reading its values. Config profiles are selected independently of Git branches and Blue/Green content channels. |
| Lưu mẫu không chứa giá trị thật cạnh công cụ thiết lập trong `src/app/tooling/`. Khai báo tên, profile, nền tảng, đích và điều kiện bắt buộc cho từng file hoặc key. Với đầu ra sinh từ `.env`, khai báo cả mẫu và định dạng đích. | Keep placeholder-only templates next to the setup tooling under `src/app/tooling/`. Declare the name, profile, platform, destination, and requirement conditions for each file or key. For output generated from `.env`, declare its template and destination format. |
| Đầu ra chứa giá trị riêng được tạo dưới thư mục build hoặc thư mục làm việc của CLI nếu có thể. Nếu toolchain yêu cầu một đường dẫn cố định trong source tree, thêm đúng đích sinh ra vào `.gitignore` trước khi bật bước copy. | Generate private outputs under the build directory or the CLI workspace where possible. If a toolchain requires a fixed path in the source tree, add the exact generated destination to `.gitignore` before enabling the copy step. |
| Signing key và token quản trị chỉ dùng cho tác vụ build/vận hành tương ứng. Chỉ sinh giá trị được phép công khai vào file đóng gói với app. CI lấy credential từ môi trường được bảo vệ và chỉ tạo file cần cho job. Trên thiết bị, thông tin xác thực người dùng thuộc kho bảo mật của OS. | Use signing keys and administrative tokens only for their intended build or operations task. Generate only values safe to expose into files packaged with the app. CI obtains credentials from protected environments and materializes only what the job needs. On devices, user credentials belong in OS secure storage. |

<a id="host-config"></a>

## Cấu hình máy chủ và đầu ra phát sinh · Host configuration and generated files

| Loại / Type | Tiếng Việt | English |
| --- | --- | --- |
| Cấu hình máy chủ / Host configuration | Khi hệ điều hành hoặc công cụ yêu cầu một tệp tại vị trí cố định ngoài repo, giữ bản gốc trong `config/<profile>/host/<os>/<công-cụ-hoặc-dịch-vụ>/`. Dùng `windows`, `macos` hoặc `ubuntu` cho `<os>`. Nhóm theo công cụ hoặc dịch vụ để dễ tìm tệp và đích tương ứng. | When the OS or a tool requires a file at a fixed location outside the repository, keep the source under `config/<profile>/host/<os>/<tool-or-service>/`. Use `windows`, `macos`, or `ubuntu` for `<os>`. Group files by tool or service so their source and destination are easy to find. |
| Đưa cấu hình vào hệ thống / Provision host configuration | Dùng `.ps1` trên Windows hoặc `.sh` trên macOS và Ubuntu để copy đúng tệp đến đích đã khai báo. Có thể tạo symlink từ đích về bản gốc trong `config/` khi hệ điều hành, hệ thống tệp và công cụ đọc cấu hình đều hỗ trợ. Với coding agent, lập trình viên phải chấp thuận nguồn, lý do và đích ngoài repo trước khi chạy bước copy hoặc tạo symlink. [Quy tắc phạm vi](../AGENTS.md) | Use `.ps1` on Windows or `.sh` on macOS and Ubuntu to copy each file to its declared destination. A symlink from the destination to the source in `config/` is an option when the OS, filesystem, and consuming tool support it. With a coding agent, the developer must approve the source, reason, and external destination before the copy or symlink step runs. [Scope rules](../AGENTS.md) |
| Log và chẩn đoán / Logs and diagnostics | Log build/test, crash dump và trace là đầu ra. Lưu chúng trong thư mục log của dự án, ví dụ `src/app/logs/<nền-tảng>/`, và giữ ngoài Git. Lọc thông tin nhạy cảm trước khi chia sẻ. | Build/test logs, crash dumps, and traces are outputs. Store them in the project's log directory, such as `src/app/logs/<platform>/`, and keep them out of Git. Sanitize sensitive data before sharing. |
| Đầu ra khác / Other generated files | Phân loại tệp phát sinh theo vai trò. Đặt gói build trong `src/app/build/` và bộ cài tải về trong `.toolchains/downloads/`. Cache, workspace và tệp tạm dùng thư mục đã chọn cho công cụ tương ứng. Nếu công cụ buộc tạo đầu ra ngoài repo, áp dụng cùng quy tắc phê duyệt phạm vi. | Classify generated files by purpose. Store build packages in `src/app/build/` and downloaded installers in `.toolchains/downloads/`. Use each tool's designated locations for caches, workspaces, and temporary files. Apply the same scope approval rule when a tool must generate outputs outside the repository. |

## Luồng thiết lập · Setup workflow

| Tiếng Việt | English |
| --- | --- |
| CMake hiện chuẩn bị workspace Flutter và runner cho bản demo. Các bước profile bên dưới mô tả luồng dành cho tác vụ cần cấu hình riêng. Đọc `values.env` và ánh xạ tệp cấu hình vào workspace là hạng mục triển khai riêng. | CMake currently prepares the Flutter workspace and runner for the demo. The profile steps below describe the workflow for tasks that need private configuration. Reading `values.env` and mapping private files into the workspace are separate implementation tasks. |

| Khi nào / When | Tiếng Việt | English |
| --- | --- | --- |
| Clone hoặc fork lần đầu / First clone or fork | Cài toolchain. Chọn profile local và tạo đầu vào trong `config/` từ mẫu công khai. Chạy bước chuẩn bị CMake trước lần build đầu. Lint và unit test dùng fixture công khai để người ngoài có thể đóng góp. | Install the toolchain. Select the local profile and create inputs under `config/` from public templates. Run CMake preparation before the first build. Lint and unit tests use public fixtures so external contributors can participate. |
| Mỗi lần build lại sau khi sửa code / Each rebuild after code changes | Dev, CI và release gọi lại cùng bước chuẩn bị trước build. CMake so sánh nguồn và đích, chỉ cập nhật đích khi nội dung đổi. Nếu đổi profile, schema hoặc nền tảng, xác thực lại đầu vào và xử lý đầu ra cũ do script quản lý. | Dev, CI, and release use the same preparation step before each build. CMake compares input and output and updates the destination when contents change. On profile, schema, or target changes, validate inputs again and handle obsolete outputs owned by the script. |
| Thiết lập từ xa / Remote setup | CLI truyền profile, nền tảng và đường dẫn cấu hình cho bước CMake rồi dùng file đã chuẩn bị. Truyền đường dẫn thay cho giá trị bí mật trên dòng lệnh. Khi thiếu file bắt buộc, báo tên file và profile để người vận hành sửa. | The CLI passes the profile, target platform, and config path to CMake, then uses the prepared files. Pass paths in place of secret values on the command line. Report the file name and profile when a required input is missing. |

## Ưu tiên CLI · CLI-first provisioning

| Tiếng Việt | English |
| --- | --- |
| Khi tích hợp nền tảng bên thứ ba, ưu tiên CLI của nền tảng cho khởi tạo và cấu hình. Đặt lệnh gọi CLI trong script hoặc target CMake có tên rõ theo dịch vụ. Ghi công cụ cần cài, profile, đầu vào và đầu ra để contributor hoặc agent chạy lại được. | When integrating a third-party platform, prefer its CLI for provisioning and configuration. Invoke the CLI from a clearly named, service-specific CMake script or target. Document prerequisites, profiles, inputs, and outputs so contributors and agents can reproduce the setup. |
| Khi buộc phải dùng GUI để lấy thông tin, ghi đúng thao tác và giá trị hoặc file cần lấy. Đặt kết quả vào profile tương ứng trong `config/`. Các lần thiết lập tiếp theo đọc lại giá trị từ `values.env` hoặc file đã lưu để chạy CLI và sinh cấu hình bằng CMake. | When the GUI is required to obtain information, document the exact action and the value or file to retrieve. Put the result in the matching profile under `config/`. Subsequent setup reads it from `values.env` or the saved file, then runs the CLI and generates configuration through CMake. |
| Bước chuẩn bị file chạy trước mỗi build. Lệnh thay đổi tài nguyên bên thứ ba chạy qua tác vụ cấu hình riêng với profile và đích rõ ràng. | File preparation runs before each build. Operations that change third-party resources run through a separate provisioning task with an explicit profile and target. |

| Tiếng Việt | English |
| --- | --- |
| Khi thêm script dưới `src/app/tooling/cmake/`, dùng danh sách đầu vào và đích được khai báo. Dùng `configure_file(... COPYONLY)` cho file cần giữ nguyên. Đọc `values.env` như dữ liệu, kiểm tra các key theo khai báo, rồi sinh file theo mẫu đích. Chạy lặp lại cùng đầu vào phải cho cùng đầu ra. | Put the script under `src/app/tooling/cmake/` and use declared inputs and destinations. Use `configure_file(... COPYONLY)` for files copied verbatim. Parse `values.env` as data, validate keys against the specification, then render files from destination templates. Re-running with the same inputs must produce the same outputs. |

[CMake configure_file](https://cmake.org/cmake/help/latest/command/configure_file.html)
