## Thay đổi · Change

| Tiếng Việt | English | Chi tiết / Details |
| --- | --- | --- |
| Issue, vấn đề và tiêu chí nghiệm thu | Issue, problem, and acceptance criteria | |
| Hành vi thay đổi và phạm vi nền tảng | Changed behavior and affected platforms | |
| Nguồn bản đã test, tên gói, OS đích, ABI và thiết bị hoặc máy ảo | Tested source, artifact, target OS, ABI, and device or VM | |
| Lệnh và mức kiểm chứng đã đạt gồm chuẩn bị runner, build, khởi động hoặc hành vi. Ghi rõ dùng mô phỏng khi áp dụng. | Commands and verification stage reached, such as runner preparation, build, launch, or behavior. Identify simulations where applicable. | |
| Phần chưa kiểm chứng và lý do | Unverified areas and reasons | |
| Issue hoặc bài KCS liên quan nếu có | Related issue or KCS article when available | |
| Migration, nâng cấp cấu hình hoặc cách hoàn tác nếu áp dụng | Migration, config upgrade, or rollback if applicable | |

## Tự review · Self-review

- [ ] PR đi từ `dev-*` vào `dev`. / The PR goes from `dev-*` into `dev`.
- [ ] Tôi đã đọc diff và kiểm tra ranh giới core, runtime, adapter liên quan. / I reviewed the diff and checked the affected core, runtime, and adapter boundaries.
- [ ] Tôi đã tự kiểm theo [DoR/DoD](../../docs/definition-of-ready-and-done.md), ghi kết quả và lý do cho các kiểm tra chưa chạy. / I followed the [DoR/DoD](../../docs/definition-of-ready-and-done.md) and recorded results and reasons for skipped checks.
- [ ] Tôi đã kiểm tra diff và tài liệu đính kèm. Chỉ đính kèm trích đoạn log đã lọc. Giữ `config/`, credential và SIP trace thô ngoài PR. / I checked the diff and attachments and shared only sanitized log excerpts. I kept `config/`, credentials, and raw SIP traces out of the PR.
