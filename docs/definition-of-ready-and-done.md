# Tiêu chí sẵn sàng và hoàn thành · Definition of Ready and Done

Dùng từng dòng như checklist tự kiểm theo phạm vi thay đổi. Ghi kết quả vào issue, PR hoặc [bàn giao](coding-agents.md#mau-ban-giao--handoff-template).

Use each row as a self-check for the affected scope. Record the outcome in the issue, PR, or [handoff](coding-agents.md#mau-ban-giao--handoff-template).

| Mốc / Stage | Tiếng Việt | English |
| --- | --- | --- |
| Dev · DoR | Ghi mục tiêu, hành vi nghiệm thu, phần mã và nền tảng bị tác động, cách tự kiểm. Xác định đầu vào riêng cần lấy từ profile cấu hình. | Record the goal, acceptance behavior, affected code and platforms, and a self-test method. Identify private inputs required from the configuration profile. |
| Dev · DoD | Kiểm diff, chạy formatter ở chế độ kiểm tra, phân tích tĩnh và unit test liên quan. Ghi lệnh, kết quả và trường hợp biên đã kiểm. Dùng [checklist review](../CONTRIBUTING.md) cho PR vào `dev`. | Review the diff, run a format check, static analysis, and relevant unit tests. Record commands, results, and verified edge cases. Use the [review checklist](../CONTRIBUTING.md) for PRs into `dev`. |
| Build · DoR | Chốt nguồn, phiên bản, chế độ build, OS/ABI, máy host hoặc guest và toolchain. Kiểm dung lượng đĩa, RAM và cấu hình cần cho đích. | Identify source, version, build mode, target OS/ABI, host or guest, and toolchain. Check disk space, memory, and target configuration. |
| Build · DoD | Lệnh CMake thành công, tạo được gói đúng nền tảng và định dạng tên. Ghi tên gói, đích, cấu hình build và lệnh. Với lần nghiệm thu, chạy đúng gói hoặc ghi rõ khi phiên debug build lại từ mã nguồn. | The CMake command succeeds and produces the expected platform package with the documented filename. Record the package name, target, build settings, and command. For acceptance, run that package or explicitly record when a debug session rebuilds from source. |
| Test · DoR | Có kịch bản, gói hoặc nguồn xác định, thiết bị/guest tương thích và kết quả mong đợi. Với Android Emulator, xác nhận Android đã boot xong. Với SIP thật, chuẩn bị đầu vào riêng ở mốc nghiệm thu cuối. | Have a scenario, identified package or source, compatible device or guest, and expected outcomes. Confirm Android has booted on the emulator. For live SIP, stage private inputs at the final acceptance checkpoint. |
| Test · DoD | Ghi riêng mức chuẩn bị runner, build, khởi chạy và kiểm hành vi. Ghi trạng thái đạt, lỗi, bị chặn hoặc không áp dụng cho từng mục. Ghi đường dẫn log local và chỉ đính kèm phần đã lọc dữ liệu riêng tư. | Record runner preparation, build, launch, and behavior verification separately. Mark each item as passed, failed, blocked, or not applicable. Record the local log path and attach only sanitized excerpts. |
| Baseline Git · DoD | Hoàn tất MVP native trên Windows, Ubuntu và macOS, ghi kết quả Android và iOS theo ma trận được chốt và smoke test SIP thật khi đầy đủ đầu vào. Sau đó chạy hook và rà từng nhóm tệp staged trước từng commit. | Complete the native MVP on Windows, Ubuntu, and macOS, record Android and iOS results against the agreed matrix, and run the live SIP smoke test when its inputs are ready. Then run the hooks and review each staged group before each commit. |

| Bằng chứng / Evidence | Tiếng Việt | English |
| --- | --- | --- |
| Bản ghi cho mỗi đích / Per-target record | Nguồn hoặc gói · host và guest · OS/ABI đích · lệnh · mức kiểm chứng · kết quả · log đã lọc hoặc lý do chưa chạy. | Source or package · host and guest · target OS/ABI · command · verification stage · result · sanitized log or reason it was skipped. |
| Smoke test SIP / SIP smoke test | Quét QR, xác nhận đăng ký, gọi số test từ cấu hình riêng. Ghi thời điểm PBX báo đổ chuông và xác nhận phiên kết thúc trong 3 giây kể từ thông báo đó, kể cả khi bên kia bắt máy trong khoảng này. Kiểm tra adapter đã dọn phiên. | Scan the QR code, verify registration, and dial the test number from private configuration. Record the PBX ringing event and verify that the session ends within three seconds of that event, including if the recipient answers during the interval. Verify adapter session cleanup. |
| Bằng chứng cho lần làm tiếp / Handoff evidence | Khi một đích bị chặn, ghi điều kiện cụ thể và máy hoặc đầu vào cần để hoàn tất. Gắn trạng thái vào từng mục thay vì đánh dấu hoàn thành cả đợt. | When a target is blocked, record the exact prerequisite and the machine or input needed to complete it. Record status per item. |

## Ma trận kiểm thử baseline · Baseline test matrix

| Đích / Target | Host Windows | Host Ubuntu | Host macOS |
| --- | --- | --- | --- |
| Windows | Native. | Windows VM. | Windows VM, tùy ABI / ABI-dependent. |
| Ubuntu | WSL2 + WSLg. Dùng Ubuntu Desktop VM để kiểm cả phiên desktop. / Use an Ubuntu Desktop VM for full desktop-session coverage. | Native. | Ubuntu VM, tùy ABI / ABI-dependent. |
| macOS | Máy Mac từ xa / Remote Mac. | Máy Mac từ xa / Remote Mac. | Native. |
| iOS | Xcode trên máy Mac từ xa / Xcode on a remote Mac. | Xcode trên máy Mac từ xa / Xcode on a remote Mac. | Xcode, iOS Simulator hoặc thiết bị / iOS Simulator or device. |
| Android | Android SDK và AVD hoặc thiết bị / Android SDK and AVD or device. | Android SDK và AVD hoặc thiết bị / Android SDK and AVD or device. | Android SDK và AVD hoặc thiết bị / Android SDK and AVD or device. |

| Tiếng Việt | English |
| --- | --- |
| Ghi riêng máy điều khiển và máy thực thi. VM cần toolchain và ABI phù hợp với đích. Với macOS và iOS, thao tác từ xa dùng cùng hệ điều hành build là macOS. Đánh dấu ô có ràng buộc đã xác nhận và nêu nơi chạy bài kiểm thử thay thế. [Nền tảng Flutter hỗ trợ](https://docs.flutter.dev/platform-integration) | Record the controlling machine and execution host separately. VMs need the matching toolchain and ABI. Remote macOS and iOS jobs still build on macOS. Mark confirmed constraints and record where affected tests are run. [Flutter platform support](https://docs.flutter.dev/platform-integration) |

## Chuẩn bị phát hành mã nguồn mở · Open-source release preparation

| Tiếng Việt | English |
| --- | --- |
| Giữ [LICENSE MIT](../LICENSE) cho mã do dự án sở hữu. Trước khi phân phối, thống kê dependency đi trong gói theo tên, phiên bản, nguồn, giấy phép và thông báo cần giữ. Chuẩn bị danh mục và thông báo dựa trên gói đã build. | Keep the [MIT LICENSE](../LICENSE) for project-owned code. Before distribution, inventory bundled dependencies by name, version, source, license, and required notices. Prepare the inventory and notices from the built package. |
| Chốt điều kiện phân phối của bản tích hợp PJSIP trước khi công bố binary. PJSIP có lựa chọn GPL-2.0-or-later hoặc giấy phép thay thế. Nếu bản phân phối phải theo MIT, xác nhận quyền phù hợp hoặc chọn thư viện SIP có giấy phép phù hợp. [Giấy phép PJSIP](https://www.pjsip.org/licensing.htm) | Resolve PJSIP distribution terms before publishing an integrated binary. PJSIP offers GPL-2.0-or-later or an alternative license. If the distribution must be MIT-licensed, confirm appropriate rights or choose a SIP library with compatible terms. [PJSIP licensing](https://www.pjsip.org/licensing.htm) |
| Trước khi gửi store, chuẩn bị định danh ứng dụng, biểu tượng, ảnh chụp từ gói nghiệm thu, mô tả, kênh hỗ trợ, quyền microphone, nội dung quyền riêng tư và ký gói. Đối chiếu mô tả dữ liệu với SIP, QR, tài khoản, log và SDK thật sự có trong gói. Giữ khóa ký và credential trong cấu hình riêng. | Before store submission, prepare the app identifier, icon, acceptance-build screenshots, listing, support contact, microphone permission, privacy disclosures, and signing. Match data disclosures to the SIP, QR, accounts, logs, and SDKs actually shipped. Keep signing keys and credentials in private configuration. |
