# Zhesen

Từ điển và sổ tay từ vựng cho người Việt học tiếng Trung, Tây Ban Nha và Anh.
Chạy tại <https://zhesen-main.vercel.app>.

Wiki này là nơi duy nhất chứa tài liệu đọc. Repo chỉ chứa mã, cùng hai tệp mà công cụ
phải đọc được tại chỗ: `README.md` để chạy dự án và `AGENTS.md` là quy ước bắt buộc khi
sửa mã.

| Muốn biết | Đọc |
| --- | --- |
| Sản phẩm đang ở đâu, chạy nhanh chậm ra sao, còn nợ gì | [Status](Status) |
| Lỗi nào còn mở, đang làm cái nào | [Bảng ZHESEN](https://github.com/users/ntphiep/projects/2) |
| Giao việc cho Claude Code thế nào cho đỡ hỏng | [Working with Claude](Working-with-Claude) |
| Có nên chuyển database sang AWS không | [Decision: Storage Architecture](Decision-Storage-Architecture) |
| Có nên tự lưu 699 file phát âm không | [Decision: Audio Hosting](Decision-Audio-Hosting) |

## Quy ước

[Status](Status) là trang trạng thái duy nhất, cập nhật tại chỗ.

Mỗi trang `Decision:` ghi một quyết định tại thời điểm viết, mang ngày trong nội dung, và
không sửa lại cho khớp mã hiện tại. Giá trị của nó nằm ở chỗ cho biết lúc đó đã cân nhắc
những gì. Khi mã và tài liệu mâu thuẫn, mã là đúng.

Lỗi và việc cần làm nằm ở issue trên GitHub, không nằm trong wiki và không nằm trong repo.
Một issue đóng lại là xong; không cần ghi thêm chỗ nào nữa.

Một đợt làm việc kết thúc thì spec và plan của nó không tự có giá trị lưu trữ. Hỏi: người
đọc trang này sáu tháng nữa sẽ hiểu đúng hơn hay sai hơn? Nếu là sai hơn thì xoá ngay.
