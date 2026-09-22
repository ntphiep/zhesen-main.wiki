# Decisions

Hai quyết định hạ tầng đã nghiên cứu xong. Mỗi mục ghi kết luận, số đo dẫn tới kết luận đó,
phần đã làm, và điều kiện phải xem lại.

---

## 1. Chuyển database sang AWS EC2, chạy Supabase self-hosted

Quyết định 2026-09-22. Trạng thái: **đã làm, cutover 2026-09-23** (issue #57). Project
Supabase Cloud `cvltsyoweddhpkomuevz` giữ nguyên, đóng băng, tới 2026-10-23 làm đường
rollback.

Vấn đề là dung lượng. Gói Free của Supabase cho 500 MB; chạm trần thì database chuyển sang
chế độ chỉ đọc cho tới khi xuống dưới 475 MB. Database đang ở 455 MB, trong đó dữ liệu từ
điển khoảng 197 MB và hai index PGroonga chiếm 91 MB cố định. Mở rộng vốn tiếng Anh (issue
#36) hay nạp thêm bất kỳ nguồn nào đều bị chặn. Triệu chứng thứ hai cùng gốc: gói Free cho
0,5 GB RAM, `shared_buffers` 224 MB không giữ nổi 455 MB, nên tám lượt tra tiếng Việt gửi
đồng thời thì sáu lượt trả statement timeout (issue #7).

| Phương án | Dung lượng | Search tiếng Trung | Tháng | Sửa code |
| --- | --- | --- | --- | --- |
| Supabase Pro | 8 GB | giữ PGroonga | 25 USD tiền mặt | 0 |
| **EC2 Seoul chạy Supabase self-hosted** | tuỳ đĩa | giữ PGroonga | 23 tới 38 USD, credit trả | **0** |
| RDS Postgres | tuỳ đĩa | mất PGroonga, viết lại; vẫn cần một máy cho auth và PostgREST | khoảng 40 USD | 9 file |
| Aurora Serverless v2 | tuỳ | mất PGroonga | từ 73 USD | 9 file |

Chọn EC2 vì ba điều. Credit AWS 163,70 USD trả tiền máy được khoảng bảy tháng, Pro thì không
dùng credit được. App chỉ đọc `NEXT_PUBLIC_SUPABASE_URL` và anon key, nên chạy nguyên bộ
Supabase bằng Docker trên EC2 là đổi một biến môi trường, không sửa code, giữ PGroonga, auth
và RLS. Máy riêng cho phép cài thêm thứ khác về sau. Marketplace bị loại vì credit không trả;
Aurora bị loại vì giá.

```mermaid
graph LR
  V["Vercel icn1 Seoul"] --> CF["CloudFront, HTTPS"]
  CF -->|"VPC origin"| E["EC2 Seoul: Envoy, GoTrue, PostgREST,<br/>Postgres 17.6 với PGroonga"]
  E --> SES["SES, email xác nhận"]
  E -.-> S3["S3 và EBS snapshot, backup hằng ngày"]
```

**Đã làm trước đó, giữ nguyên:** nghiên cứu 2026-09-16 đo `lex.search` tốn 46,3 ms trong
Postgres trong khi người dùng chờ 319 tới 582 ms, nguyên nhân là function Vercel ở Washington
còn database ở Seoul. `vercel.json` đã pin function về `icn1` Seoul. Kết luận "không chuyển
database" hôm đó dựa trên dung lượng 383 MB còn chỗ; điều kiện xem lại là vượt 450 MB, đã tới.

**Xem lại khi:** credit hết, dự kiến khoảng tháng 4 năm 2027. Lúc đó so tiền mặt cho EC2 với
Supabase Pro 25 USD.

---

## 2. Chuyển 699 file phát âm khỏi Wikimedia, nhưng chỉ sau phần ghi công tác giả

Nghiên cứu 2026-09-17. Trạng thái: **đã kết luận, chưa làm gì.**

App đang hotlink thẳng vào `upload.wikimedia.org`. Chuyển sang S3 `ap-northeast-2` đặt sau
CloudFront nhanh hơn rõ rệt, nhưng nó biến zhesen từ bên nhúng thành bên phân phối lại, nên
phải làm phần ghi công trước.

| Phương án | TTFB từ Việt Nam | Chi phí ở mức tăng trưởng |
| --- | --- | --- |
| **Giữ Wikimedia (đang chạy)** | 167 ms khi nóng, **411 ms khi nguội** | 0 USD |
| S3 Seoul trực tiếp | 277 ms | 0,112 USD |
| **S3 Seoul sau CloudFront (khuyến nghị)** | **32,3 ms** khi cache hit | 0,007 USD |
| Supabase Storage | chưa đo được | 0 USD, nhưng ăn vào hạn mức egress của từ điển |

Chi phí không phân biệt được phương án nào: cả bốn đều dưới 0,12 USD một tháng. Chỉ có hai
thứ quyết định.

- **Latency.** CloudFront phục vụ từ PoP Hà Nội, nhanh hơn Wikimedia 379 ms khi file nguội.
  Trạng thái nguội mới là thường gặp: 20 trên 25 file đo được `age = 0`.
- **Giấy phép.** 647 trên 699 file có `AttributionRequired = true` theo Commons API, và app
  hiện không hiển thị dòng ghi công nào. Cột `lex.pronunciations.attribution` đã có sẵn từ
  migration `0003` nhưng không chỗ nào đọc nó.

Thứ tự làm, bước một là bắt buộc và đắt nhất:

```mermaid
graph TD
  A["1. Lấy Artist và LicenseShortName<br/>từ Commons API cho 699 file<br/>hiện dòng ghi công trong UI"] --> B["2. Copy file sang S3 ap-northeast-2<br/>dựng CloudFront distribution"]
  B --> C["3. Migration ghi lại audio_url<br/>đổi media-src trong next.config.ts"]
  A -.->|"nếu không làm bước 1"| X["Giữ nguyên Wikimedia"]
  style A fill:#fff3cd,stroke:#b8860b
  style X fill:#fde2e2,stroke:#c0392b
```

**Xem lại khi:** người dùng thật bắt đầu nhận HTTP 429 từ Wikimedia, lúc đó chuyển ngay và bỏ
điều kiện làm bước 1 trước, vì khi đó nút phát âm đang hỏng chứ không phải chậm. Hoặc khi dự
án bắt đầu tự sinh audio, vì lúc đó cần object store dù sao đi nữa.
