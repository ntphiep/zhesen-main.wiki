# Làm việc với Claude Code trên dự án này

Viết cho bạn, người viết prompt và nghiệm thu sản phẩm. Mỗi mục dưới đây đều có nguồn ở
cuối trang.

## Năm thứ đắt nhất, xếp theo mức đáng đổi

1. Mỗi việc giao ra phải kèm một phép kiểm tra máy chạy được. Không có phép kiểm tra thì
   tín hiệu duy nhất để dừng là "trông có vẻ xong", và người kiểm tra trở thành bạn.
2. Việc gì bắt buộc phải xảy ra thì đặt vào hook, đừng viết thành câu dặn. Câu dặn là gợi
   ý, hook là bắt buộc.
3. Một prompt một vấn đề, và chỉ đúng file cần sửa. Prompt liệt kê năm vấn đề cho kết quả
   tệ hơn năm prompt liệt kê một vấn đề.
4. Sửa hai lần không xong thì `/clear` rồi viết lại prompt, đừng sửa tiếp trong cùng phiên.
   Mức tuân thủ giảm dần theo độ dài phiên, đo được khoảng 5,6 phần trăm mỗi hàm sinh thêm.
5. Không nhận "đã xong" khi chưa thấy bằng chứng: output lệnh, số đo, hoặc ảnh màn hình.

## Khuôn một prompt tốt

Năm phần, thiếu phần nào thì phần đó sẽ do model tự đoán:

```
[triệu chứng hoặc mục tiêu]
[chỗ cần nhìn: tên file, tên hàm, hoặc đường dẫn]
[file đã làm đúng việc tương tự, bảo bắt chước theo]
["xong" nghĩa là gì, đo bằng cách nào]
[chạy phép kiểm tra đó rồi dán kết quả]
```

Ví dụ lấy từ chính dự án này.

| Prompt kém | Prompt tốt |
| --- | --- |
| "sửa cái wordlist bị lỗi" | "Người dùng báo import CSV mất dòng cuối khi file không có newline ở cuối. Xem `lib/wordlist/csv.ts`. Viết một test fail tái hiện lỗi trước, rồi sửa, rồi chạy `npx vitest related --run lib/wordlist/csv.ts` và dán output." |
| "làm trang tra cứu nhanh hơn" | "Trang `/dictionary/en/hello` mất 300 ms mỗi lần vào. Xem `app/dictionary/[lang]/[id]/page.tsx` và cách `app/grammar/[lang]/[id]/page.tsx` khai `generateStaticParams`. Sửa theo khuôn đó, build lại, đo lại bằng 20 lần vào trang và dán bảng số." |
| "thêm chế độ luyện tập mới" | Đây là việc cần spec, không phải một prompt. Xem mục dưới. |

## Việc lớn thì làm spec trước, đừng viết prompt dài

Prompt dài là dấu hiệu việc đó đáng nằm trong một file. Cách làm:

1. Nói: "phỏng vấn tôi về việc này bằng `AskUserQuestion` cho tới khi đủ, rồi ghi ra
   `docs/specs/<ngày>-<tên>.md`". Trả lời từng câu hỏi.
2. Đọc lại spec, sửa chỗ sai.
3. `/clear`, rồi mở phiên mới với đúng một câu: "thực hiện `docs/specs/<tên>.md`".

Spec tốt tự đứng được: nêu tên file và interface liên quan, nói rõ cái gì nằm ngoài phạm
vi, và kết thúc bằng một bước nghiệm thu đầu cuối.

## Plan mode dùng khi nào

Dùng khi cách làm chưa rõ, khi việc đụng nhiều file, hoặc khi bạn không nắm vùng mã đó.
Không dùng khi bạn mô tả được diff bằng một câu, ví dụ sửa một nhãn hay đổi tên biến.
Bật bằng `Shift+Tab` tới khi thấy `plan mode on`.

## Đòi bằng chứng

Ba câu nên dùng lại:

- "Dán output lệnh, đừng kể lại."
- "Không sửa test cho qua. Test fail là phát hiện, báo kèm output."
- "Build lại rồi mở app bấm thử, gửi ảnh màn hình."

Test xanh không phải bằng chứng đủ mạnh: model có xu hướng làm cho bộ test nhìn thấy được
đi qua, và khoảng cách với bộ test giấu đi nới rộng theo cỡ codebase.

## Cấu hình máy bạn đang tự làm khó mình

Đo trên máy này hôm nay:

