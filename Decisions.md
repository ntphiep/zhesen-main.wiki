# Decisions

Hai quyết định hạ tầng đã nghiên cứu xong. Mỗi mục ghi kết luận, số đo dẫn tới kết luận đó,
phần đã làm, và điều kiện phải xem lại.

---

## 1. Không chuyển database đi đâu cả

Nghiên cứu 2026-09-16. Trạng thái: **đã kết luận, phần cần làm đã làm xong.**

Nút thắt không nằm ở database engine mà ở khoảng cách mạng. `lex.search` chỉ tốn 46,3 ms
bên trong Postgres, trong khi người dùng chờ 319 tới 582 ms. Vercel Function khi đó chạy ở
`iad1` Washington còn Supabase ở `ap-northeast-2` Seoul, nên mỗi cache miss đi Việt Nam sang
Washington sang Seoul rồi quay về.

```mermaid
graph LR
  U["Người dùng<br/>Việt Nam"] -->|"trước"| W["Vercel Function<br/>iad1 Washington"]
  W --> S["Supabase Postgres<br/>ap-northeast-2 Seoul"]
  U -->|"sau"| K["Vercel Function<br/>icn1 Seoul"]
  K --> S
  style W fill:#fde2e2,stroke:#c0392b
  style K fill:#e2f6e2,stroke:#27ae60
```

| Phương án | Search tiếng Trung | Latency ước tính khi cache miss | Chi phí thấp nhất mỗi tháng | File phải sửa |
| --- | --- | --- | --- | --- |
| **Giữ Supabase, pin region** | giữ nguyên PGroonga | **khoảng 140 ms** | 0 USD, hoặc 25 USD gói Pro | **0** |
| Aurora Serverless v2 | mất PGroonga, viết lại bằng `pg_bigm` | khoảng 110 ms, cộng 15 giây khi resume | 73 USD | 9 |
| RDS `db.t4g.micro` | mất PGroonga, viết lại bằng `pg_bigm` | khoảng 110 ms | 20,55 USD | 9 |
| SQLite FTS5 tĩnh trên CloudFront | mất hẳn tiếng Trung | khoảng 20 ms | dưới 1 USD | 9, cộng viết mới tầng query |
| OpenSearch Serverless | viết lại toàn bộ ranking | chưa đo | 350,40 USD | 9, cộng viết mới tầng query |

Ba điểm quyết định:

- PGroonga đang làm việc thật. `lex.search('习', ['zh'], 8)` trả về `学习`, mà `习` không phải
  prefix của `学习` và các nhánh còn lại đều bị chặn theo ngôn ngữ. Không dịch vụ AWS nào có
  PGroonga, nên mọi phương án migration đều mất search tiếng Trung.
- Không phương án AWS nào rẻ hơn Supabase Pro khi đã cộng PostgREST, auth, connection pooling,
  backup và monitoring, những thứ Supabase tính trong giá.
- Dung lượng chật nhưng chưa vỡ: 383 MB trên trần 500 MB của gói Free. Gói Pro cho 8 GB.

**Đã làm:** `vercel.json` pin function về `icn1` Seoul, và `lex.suggest` đã dùng được trigram
index (migration `0034`).

**Đã làm một phần, khác với khuyến nghị gốc:** báo cáo 2026-09-16 đề nghị đổi 17 chỗ
`revalidate: 3600` thành `revalidate: false`. Không đặt `false`, vì chưa có gì gọi
`POST /api/revalidate` tự động nên dữ liệu sẽ đóng băng vĩnh viễn. Thay vào đó cửa sổ nâng lên
một tuần ngày 2026-09-22 (`LEX_REVALIDATE` = 604800). Đó vẫn là bảo đảm freshness duy nhất, nên
sau mỗi lần nạp dữ liệu phải gọi `/api/revalidate` bằng tay.

**Xem lại khi:** database vượt 450 MB, hoặc khi thương mại hoá. Lúc đó mua Supabase Pro 25 USD;
cộng Vercel Pro 20 USD là 45 USD một tháng cho toàn bộ hạ tầng, vì gói Vercel Hobby cấm dùng
cho mục đích thương mại.

**Cập nhật 2026-09-22:** database đã lên 455 MB sau đợt ghi 27.964 nghĩa tiếng Việt qua Azure,
qua ngưỡng 450 MB ở trên. Điều kiện xem lại đã tới. Ngoài dung lượng còn một triệu chứng thứ hai:
tám lượt tra tiếng Việt gửi đồng thời thì sáu lượt trả statement timeout (issue #7), vì
`shared_buffers` 224 MB không giữ nổi 455 MB dữ liệu. Nâng gói hay không là quyết định còn mở.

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
