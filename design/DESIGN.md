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

## Icon

Nét mảnh (stroke 1.8, lưới 24; bộ đầy đủ ở `docs/components.md` → Icon), bo tròn đầu nét: mic, đóng (X), bóng đèn (gợi ý), dấu tích, ba chấm (cài đặt). Flutter: dùng đúng SVG của bộ icon (`design/source/Icons.dc.html`, tên `AppIcons.*`), không dùng gói icon có sẵn.