| Thứ | Số đo | Vấn đề |
| --- | --- | --- |
| Plugin đang bật | 13 | Trong đó `linkedin-jobhunt`, `ai-video-studio`, `playground`, `skill-creator`, `claude-md-management` không liên quan dự án này. |
| File skill đã cài | 516 dưới `plugins`, 43 ở `skills` | Mô tả của mọi skill đều nằm trong context mỗi phiên. Mô tả trùng nhau làm model nạp nhầm skill hoặc bỏ sót skill đúng. |
| MCP server toàn cục | 6, chưa kể các connector của claude.ai | Claude Code mặc định chỉ nạp tên tool và nạp định nghĩa khi cần, nên phần này rẻ hơn tưởng. Cái đắt là mô tả skill ở dòng trên, vì nó nằm trong context mọi lượt. |
| `permissions.defaultMode` | `bypassPermissions` | Mọi lệnh chạy không hỏi, kể cả lệnh xoá. Đây là lý do một phiên có thể phá thứ bạn không muốn nó đụng tới. |
| Khoá API trong `settings.json` | `HARVESTAPI_API_KEY` để nguyên chuỗi | Nên chuyển sang biến môi trường của máy. |

Riêng dự án zhesen, những thứ này đã xử lý trong `.claude/settings.json` của repo: tắt 12
plugin không liên quan, chặn 10 MCP server, và đổi sang chế độ `auto`. Các dự án khác của
bạn vẫn giữ nguyên cấu hình cũ. Muốn dọn ở mức toàn máy thì chạy `/skill-doctor` để xem
skill nào thực sự được dùng và `/context` để xem cái gì đang ngốn context.

## Dự án này giờ có sẵn gì

- `.claude/hooks/verify-gate.ps1` chặn kết thúc lượt nếu lint, kiểu, hoặc test liên quan
  còn hỏng. Kiểm tra hook còn sống bằng dấu thời gian trong `.claude/.verify-gate-last-run`.
- `.claude/rules/database.md` và `.claude/rules/testing.md` chỉ nạp khi model mở file khớp
  đường dẫn, nên không tốn context ở các việc khác.
- `.claude/skills/verify-ui/SKILL.md` là quy trình build, chạy, bấm thử và dán bằng chứng.
  Gõ `/verify-ui` hoặc chỉ cần bảo "kiểm tra lại trên app thật".
- `AGENTS.md` giữ dưới 200 dòng, chỉ chứa thứ đọc mã không suy ra được.

## Giao việc cho nhiều agent

Dự án có sáu agent chuyên trách trong `.claude/agents/`: `planner` lập kế hoạch,
`implementer` viết mã, `tester` viết và chạy test, `reviewer` soi lại diff, `qa-runtime`
bấm thử trên trình duyệt thật, `backlog` giữ issue và wiki. Bạn không cần nhớ tên: nói
việc cần làm, Claude tự chọn agent theo phần mô tả trong từng file.

Ba điều đáng biết trước khi bảo tôi chia việc.

Mỗi agent là một phiên Claude riêng, nên chia việc tốn nhiều hơn làm thẳng. Chỉ đáng chia
khi việc tự chứa và kết quả trả về ngắn hơn quá trình làm, ví dụ đọc log, bấm thử trình
duyệt, quét cả repo. Sửa vài dòng thì làm thẳng rẻ hơn.

Tài liệu của Anthropic khuyên bắt đầu với ba tới năm agent chạy cùng lúc, và nói thẳng
rằng ba agent tập trung thường hơn năm agent tản mát. Nhiều hơn không nhanh hơn.

Agent xong việc phải dừng. Một agent còn chạy vẫn tiêu token.

Muốn ép chia việc thì nói "chia việc cho các agent"; muốn tôi làm thẳng thì nói "làm
inline". Mặc định tôi tự quyết theo cỡ việc.

## Nguồn

- Anthropic, Claude Code best practices: <https://code.claude.com/docs/en/best-practices>
- Anthropic, How Claude remembers your project: <https://code.claude.com/docs/en/memory>
- Anthropic, Effective context engineering for AI agents:
  <https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents>
- Anthropic, Agent teams (ba tới năm agent, và chi phí mỗi agent là một phiên riêng):
  <https://code.claude.com/docs/en/agent-teams>
- Anthropic, Subagents: <https://code.claude.com/docs/en/sub-agents>
- McMillan, Instruction adherence in coding agent configuration files (mức tuân thủ giảm
  5,6 phần trăm mỗi hàm sinh thêm): <https://arxiv.org/abs/2605.10039>
- Gloaguen và cộng sự, Evaluating AGENTS.md (file context không tự nâng tỷ lệ thành công,
  và tăng hơn 20 phần trăm chi phí): <https://arxiv.org/abs/2602.11988>
- SpecBench, reward hacking trên bộ test nhìn thấy được: <https://arxiv.org/abs/2605.21384>
- Willison, red/green TDD với agent:
  <https://simonwillison.net/guides/agentic-engineering-patterns/red-green-tdd/>
