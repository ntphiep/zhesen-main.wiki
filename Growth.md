# Growth

Hướng tăng trưởng của Zhesen: SEO (tối ưu để trang hiện trên Google), FTUE (first-time user experience, từ lần vào đầu tiên tới lần ôn đầu tiên), kênh thu hút, giữ chân, analytics (đo lượt vào), doanh thu, so với đối thủ. Production đo ngày 2026-10-04 bằng [`scripts/growth-probe.sh`](scripts/growth-probe.sh). Việc còn lại nằm ở [bảng ZHESEN](https://github.com/users/ntphiep/projects/2).

## Khuyến nghị xếp hạng

Tác động Cao là ảnh hưởng trực tiếp tới lượt vào từ Google hoặc tỉ lệ đăng ký. Công sức Thấp là sửa 1 tới 3 file, Trung bình là thêm route hoặc bảng, Cao là tính năng nhiều phần.

| # | Khuyến nghị | Tác động | Công sức | Trạng thái | Nguồn |
| --- | --- | --- | --- | --- | --- |
| 1 | Trang từ tiếng Trung hết lỗi 500 (吃, 水, 学习, 爱, 好) | Cao | Chưa rõ | Đã làm | `scripts/growth-probe.sh`, [commit fd2a461](https://github.com/ntphiep/zhesen-main/commit/fd2a461) |
| 2 | `/dictionary` hết lỗi 500 lúc có lúc không | Cao | Thấp | Chưa làm | `scripts/growth-probe.sh` |
| 3 | Title theo cách người Việt gõ, Open Graph (thẻ cho link chia sẻ) trên mọi trang, sitemap (file liệt kê URL) 9 file 166.307 URL, noindex (không đưa vào kết quả) cho entry không có nghĩa tiếng Việt, canonical (URL chính) cho `?q=` | Cao | Trung bình | Đã làm | `lib/dictionary/entryMetadata.ts`, `app/dictionary/sitemap.ts` |
| 4 | Search Console (công cụ của Google cho chủ site) và Bing Webmaster Tools; owner chọn tên miền riêng trước | Cao | Thấp | [#89](https://github.com/ntphiep/zhesen-main/issues/89) | [Public Suffix List](https://publicsuffix.org/list/public_suffix_list.dat) |
| 5 | Nút lưu của khách dẫn tới `/register`, giữ `next`, lưu từ sau khi đăng ký | Cao | Thấp | Đã làm | `components/lookup/AddToWordlistButton.tsx:29` |
| 6 | Vercel Web Analytics và Speed Insights | Cao | Thấp | Đang làm | [Vercel](https://vercel.com/docs/analytics/limits-and-pricing) |
| 7 | Phân trang danh sách từ theo trình độ bằng link server vẽ | Trung bình | Thấp | Đang làm | `components/vocabulary/LevelWordList.tsx` |
| 8 | Đăng nhập bằng Google | Cao | Trung bình | [#90](https://github.com/ntphiep/zhesen-main/issues/90) | [SpanishDict](https://help.spanishdict.com/article/179-how-to-create-an-account) |
| 9 | Manifest (file khai báo để cài site như app) | Trung bình | Thấp | Đã làm | `app/manifest.ts` |
| 10 | Web push (thông báo tới trình duyệt) nhắc ôn | Cao | Cao | [#91](https://github.com/ntphiep/zhesen-main/issues/91) | [WebKit](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/) |
| 11 | SMTP (máy chủ gửi mail) qua Amazon SES để đặt lại mật khẩu | Trung bình | Thấp tới Trung bình | [#92](https://github.com/ntphiep/zhesen-main/issues/92) | `infra/supabase/UPSTREAM.md:51` |
| 12 | Trang từ vẽ một bố cục thay vì sáu | Trung bình | Trung bình | Đang làm | `components/lookup/WordLayouts.tsx` |
| 13 | JSON-LD (dữ liệu có cấu trúc) BreadcrumbList; ảnh Open Graph riêng cho từng từ | Thấp tới Trung bình | Thấp tới Trung bình | Đang làm | [Google](https://developers.google.com/search/docs/appearance/structured-data/search-gallery) |
| 14 | TOEIC theo chủ đề và theo part thành URL riêng | Trung bình | Trung bình | [#93](https://github.com/ntphiep/zhesen-main/issues/93) | Google autocomplete |
| 15 | Streak freeze (giữ chuỗi khi nghỉ một ngày), mục tiêu ngày | Trung bình | Trung bình | Đang làm | [Duolingo](https://blog.duolingo.com/how-duolingo-streak-builds-habit/) |

## Tính năng còn thiếu so với đối thủ

| Tính năng | Đối thủ có | Trạng thái | Nguồn |
| --- | --- | --- | --- |
| Đăng nhập Google, Facebook, Apple | SpanishDict | [#90](https://github.com/ntphiep/zhesen-main/issues/90) | [SpanishDict](https://help.spanishdict.com/article/179-how-to-create-an-account) |
| Nhắc ôn hằng ngày | MochiMochi, Duolingo | [#91](https://github.com/ntphiep/zhesen-main/issues/91) | [Mochidemy](https://mochidemy.com/en/) |
| Đặt lại mật khẩu | Mọi đối thủ có tài khoản | [#92](https://github.com/ntphiep/zhesen-main/issues/92) | `infra/supabase/UPSTREAM.md:51` |
| Cài như app | Glosbe, ZIM, VDict, Hanzii | Đã làm | `scripts/growth-probe.sh` |
| Ảnh chia sẻ theo từ | ZIM, VDict | Đang làm | `scripts/growth-probe.sh` |
| Streak freeze, mục tiêu ngày | Duolingo | Đang làm | [Duolingo](https://blog.duolingo.com/how-duolingo-streak-builds-habit/) |
| Sổ từ chia sẻ công khai | Quizlet, Anki | [#94](https://github.com/ntphiep/zhesen-main/issues/94) | Google autocomplete |
| Tra chữ Hán bằng nét vẽ hoặc bộ | Hanzii | [#95](https://github.com/ntphiep/zhesen-main/issues/95) | [Hanzii](https://hanzii.net/search/word/%E5%AD%A6%E4%B9%A0) |
| Bộ đề luyện thi đầy đủ | Hanzii, hơn 100 đề HSK theo bên thứ ba | [#96](https://github.com/ntphiep/zhesen-main/issues/96) | [marlvel](https://marlvel.ai/api/llm/apps/education/hanzii-learn-chinese-hsk) |
| Tiện ích trình duyệt | Laban, add-on Firefox | [#97](https://github.com/ntphiep/zhesen-main/issues/97) | [firefox-stats](https://firefox-stats.com/d/laban-dictionary/reviews) |

## Từng mảng

### SEO

Người Việt tìm bằng cụm "take là gì" và "casa tiếng tây ban nha là gì"; ZIM và VDict đặt title theo cụm đó. Google gần như chỉ tới các từ qua link từ liên quan, vì danh sách A1 ghi 1.058 từ nhưng HTML có 40 link (suy luận). Lighthouse đo trên mobile cho trang take 76 điểm và trang chủ 52 điểm; chưa có số liệu người dùng thật.

### FTUE

Khách tra từ không cần tài khoản; lưu từ và ôn cần email với mật khẩu từ 8 ký tự. Không tạo phiên ẩn danh vì middleware từng tạo 122 tài khoản mà chỉ 1 có dữ liệu (`AGENTS.md`), nên tường đăng ký đứng ở lần lưu đầu tiên. Nút lưu và link giữa đăng nhập, đăng ký đã giữ `next`. Owner quyết định hai việc: cho lưu tạm vài từ trong trình duyệt trước khi đăng ký, và nút Google có trái luật "không ghi cách đăng nhập" không.

### Kênh thu hút

SEO là kênh chính vì Google chiếm 95,59 phần trăm lượt tìm kiếm tại Việt Nam. Nội dung lý thuyết cắt được thành video 30 tới 60 giây dẫn về đúng trang ([#93](https://github.com/ntphiep/zhesen-main/issues/93)). Quảng cáo trả phí chưa đáng chạy vì chưa đo được tỉ lệ đăng ký (suy luận).

### Giữ chân

Streak đã có ở trang chủ và sổ tay. Chưa có nhắc ôn, và chưa gửi được mail vì GoTrue không có máy chủ SMTP (`GOTRUE_SMTP_HOST` không được đặt). Duolingo ghi nhận streak 7 ngày làm khả năng hoàn thành khoá cao gấp 3,6 lần. Web push trên iPhone chỉ tới web app đã thêm vào màn hình chính, nên manifest là điều kiện. Cần đo D1, D7, D30 (tỉ lệ quay lại sau 1, 7, 30 ngày) để biết nhắc ôn có tác dụng.

### Analytics

`package.json` không có package analytics. CSP (danh sách nguồn mà trình duyệt cho trang tải) trong `next.config.ts` chỉ cho `connect-src` tới chính site, cdn.jsdelivr.net và Supabase, nên PostHog cần sửa CSP; Vercel Web Analytics có chạy được với CSP này hay không chưa xác minh. Đề xuất Vercel bản miễn phí trước, rồi funnel đăng ký ghi bằng bảng event trong Supabase. Luật Bảo vệ dữ liệu cá nhân số 91/2025/QH15 yêu cầu đồng ý rõ ràng, nên chỉ ghi event gắn user id cho tài khoản đã đăng ký (suy luận, không phải ý kiến pháp lý).

### Doanh thu

Chưa thu tiền cho tới khi đo được giữ chân; ủng hộ tự nguyện bằng VietQR ở footer hoặc trang tài khoản là mức tối thiểu. Gói Plus (thêm lượt AI, nhắc ôn nâng cao) hợp về dài hạn vì AI là chi phí cần bù, thu qua payOS hoặc VietQR. Quảng cáo hiển thị không hợp vì làm chậm trang và phá bảng màu đã chốt. AllSet Learning cấm site có quảng cáo dùng nội dung Chinese Grammar Wiki của họ; repo hiện không nạp nội dung đó (`supabase/migrations/0020_grammar_points.sql:8-11`).

## Bảng kiểm chứng

| Khẳng định | Mức | Nguồn |
| --- | --- | --- |
| 5 trên 10 trang từ tiếng Trung từng trả 500; 5 trang đó hiện trả 200 | đã kiểm chứng | `scripts/growth-probe.sh` |
| `/dictionary` trả 500 ở 4 trên 12 lượt đo; hiện 12 trên 12 lượt trả 200 | đã kiểm chứng | `scripts/growth-probe.sh` |
| Sitemap từ điển có 9 file với 166.307 URL, `/sitemap.xml` có 17 URL và không có `/practice`; `/manifest.webmanifest` trả 200 | đã kiểm chứng | `scripts/growth-probe.sh` |
| Title trang take là "take là gì? Nghĩa tiếng Việt"; zymurgy, không có nghĩa tiếng Việt, có `noindex`; `/dictionary?q=` có canonical `/dictionary` | đã kiểm chứng | `scripts/growth-probe.sh` |
| Trang take có 6 `h1` và 8.661 element; danh sách A1 ghi 1.058 từ, HTML có 40 link | đã kiểm chứng | `scripts/growth-probe.sh` |
| GoTrue không có máy chủ SMTP nên không có đặt lại mật khẩu | đã kiểm chứng | `infra/supabase/UPSTREAM.md:51`, `infra/supabase/docker-compose.yml` |
| `package.json` không có package analytics | đã kiểm chứng | `package.json` |
| `vercel.app` nằm trong Public Suffix List | đã kiểm chứng | [publicsuffix.org](https://publicsuffix.org/list/public_suffix_list.dat), dòng 16265 |
| ZIM và VDict đặt title dạng "là gì?" | đã kiểm chứng | `scripts/growth-probe.sh` |
| Người Việt gõ "X là gì", "X nghĩa tiếng việt là gì", "X tiếng tây ban nha là gì" | đã kiểm chứng | Google autocomplete, `scripts/growth-probe.sh` |
| Lighthouse mobile: trang take 76 điểm, trang chủ 52 điểm | đã kiểm chứng | Lighthouse 13.5.0, một lượt mỗi trang |
| AllSet cấm site có quảng cáo dùng nội dung của họ | đã kiểm chứng | [AllSet](https://resources.allsetlearning.com/chinese/grammar/Chinese_Grammar_Wiki:Copyrights) |
| Google chiếm 95,59 phần trăm lượt tìm kiếm tại Việt Nam tháng 6/2026 | lời người StatCounter | [StatCounter](https://gs.statcounter.com/search-engine-market-share/all/viet-nam) |
| SpanishDict cho đăng ký bằng Google, Facebook, Apple | lời người SpanishDict | [SpanishDict](https://help.spanishdict.com/article/179-how-to-create-an-account) |
| Streak 7 ngày tăng 3,6 lần khả năng hoàn thành khoá | lời người Duolingo | [Duolingo](https://blog.duolingo.com/how-duolingo-streak-builds-habit/) |
| Web push trên iOS chỉ tới web app đã thêm vào màn hình chính | lời người WebKit | [WebKit](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/) |
| Google tới các từ khác chủ yếu qua link từ liên quan | suy luận | HTML trang A1 chỉ có 40 link |
| Quảng cáo trả phí chưa đáng chạy | suy luận | Chưa có analytics để đo tỉ lệ đăng ký |
| Nút Google không trái luật "không ghi cách đăng nhập" | suy luận | Wiki UI style; cần owner xác nhận |
