# UI style

Trang này ghi lại style của Zhesen: màu, chữ, khoảng cách, animation và các luật owner đã chốt. Mọi trang mới hoặc trang được làm lại theo style này. Người sửa UI bằng Claude Code đọc trang này trước. Việc đưa các trang còn lại sang style này nằm ở issue [#87](https://github.com/ntphiep/zhesen-main/issues/87).

Header, footer và trang `/` (landing page và homepage khi đã đăng nhập, issue [#86](https://github.com/ntphiep/zhesen-main/issues/86)) đã dùng style này. Các trang khác vẫn dùng style đen trắng cũ.

## Luật owner đã chốt

| Luật | Nguồn |
| --- | --- |
| Toàn bộ Zhesen dùng trắng, đen và một dải xanh 8 bậc | Owner, 2026-09-29 |
| Không dùng `#03045a`: "hơi đậm, đừng dùng nữa nhé, dùng các màu sáng sáng, nhẹ nhẹ pastel một tí" | Owner, 2026-09-29 |
| Nền các section sáng, pastel. Ngoại lệ duy nhất là 3 cột ngôn ngữ khi quả cầu mở phẳng, màu đậm của chúng đã được owner duyệt cùng quả cầu | Owner, 2026-09-29 |
| Trang cho người học không ghi số entry, licence hay cách đăng nhập | Owner |
| Không có khối độn: dải kêu gọi cuối trang, câu trấn an, câu liệt kê tính năng, tiêu đề lặp lại nội dung | Owner |
| Không viết cứng chi tiết dễ đổi khi Zhesen phát triển, như tên kỳ thi hay số lượng mục | Owner, 2026-09-29 |
| Copy tiếng Việt theo `.claude/rules/copy.md`: không "bạn", không "Hãy", dùng từ trong glossary | Owner, issue #68 |

## Màu

Token nằm trong `app/globals.css`. Component dùng token, không viết mã màu trực tiếp.

| Token | Sáng | Dùng cho |
| --- | --- | --- |
| `--sea-50` | `#c3e7ef` | Nền chip, nền nhạt |
| `--sea-100` | `#a7dfea` | Viền, nền thẻ |
| `--sea-200` | `#8bd6e8` | Nền thẻ, cột biểu đồ |
| `--sea-300` | `#45c2db` | Màu tiếng Tây Ban Nha |
| `--sea-400` | `#0cafd2` | Điểm nhấn |
| `--sea-500` | `#0090bf` | Chữ lớn, icon |
| `--sea-600` | `#0172b6` | Nút chính, màu tiếng Trung |
| `--sea-700` | `#023c85` | Chữ tiêu đề, màu tiếng Anh |

Dải `--sea-*` giữ nguyên ở theme tối. Thứ gì phải đổi theo theme thì dùng token ngữ nghĩa, mỗi token có giá trị tối riêng trong khối `:root[data-theme="dark"]`:

| Nhóm | Token | Vai trò |
| --- | --- | --- |
| Khung trang | `--zs-bg`, `--zs-ink`, `--zs-soft`, `--zs-line`, `--zs-field`, `--zs-pen`, `--zs-chip` | Nền, chữ, chữ phụ, đường kẻ, ô nhập, link, chip |
| Nút chính | `--zs-btn`, `--zs-btn-ink`, `--zs-btn-hover` | Sáng: chữ trắng trên `#0172b6`, hover `#023c85`. Tối: nút trắng chữ xanh |
| Nền section | `--tint-1`, `--tint-2`, `--tint-3`, `--edge`, `--lift` | 3 mức nền pastel, viền thẻ, bóng đổ |
| Ngôn ngữ | `--l-en`, `--l-zh`, `--l-es` và bản nhạt `--l-*-t` | Mỗi thứ tiếng một màu, dùng chung cho quả cầu và homepage |
| Quả cầu | `--g-*` | Đại dương, đất liền, viền nước, Việt Nam, bóng đêm |

Tailwind có sẵn class `bg-sea-50` tới `bg-sea-700`. Lưu ý là class `bg-white` và `text-white` của repo này đổi thành màu tối ở theme tối, nên chỗ cần trắng thật thì dùng token `--zs-*`.

Chữ nhỏ trên nền `#0cafd2` hoặc `#0090bf` phải màu đen. Chữ `#023c85` trên hai nền này dưới mức tương phản 4.5:1. Biến `--ink` của repo vẫn là đen, vì chữ độ mờ 55% bằng `#023c85` chỉ còn khoảng 3.2:1 và test tương phản `test/text-contrast.test.ts` sẽ fail.

## Chữ

| Font | Dùng cho | Khai báo |
| --- | --- | --- |
| Be Vietnam Pro 400, 600, 700, 800 | Header, footer, trang `/` | `app/layout.tsx`, class `font-ui` |
| Newsreader | Từ tiếng Anh và tiếng Tây Ban Nha trên trang `/` | `components/home/fonts.ts`, chỉ preload ở `/` |
| Serif có sẵn của máy | Chữ Hán | Không tải font, vì Noto Serif SC không có subset tiếng Trung để preload |
| Geist | Phần thân các trang chưa làm lại | `app/layout.tsx` |

Cỡ chữ theo tỉ lệ 1.333: 12, 16, 21, 28, 37.5, 50, 66.6 px. Tiêu đề đậm 800, letter-spacing âm từ -0.02em tới -0.04em. Câu dài không được xuống dòng giữa cụm như "tiếng Anh," hay "tiếng Tây Ban Nha": bọc cụm đó trong span `nowrap`.

## Bố cục

Mọi trang và header dùng chung một độ rộng `--container-page` và class `mx-auto max-w-page px-6`, để mép trái phải thẳng hàng. Ở 390 px lề hai bên là 16 tới 24 px và không có thanh cuộn ngang. Chiều cao header nằm ở biến `--header-h`: 64 px trên màn rộng, 96 px dưới 640 px. Anchor `#id` phải hiện dưới header.

Header gồm logo 3 vạch, 4 link Dịch, Lý thuyết, Luyện tập, Sổ tay và góc tài khoản. Footer gồm logo, 1 câu giới thiệu, nhóm Học, nhóm Tài khoản và dòng ©. Cả hai là `components/layout/SiteHeader.tsx` và `components/layout/SiteFooter.tsx`.

Trang có nhiều bố cục thì dùng chung component `LayoutPicker` (`components/ui/LayoutPicker.tsx`), như trang chi tiết từ và homepage. Lựa chọn nhớ theo trình duyệt. Script chạy trước khi vẽ trang đặt lựa chọn lên thẻ `<html>`, nên trang không nháy sang bố cục khác lúc tải.

## Animation

Easing nằm trong `app/globals.css`, dùng được như class Tailwind:

| Token | Đường cong | Dùng cho |
| --- | --- | --- |
| `--ease-enter` | `cubic-bezier(0.05, 0.7, 0.1, 1)` | Phần tử hiện vào |
| `--ease-std` | `cubic-bezier(0.2, 0, 0, 1)` | Đổi trạng thái, hover |
| `--ease-spring` | `linear(...)` hơi nảy | Nút, thẻ, mũi tên |

Luật chuyển động:

- Mỗi animation có bản thay thế khi người dùng bật giảm chuyển động (`prefers-reduced-motion`). Khi đó trang hiện trạng thái cuối, không bỏ nội dung. Hook đọc thiết lập này là `useReducedMotion` (`lib/hooks/useReducedMotion.ts`).
- Thứ gì chuyển động quá 5 giây, như quả cầu quay, phải có nút dừng (WCAG 2.2.2).
- Khối nội dung hiện dần một lần khi cuộn tới, lệch nhau theo thứ tự, bằng component `Reveal` (`components/home/Reveal.tsx`) và attribute `data-reveal`.
- Số đếm lên, cột biểu đồ mọc lên và thẻ lật chỉ chạy một lần và dưới 5 giây.
- Canvas dừng vẽ khi ra khỏi màn hình hoặc khi tab bị ẩn.
- Hover đổi màu trong 150 ms với `--ease-std`. Dịch chuyển và phóng to dùng `--ease-spring`, từ 160 tới 520 ms tùy độ lớn của phần tử.

## Viết CSS

- CSS riêng của một khu vực nằm trong CSS Module cạnh component, như `components/home/Landing.module.css` và `Home.module.css`.
- Biến CSS riêng cho từng phần tử, như thứ tự hiện `--i`, đặt qua rule `[data-*]` trong CSS Module. Type `CSSProperties` của React không nhận `--x` nếu không ép kiểu.
- Kiểm tra trên bản đã build ở 1440x900, 1280x720 và 390x844, theme sáng và tối, có và không có giảm chuyển động. Skill `/verify-ui` chứa các bước này.

## Hình mẫu

Owner duyệt các bản demo HTML ngày 2026-09-29. Ảnh dưới chụp bản đang chạy trên production.

Landing page cho người chưa đăng nhập. Quả cầu quay, tô màu các nước nói từng thứ tiếng, và từ vừa tra bay từ Hà Nội tới từng nơi.

![Landing page, phần đầu trang](images/ui-style/landing-hero.jpg)

Cuộn xuống thì quả cầu mở phẳng thành bản đồ, rồi tách thành 3 cột, mỗi cột một thứ tiếng và một con số về thứ tiếng đó.

![Quả cầu mở phẳng](images/ui-style/landing-unfold.jpg)

![Ba cột ngôn ngữ](images/ui-style/landing-lanes.jpg)

Theme tối dùng cùng bố cục, nền đen và dải xanh giữ nguyên.

![Landing page ở theme tối](images/ui-style/landing-hero-dark.jpg)

Homepage khi đã đăng nhập có 3 bố cục. Bàn học là mặc định.

![Bố cục Bàn học](images/ui-style/home-desk.jpg)

![Bố cục Ôn ngay](images/ui-style/home-today.jpg)

![Bố cục Quả cầu của tôi](images/ui-style/home-orbit.jpg)

Ở 390 px mọi thứ xếp một cột.

![Landing page ở 390 px](images/ui-style/landing-hero-390.jpg)
