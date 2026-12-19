# Minicphone

| Tiếng Việt | English |
| --- | --- |
| **Minicphone là dự án ứng dụng điện thoại mã nguồn mở theo hướng agentic.** Người dùng và tác nhân phần mềm đưa yêu cầu gọi, trả lời hoặc kết thúc cuộc gọi qua cùng một luồng xử lý. Mô hình cuộc gọi giúp cả giao diện lẫn các tác nhân theo dõi cùng một trạng thái. | **Minicphone is an open-source agentic phone application project.** Users and software agents express actions such as dialing, answering, or ending calls through the same control flow. The call model gives the interface and agents a shared view of call state. |
| Thiết kế dùng Flutter/Dart cho Android, iOS, macOS, Ubuntu và Windows. Kiến trúc *functional core, reactive shell* giữ quy tắc cuộc gọi trong Dart thuần. Runtime xử lý I/O và nhận sự kiện trả về từ lớp VoIP. | The design uses Flutter and Dart for Android, iOS, macOS, Ubuntu, and Windows. A *functional core, reactive shell* keeps call rules in pure Dart. The runtime handles I/O and receives events from the VoIP layer. |
| **Trạng thái repo:** `src/app/` chứa bản demo Flutter với luồng gọi mô phỏng và runner cho năm nền tảng. [Lệnh CMake chung](docs/app-build.md) chọn runner và chuẩn bị workspace build. | **Repository status:** `src/app/` contains the Flutter demo with a simulated call flow and five platform runners. The [shared CMake command](docs/app-build.md) selects the runner and prepares its build workspace. |

## Cấu trúc hiện tại · Current layout

```text
.
├── src/
│   └── app/
│       ├── lib/
│       ├── 3rd/
│       ├── test/
│       ├── mobile/            # Android, iOS
│       ├── desktop/           # Windows, macOS, Ubuntu
│       ├── tooling/
│       └── pubspec.yaml
├── docs/
├── .github/
│   ├── copilot-instructions.md
│   └── PULL_REQUEST_TEMPLATE/
│       └── dev.md
├── AGENTS.md
├── CLAUDE.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
└── .gitignore
```

| Đường dẫn / Path | Tiếng Việt | English |
| --- | --- | --- |
| [`src/app/`](src/app/) | Thư mục gốc của một ứng dụng dùng chung cho năm nền tảng. | Root directory of the shared five-platform application. |
| [Hướng dẫn build ứng dụng](docs/app-build.md) | Cấu trúc app, lệnh CMake chung và gói đầu ra theo hệ điều hành. | App structure, the shared CMake command, and platform build artifacts. |
| [`docs/development-environment.md`](docs/development-environment.md) | Thiết lập máy phát triển và chạy kiểm thử cục bộ. | Workstation setup and local testing. |
| [`docs/`](docs/) | Tài liệu kỹ thuật, quy ước tái sử dụng và cách bàn giao giữa các coding agent. | Technical documentation, reuse conventions, and coding-agent handoffs. |
| [`.github/`](.github/) | Mẫu PR vào `dev` và chỉ dẫn riêng cho GitHub Copilot. | Pull request template for `dev` and GitHub Copilot instructions. |
| [`AGENTS.md`](AGENTS.md), [`CLAUDE.md`](CLAUDE.md) | Quy tắc chung cho coding agent. Claude Code nạp quy tắc đó qua file import. | Shared rules for coding agents. Claude Code loads the shared rules through an import. |
| [`CONTRIBUTING.md`](CONTRIBUTING.md), [`LICENSE`](LICENSE) | Quy ước phát triển, kiểm thử, review và giấy phép MIT. | Development, testing, and review conventions, and the MIT license. |

## Quy tắc sắp xếp file · File organization

| Tiếng Việt | English |
| --- | --- |
| Đặt mã nguồn sản phẩm dưới `src/`. Mã Dart, tích hợp native, thư viện bên thứ ba, test và công cụ build của ứng dụng thuộc `src/app/`. | Keep product source under `src/`. Dart code, native integrations, third-party libraries, tests, and build tooling for the application belong in `src/app/`. |
| Đặt tài liệu kỹ thuật của dự án, kể cả hướng dẫn riêng cho từng runner, trong `docs/`. Dùng README ở gốc repo để giới thiệu và dẫn tới tài liệu chung. Đặt chỉ dẫn và mẫu dành riêng cho GitHub trong `.github/`. [Quy tắc đóng góp](CONTRIBUTING.md#documentation-location) | Keep project technical documentation in `docs/`, including guides for individual runners. Use the root README as the introduction and entry point to shared documentation. Put GitHub-specific instructions and templates in `.github/`. [Contribution rules](CONTRIBUTING.md#documentation-location) |
| Dùng `lower_snake_case` cho tên file, thư mục và package Dart. Tên file test Dart kết thúc bằng `_test.dart`. Giữ tên do toolchain hoặc mã vendor quy định. | Use `lower_snake_case` for Dart files, directories, and packages. Dart test filenames end in `_test.dart`. Preserve toolchain and vendored names. |
| Trong `src/app/3rd/`, dùng `<năng-lực>-adapter.dart` cho API mà app gọi. Đặt tích hợp riêng của thư viện trong `<thư-viện>-bridge.dart` và truy cập bridge qua adapter. | Under `src/app/3rd/`, use `<capability>-adapter.dart` for app-facing APIs. Put library-specific integration in `<library>-bridge.dart` and access bridges through their adapters. |
| Trước khi tạo tệp hoặc khi mục tiêu bị chặn, áp dụng [quy tắc phạm vi cho coding agent](AGENTS.md). | Before creating files or when the goal is blocked, follow the [scope rules for coding agents](AGENTS.md). |
| Đọc [hướng dẫn đóng góp](CONTRIBUTING.md) trước khi mở PR. Khi dùng coding agent, yêu cầu agent đọc lại README ở mỗi tin nhắn theo [hướng dẫn dùng agent](docs/coding-agents.md). | Read the [contribution guide](CONTRIBUTING.md) before opening a PR. When using a coding agent, ask it to reread this README on every message as described in the [coding agent guide](docs/coding-agents.md). |
