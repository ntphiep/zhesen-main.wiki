# Learner layer

Cập nhật 2026-09-28, đọc từ code trên nhánh làm việc `learner-layer`. Khi trang này và code
mâu thuẫn thì code đúng.

Lớp học từ (learner layer) là một lớp nghĩa do AI biên soạn, phủ lên trên entry Wiktionary có
sẵn, để trang một từ dễ đọc như ZIM Dictionary mà không có nhược điểm của ZIM là phải cuộn
hay bấm qua tab mới thấy hết. Phạm vi là 3.000 từ hay dùng nhất của mỗi ngôn ngữ en, es, zh,
tổng 8.852 entry, xuất bản ngay khi nạp xong và luôn kèm nhãn cho biết phần nào do AI viết.
Migration `supabase/migrations/0076_learner_layer.sql` dựng năm bảng, sáu hàm và RLS;
pipeline nạp dữ liệu nằm ở `supabase/scripts/learner/`.

## 5 bảng

| Bảng | Nội dung | Khoá chính |
| --- | --- | --- |
| `lex.learner_entries` | Một lớp của một entry: 1 tới 3 từ gợi ý ngắn cho cả từ (`gist_vi`), trình độ CEFR, ghi chú cách dùng, model viết và model soát, version của prompt, các vấn đề reviewer nêu (`review`), trạng thái `published` hoặc `hidden` | `entry_id` |
| `lex.learner_senses` | Nghĩa chính theo đúng thứ tự người học gặp: từ loại, 1 tới 6 từ tiếng Việt, một câu định nghĩa tiếng Việt, định nghĩa tiếng Anh, lĩnh vực, văn phong, CEFR, và các `id` nghĩa gốc mà nó gộp lại | `(entry_id, sense_order)` |
| `lex.learner_examples` | 1 tới 2 câu ví dụ đã Việt hoá cho mỗi nghĩa chính, kèm pinyin cho tiếng Trung, và `source_example_id` khi câu lấy nguyên văn từ `lex.examples` | `(entry_id, sense_order, example_order)` |
| `lex.learner_links` | Mọi từ lớp nhắc tới: kết hợp từ, đồng nghĩa, trái nghĩa, từ dễ nhầm, và từ tương đương ở hai ngôn ngữ kia, mỗi cái nối tới entry đích khi từ điển đã có entry đó | `id` bigint |
| `lex.sense_labels` | Một dòng cho mỗi nghĩa gốc của một entry có lớp: nghĩa chính nào phủ nó, nhãn của nó, và gloss tiếng Việt mà lớp ghi vào `lex.senses` | `sense_id` |

## Nạp, ẩn, khôi phục một lớp

| Hàm | Việc |
| --- | --- |
| `lex.learner_load(p jsonb)` | Nạp một lớp, thay bản trước và giữ nguyên trạng thái `published` hoặc `hidden`, trong một transaction. Khớp mỗi từ được nhắc với một entry có sẵn, tạo entry `collocation` mới (nguồn `zhesen-ai`) cho kết hợp từ chứa headword mà chưa có entry, khớp câu ví dụ với `lex.examples` theo đúng chữ, rồi áp gloss fix và quan hệ khối cụm từ nếu lớp đang `published` |
| `lex.learner_apply_fixes(entry_id)` | Ghi gloss tiếng Việt của lớp vào `lex.senses.gloss_vi` ở những sense đang máy dịch hoặc trống, đánh dấu `provenance.learner_fix` kèm giá trị cũ. Idempotent: chạy lại không ghi đè dòng ai đó đã sửa tay sau lần ghi trước |
| `lex.learner_unfix(entry_id)` | Trả lại đúng gloss cũ cho mọi dòng còn giữ giá trị của lớp, xoá khoá `learner_fix` |
| `lex.learner_relations(entry_id, on)` | Bật hoặc tắt các dòng `lex.lex_relations` kiểu `collocation` mà lớp đã thêm vào khối cụm từ của trang một từ. Mỗi dòng ghi lại `id` của nó trên `lex.learner_links.relation_id`, nên tắt chỉ xoá đúng những dòng đó, không đụng quan hệ của một job khác |
| `lex.learner_revert(entry_id)` | Gọi `learner_unfix`, tắt quan hệ, rồi xoá dòng `lex.learner_entries`: hoàn tác toàn bộ hiệu ứng công khai của một lớp |
| `admin.learner_set_status(entry_id, status)` | Hàm sau nút ẩn/hiện của `/admin/learner`. Đổi `status`, rồi gọi `apply_fixes` cộng bật quan hệ khi chuyển sang `published`, hoặc `unfix` cộng tắt quan hệ khi chuyển sang `hidden`, và ghi một dòng audit |

## Chạy pipeline

```
python3 learner.py run [--lang en,es,zh] [--top 3000] [--entries id,id] [--limit N] [--workers 4] [--dry-run]
python3 learner.py load FILE...
python3 learner.py reapply
```

`run` xếp hàng entry theo tần suất của từng ngôn ngữ, gọi model viết
(`ag/claude-opus-4-6-thinking`) rồi model soát (`ag/gemini-3.1-pro-low`) qua 9router cho mỗi
entry, và nạp bằng `lex.learner_load`. Mỗi bước ghi cache dưới `LEARNER_CACHE`, nên chạy lại
chỉ làm lại đúng entry còn lỗi hoặc chưa chạy; một entry đã nạp đúng version prompt hiện tại
(`v2`) bị bỏ qua. `load` nạp tay các file cache, dùng cho một đợt đã lưu sẵn như pilot. `reapply`
chạy lại `lex.learner_apply_fixes` trên mọi entry đã nạp, không gọi AI.

| Biến | Việc |
| --- | --- |
| `AI_BASE_URL`, `AI_API_KEY` | 9router, cùng cặp key và URL trợ lý AI của site dùng |
| `SUPABASE_URL` | Host `/rest/v1` của site |
| `SUPABASE_SERVICE_ROLE_KEY` | Ghi qua PostgREST với quyền `service_role` |
| `SITE_URL`, `REVALIDATE_SECRET` | Tuỳ chọn, gọi `/api/revalidate` ngay sau khi nạp thay vì chờ tới một tuần |
| `LEARNER_CACHE` | Thư mục cache, mặc định `~/.cache/zhesen/learner` |

## Người đọc thấy gì

- Nhãn "câu soạn mới" trên một câu ví dụ do AI viết, không lấy nguyên văn từ nguồn có sẵn.
- Số nghĩa Wiktionary mà mỗi nghĩa chính gộp lại, ghi dưới nghĩa dạng "Từ nghĩa ... của
  Wiktionary".
- Một dòng ghi chú AI trên mỗi bố cục: "AI soạn nghĩa chính, ví dụ và kết hợp từ Wiktionary.
  Một mô hình AI khác đã soát lại."

## Cùng tồn tại với enrichment Gemini

Một job khác, chạy tách biệt bằng Gemini, cũng ghi vào `lex.senses` và vào quan hệ collocation:
nó đánh dấu bằng `provenance.gloss_vi_before` và tạo quan hệ collocation của riêng nó. Lớp học
từ dùng khoá `provenance.learner_fix` của chính nó để đánh dấu gloss nó sửa, nên hai job không
đọc nhầm dấu của nhau. Khi ẩn hoặc khôi phục một lớp, `lex.learner_relations` chỉ xoá đúng
những dòng `lex.lex_relations` mà `lex.learner_links.relation_id` ghi lại là của mình, không
đụng tới quan hệ collocation mà job Gemini kia đã tạo.
