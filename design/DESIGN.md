# Hanasu — Thông số giao diện

Phong cách: tối giản, chuyên nghiệp (giống ChatGPT / Claude). Nền trắng, chữ gần đen, nút đen bo tròn hoàn toàn, chỉ một màu xanh cho trạng thái "Đạt".

Thiết kế gốc: https://claude.ai/artifact/DN49R3qoBkaaMerSpw1nZB
File HTML từng màn hình nằm trong thư mục `design/` (mở bằng trình duyệt để xem cấu trúc; cần `support.js` của canvas nên có thể hiển thị không đầy đủ khi mở ngoài canvas).

## Màu

| Token | Hex | Dùng cho |
| --- | --- | --- |
| `background` | `#FFFFFF` | Nền màn hình |
| `surface` | `#F7F7F5` | Thẻ kết quả |
| `surfaceMuted` | `#F3F3F1` | Vòng ngoài nút mic |
| `border` | `#E7E7E4` | Viền |
| `track` | `#EFEFEC` | Nền thanh tiến độ, nền vòng thời gian |
| `textPrimary` | `#1A1A1A` | Chữ chính, nút chính, nút mic |
| `textSecondary` | `#5F5F5F` | Chữ phụ (đạt tương phản 4.5:1 trên nền trắng) |
| `success` | `#0B7A52` | Dấu "Đạt" |
| `successTint` | `#DCEFE7` | Nền tô sáng từ đích |
| `successText` | `#0B5D3F` | Chữ trong vùng tô sáng |

## Chữ

- Latin / tiếng Việt: **Inter** (400, 500, 600)
- Tiếng Nhật: **Noto Sans JP** (400, 500, 700)

| Vai trò | Cỡ | Đậm |
| --- | --- | --- |
| Số từ hôm nay (trang chủ) | 64 | 600 |
| Nghĩa tiếng Việt (tầng 1–2) | 36 | 600 |
| Tình huống (tầng 3) | 24 | 600, line-height 1.4 |
| Câu tiếng Nhật đã nói | 18 | 400, line-height 1.6 |
| Chữ thường | 15–17 | 400–500 |
| Chữ phụ | 14 | 400 |

## Kích thước

| Thành phần | Giá trị |
| --- | --- |
| Khung thiết kế | 390 × 844 |
| Nút mic (trang chủ) | 96, vòng ngoài 10 |
| Nút mic (luyện) | 88, vòng ngoài 10 |
| Vòng thời gian | đường kính 116, nét 4, chạy theo chiều kim đồng hồ từ đỉnh |
| Thanh tiến độ | cao 4, bo tròn hoàn toàn |
| Thẻ kết quả | bo góc 20, padding 18 |
| Vùng chạm tối thiểu | 44 × 44 |
| Lề ngang màn hình | 20–28 |

## Bố cục (2026-12-08.10) · artboard `Layout`

Khung 390 × 844; mọi artboard vẽ sẵn thanh trạng thái và thanh home để thấy chỗ thật.

| Mốc | Giá trị | Ghi chú |
| --- | --- | --- |
| Vùng an toàn trên | 0–47 (`safeTop`) | không đặt chữ / nút; code dùng `SafeArea` |
| Header | y 51–95 (cao 44, cách vùng an toàn 4) | Đóng / logo, tiến độ, ba chấm |
| Đề bài | bắt đầu y 183 (`contentTop` 80 dưới header) | **neo cố định**, không căn giữa; nghĩa / tình huống quanh đường 1/3 (y 281) |
| Thẻ kết quả, gợi ý | dưới đề, cách 28 | mọc xuống, đề không nhảy |
| Vùng ngón cái | y 563–844 (1/3 dưới) | nút chính nằm đây |
| Nút chính | tâm y 676 (`actionCenter` 168 từ đáy) | mic Luyện, "Bắt đầu" Trang chủ, nút đen khi không có mic — cùng một chỗ |
| Nút phụ (Gợi ý) | cao 44 dưới nút chính | giữ chỗ khi ẩn để mic không dịch |
| Vùng an toàn dưới | 810–844 (`safeBottom`) | đáy khay chừa đúng 34 |
| Khay cao | từ y 59 (`sheetTop`) | khay con vẫn từ y 120 |

Luật thị giác: (1) đề neo cố định, nội dung trạng thái mọc xuống dưới; (2) nút chính một chỗ trong vùng ngón cái;
(3) mỗi màn một điểm nhấn — một khối đen đặc (nút chính) và một cỡ chữ lớn nhất; (4) đọc trên xuống: điều hướng → đề →
kết quả → hành động; trạng thái ngắn ("Đang nghe…", báo nhẹ) ngay trên nút chính.

## Icon

Nét mảnh (stroke 1.8, lưới 24; bộ đầy đủ ở `docs/components.md` → Icon), bo tròn đầu nét: mic, đóng (X), bóng đèn (gợi ý), dấu tích, ba chấm (cài đặt). Flutter: dùng đúng SVG của bộ icon (`design/source/Icons.dc.html`, tên `AppIcons.*`), không dùng gói icon có sẵn.
