# Làm việc với coding agent · Working with coding agents

| Tiếng Việt | English |
| --- | --- |
| Mở thư mục gốc Minicphone trong công cụ và bắt đầu phiên mới khi cần đổi agent. Giữ quy tắc dành cho agent trong [AGENTS.md](../AGENTS.md), quy ước chung trong [CONTRIBUTING.md](../CONTRIBUTING.md) và hướng dẫn cấu hình trong [docs/configuration.md](configuration.md). | Open the Minicphone repository root in your tool and start a new session when switching agents. Keep agent instructions in [AGENTS.md](../AGENTS.md), shared conventions in [CONTRIBUTING.md](../CONTRIBUTING.md), and configuration guidance in [docs/configuration.md](configuration.md). |
| Khi đổi quy tắc, chỉnh tài liệu gốc trong cùng PR. Giữ các file riêng của từng công cụ dưới dạng tham chiếu đến tài liệu gốc. | When a rule changes, update its source document in the same PR. Keep tool-specific files as references to the source document. |

## Nhắc ở mỗi tin nhắn · Reminder for every message

| Tiếng Việt | English |
| --- | --- |
| Khi dùng agent để đóng góp, đặt câu dưới đây ở đầu mỗi tin nhắn, kể cả câu hỏi tiếp nối trong cùng cuộc chat. | When contributing with an agent, put the line below at the start of every message, including follow-ups in the same chat. |
| Đọc lại `README.md` ở gốc repo và áp dụng các quy ước liên quan trước khi xử lý yêu cầu dưới đây. | Reread the root `README.md` and apply the relevant conventions before handling the request below. |

## Điểm vào theo công cụ · Tool entry points

| Công cụ / Tool | Tiếng Việt | English |
| --- | --- | --- |
| Codex | Đọc `AGENTS.md` ở gốc repo. [Tài liệu Codex](https://learn.chatgpt.com/docs/agent-configuration/agents-md) | Reads the root `AGENTS.md`. [Codex documentation](https://learn.chatgpt.com/docs/agent-configuration/agents-md) |
| Google Antigravity | Dùng `AGENTS.md` làm quy tắc workspace. [Tài liệu Antigravity](https://antigravity.google/docs/rules/) | Uses `AGENTS.md` as a workspace rule. [Antigravity documentation](https://antigravity.google/docs/rules/) |
| Claude Code | `CLAUDE.md` import `AGENTS.md`, kể cả cho các phiên bản và chế độ đọc `CLAUDE.md`. [Tài liệu Claude Code](https://code.claude.com/docs/en/memory#import-additional-files) | `CLAUDE.md` imports `AGENTS.md`, including for versions and modes that read `CLAUDE.md`. [Claude Code documentation](https://code.claude.com/docs/en/memory#import-additional-files) |
| Grok Build | Dùng `AGENTS.md` cho repo đã được cấp quyền tin cậy. [Tài liệu Grok Build](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/12-project-rules.md) | Uses `AGENTS.md` in a trusted repository. [Grok Build documentation](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/12-project-rules.md) |
| Cursor | Dùng `AGENTS.md` làm rule dự án. [Tài liệu Rules](https://cursor.com/docs/context/rules) | Uses `AGENTS.md` as a project rule. [Rules documentation](https://cursor.com/docs/context/rules) |
| GitHub Copilot | `.github/copilot-instructions.md` hướng Copilot sang `AGENTS.md`. Cách nạp chỉ dẫn phụ thuộc vào môi trường đang dùng. [Bảng hỗ trợ Copilot](https://docs.github.com/en/copilot/reference/custom-instructions-support) | `.github/copilot-instructions.md` directs Copilot to `AGENTS.md`. Instruction loading varies by environment. [Copilot support matrix](https://docs.github.com/en/copilot/reference/custom-instructions-support) |

<a id="mau-ban-giao--handoff-template"></a>

## Mẫu bàn giao · Handoff template

| Tiếng Việt | English |
| --- | --- |
| **Mục tiêu và tiêu chí nghiệm thu** · Issue hoặc PR liên quan, cùng điều kiện để hoàn tất. | **Goal and acceptance criteria** · Related issue or PR and the conditions for completion. |
| **Trạng thái Git và thay đổi** · Nhánh, commit gần nhất, đường dẫn đã sửa và phần đang dở trong working tree. | **Git state and changes** · Branch, latest commit, changed paths, and work in progress in the working tree. |
| **Quyết định đã chốt** · Điều cần giữ và tài liệu liên quan. | **Decisions made** · Constraints to preserve and related documentation. |
| **Kiểm chứng** · Lệnh đã chạy, kết quả và phần còn thiếu môi trường để thử. | **Verification** · Commands run, results, and checks that still need an environment. |
| **Bước tiếp theo** · Việc tiếp theo và blocker nếu có. | **Next step** · The next action and any blocker. |

| Tiếng Việt | English |
| --- | --- |
| Ghi bàn giao vào issue, PR đang dùng hoặc prompt của phiên mới. Nếu công cụ chưa nạp hướng dẫn, dùng câu bên dưới và yêu cầu agent nêu lại mục tiêu trước khi tiếp tục. | Record the handoff in the existing issue, PR, or new session prompt. If the tool has not loaded the instructions, use the prompt below and ask the agent to restate the goal before continuing. |

| Tiếng Việt | English |
| --- | --- |
| Đọc `AGENTS.md` và các tài liệu được dẫn. Đối chiếu nhánh và working tree với bàn giao này, nêu lại mục tiêu rồi tiếp tục từ bước kế tiếp. | Read `AGENTS.md` and its linked documents. Check the branch and working tree against this handoff, restate the goal, then continue from the next step. |
