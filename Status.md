# Status

Cập nhật 2026-09-22. Việc còn lại nằm ở [bảng ZHESEN](https://github.com/users/ntphiep/projects/2).

## Sản phẩm làm được gì

Trang "Dịch" (route `/dictionary`) cho hai ô cạnh nhau, mỗi ô một chiều: tiếng Việt sang Anh, Trung, Tây Ban Nha
và ngược lại, đổi chỗ được, ghi nhớ theo trình duyệt. Dán cả cụm từ, cả câu hay cả đoạn vào
một ô thì tách ra tra từng từ, kèm bản dịch cả đoạn qua Azure AI Translator khi bản triển
khai có cấu hình. Dưới hai ô là một dải từ thông dụng xoay vòng theo ngôn ngữ và dải từ
người dùng vừa tra hoặc vừa lưu. Lưu từ vào wordlist; ôn lại theo lịch FSRS; luyện tập bằng
sáu mode. Có một AI assistant tuỳ chọn, tắt được, tách riêng khỏi Azure Translator.

Chạy tại <https://zhesen-main.vercel.app>. Function và database cùng đặt ở Seoul. Mỗi lần push
lên nhánh `master` là một bản deploy mới.

| Dữ liệu | Số lượng |
| --- | --- |
| Entry | 36.361 |
| Sense | 183.526 |
| Sense tiếng Anh có nghĩa tiếng Việt | 109.182 trên 146.071 |
| Câu ví dụ | 144.997 |
| File phát âm | 699 |
| Dòng trong chỉ mục tra ngược (`lex.gloss_terms`) | 186.430 |
| Dung lượng database | 455 MB trên trần 500 MB của gói Free; đang chuyển sang AWS EC2, issue #57 |

## Latency, đo từ Hà Nội 2026-09-18

Sàn của đường mạng là khoảng 130 ms, là thời gian lấy một file tĩnh đã nằm trong cache. Không
con số nào xuống dưới mức đó được.

| Thao tác | Trước | Sau |
| --- | --- | --- |
| Mở lại trang đã có người xem trong vòng một giờ | 108 tới 144 ms | 138 tới 219 ms |
| Mở một entry lần đầu | 441 tới 3.467 ms | 288 tới 1.339 ms |
| Search tiếng Anh, Trung hoặc Tây Ban Nha, cache miss | 176 tới 513 ms | 357 tới 697 ms |
| Search tiếng Việt, cache miss | 334 tới 4.078 ms | **334 tới 719 ms** |
| Search lại đúng từ vừa có người gõ | khoảng 59 ms | 126 tới 158 ms |
| Phản hồi sau khi bấm một link tới entry | không có | 3 ms |

Hai chiều tra cứu giờ tốn như nhau. Trước đợt sửa, search tiếng Việt tốn gấp bảy lần search
xuôi; hiện hai dòng nằm cùng một khoảng.

## Điểm yếu còn lại

Nhiều lượt tra tiếng Việt cùng lúc thì phần lớn hỏng. Đo trên production ngày 2026-09-22 với
tám từ chưa ai tra, gửi đồng thời: sáu lượt trả HTTP 503 sau khoảng 5,5 giây, hai lượt còn lại
trả kết quả sau 1,1 và 5,5 giây. 503 ở đây là statement timeout của Postgres, không phải rate
limit; người dùng thấy dòng "Từ điển đang khởi động chậm" (issue #7). Một mình một lượt thì
bình thường: sáu từ đo liền nhau tốn 0,44 tới 1,24 giây.

Database thỉnh thoảng dừng vài giây. Trong cùng đợt đo, một entry mất 6.333 ms và một lượt
search tiếng Việt mất 3.774 ms, trong khi 20 entry đo ngay sau đó không cái nào vượt 1.339 ms.

Cả hai đều do cỡ máy, không phải câu query. Gói Free cho 0,5 GB RAM, giữ được 224 MB trong
`shared_buffers`, còn dữ liệu đã lên 455 MB, sát trần 500 MB của gói. Quyết định ngày
2026-09-22 là chuyển database sang AWS EC2 chạy Supabase self-hosted, xem [Decisions](Decisions)
mục 1; việc theo dõi ở issue #57.

Header tràn ngang trên màn hình hẹp: đo ở 360 px, thanh điều hướng rộng 450 px trong khung
360 px, hai mục "Đăng nhập" và "Đăng ký" bị cắt mất (issue #5).

Một sense sâu, không liên quan, có thể chen vào kết quả đúng: tra "con cá" trả về `fish` rồi
`dull`, vì sense thứ 17 của `dull` là "câu cá bằng thòng lọng" và bản dịch máy của nó mở đầu
bằng chữ "Cá" (issue #54). Dải "từ thông dụng" tiếng Tây Ban Nha dưới ô tra lẫn cả từ tiếng
Anh như "the" và "Idea" vào, vì bảng `lex.entries` gắn nhầm `lang = 'es'` cho các dòng đó
(issue #55). `zh:水` chưa có sense "nước" nào, không riêng gì thiếu nghĩa tiếng Việt (#52).
`zh:一个` vẫn còn "a; an;" tiếng Anh lẫn trong nghĩa tiếng Việt (#53).

## Đã sửa trong đợt 2026-09-18

**Latency.** Query search tiếng Việt siết `pg_trgm.similarity_threshold` từ 0,3 lên 0,45:
database đọc ít hơn ba lần, một query mẫu chạy nguội xuống từ 3.461 ms còn 189 ms, chất lượng
kết quả không đổi trên 18 lượt đo. Hai hướng tra chạy song song thay vì nối tiếp. Trang
dictionary, grammar và learn được cache ở CDN. Header bỏ prefetch bốn trang cần đăng nhập.
Mọi link tới entry có phản hồi sau 3 ms.

**Lỗi.** Tra một chữ Hán không phải entry chính xác trả lỗi 500. Ký tự đặc biệt như `a((`
trong ô search trả lỗi. Một lỗ hổng open redirect sau khi đăng nhập. URL trong sitemap và thẻ
chia sẻ trỏ về `localhost`. CSV parser hiểu sai dấu nháy kép và ký tự xuống dòng. AI assistant
dùng chung một rate limit cho tất cả mọi người.

**Đợt 2026-09-20.** Từ loại hiển thị ba kiểu khác nhau trên ba màn hình, giờ dùng chung
một dạng viết tắt `n.`, `v.`, `adj.`, giữ tên tiếng Việt khi rê chuột. Một từ có nhiều từ loại
trước đây chỉ hiện một, và thường là loại sai, vì câu query lấy sense đầu tiên; `tentative`
giờ trả về cả `adj.` lẫn `n.`. Nghĩa tiếng Việt viết hoa thống nhất ở mọi chỗ. Nút "Xem" trong
sổ tay đọc qua cache thay vì hỏi thẳng database: lần đầu 2.475 ms, hai lần sau 14 ms và 6 ms.
Hai migration `0045` và `0046` đã chạy lên database ngày 2026-09-20; `0046` ghi lại 40
trong 425 từ đã lưu, phần còn lại vốn đã đúng hoặc do người dùng tự sửa.

**Tra cứu, 2026-09-20.** Ô tra cứu có thêm ô chọn ngôn ngữ đích, mặc định cả ba, nhớ theo
trình duyệt. Chiều Việt sang ba ngôn ngữ tách thành trang riêng, không còn phụ thuộc vào
việc đoán ngôn ngữ của câu hỏi. Đây là bước đệm; hình dạng cuối cùng nằm ở mục dưới.

**Đợt 2026-09-22.** Trang tách hẳn thành hai ô cố định thay vì đoán hướng: box "Tiếng Việt
sang Anh, Trung, Tây Ban Nha" và box ngược lại, chọn được "2 chiều" hoặc chỉ một ô, đổi chỗ
được bằng nút riêng. Lý do là "an", "ban", "con" đều là headword thật ở cả tiếng Việt lẫn
tiếng Anh, nên đoán sai đủ nhiều để tra "cá" trả về cả ca, can và called. Trang riêng
`/dictionary/text` bị bỏ; tra một đoạn văn giờ nằm ngay trong mỗi ô, kèm bản dịch cả đoạn
qua Azure AI Translator (`POST /dictionary/translate`) thay vì qua AI assistant, giới hạn
5.000 ký tự. Trang A-Z duyệt theo chữ cái bị bỏ, thay bằng dải từ thông dụng xoay vòng và
dải từ người dùng vừa tra dưới hai ô.

Nghĩa tiếng Việt còn thiếu trên các sense tiếng Anh được dịch máy qua Azure: 27.964 sense
được ghi, nâng số sense tiếng Anh có nghĩa tiếng Việt từ 85.128 lên 109.182 trên tổng
146.071. Chỉ mục tra ngược (`lex.gloss_terms`) sau đó được lọc bớt các sense chỉ nêu tên
riêng, địa danh hoặc trỏ sang entry khác, từ 211.562 xuống còn 186.430 dòng, vì bản dịch máy
đã đưa cả những dòng như "sông battle" hay "bang new york" vào chỉ mục. Trang chi tiết một
từ được cache một tuần thay vì một giờ: đo trên production, một từ chưa ai mở tốn 542 tới
1.723 ms, mở lại tốn 128 tới 159 ms.

**Đợt 2026-09-19.** Mười ba lỗi phía client: năm nút giữ nguyên trạng thái disabled khi
request hỏng, nút phát âm tự tắt suốt phiên khi danh sách voice về chậm, practice speaking
không báo gì khi microphone bị chặn, CSV preview hứa import những dòng database sẽ từ chối,
nút gắn tag sinh tag trùng khi wordlist đã có từ 40 tag trở lên.

## Hai kết quả đo rồi bỏ

Ghi lại để không ai thử lại.

- **Cắt phần giải thích trong nghĩa tiếng Việt trước khi tìm từ tương đương.** Đo trên 30
  entry: cả chuỗi trả 88 dòng, chuỗi đã cắt trả 84. Cắt không tốt hơn.
- **Chạy hai bước tìm từ tương đương song song.** Đo trên 300 entry thông dụng nhất: 189
  entry, tức 63 phần trăm, không cần tới bước thứ hai.
