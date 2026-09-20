# Status

Cập nhật 2026-09-20. Việc còn lại nằm ở [bảng ZHESEN](https://github.com/users/ntphiep/projects/2).

## Sản phẩm làm được gì

Tra xuôi từ tiếng Trung, Tây Ban Nha và Anh; tra ngược từ tiếng Việt; lưu từ vào wordlist;
ôn lại theo lịch FSRS; luyện tập bằng sáu mode. Có một AI assistant tuỳ chọn, tắt được.

Chạy tại <https://zhesen-main.vercel.app>. Function và database cùng đặt ở Seoul. Mỗi lần push
lên nhánh `master` là một bản deploy mới.

| Dữ liệu | Số lượng |
| --- | --- |
| Entry | 36.361 |
| Sense | 183.526 |
| Câu ví dụ | 144.997 |
| File phát âm | 699 |
| Dung lượng database | 383 MB trên trần 500 MB của gói Free |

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

Database thỉnh thoảng dừng vài giây. Trong cùng đợt đo, một entry mất 6.333 ms và một lượt
search tiếng Việt mất 3.774 ms, trong khi 20 entry đo ngay sau đó không cái nào vượt 1.339 ms.

Nguyên nhân là cỡ máy, không phải câu query. Gói Free cho 0,5 GB RAM, giữ được 224 MB trong
`shared_buffers`, còn dữ liệu là 383 MB. Phần không vừa phải đọc từ đĩa. Xem
[Decisions](Decisions) mục 1.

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
trình duyệt. Ngôn ngữ bỏ chọn là ngôn ngữ database không bị hỏi, nên tra một ngôn ngữ mất
491 ms so với 1.026 ms cho cả ba. Chiều Việt sang ba ngôn ngữ tách thành trang riêng
`/dictionary/reverse`, không còn phụ thuộc vào việc đoán ngôn ngữ của câu hỏi. Trang mới
`/dictionary/text` nhận cả cụm từ, cả câu hoặc cả đoạn: tách từng từ rồi tra trong từ điển,
kể cả dạng chia như `jumps` ra `jump`, và nếu bản triển khai có AI assistant thì thêm bản
dịch cả đoạn, huỷ được giữa chừng. Lớp tra từng từ chạy được cả khi không có assistant.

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
