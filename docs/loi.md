# Sổ lỗi Hanasu

| Lệnh | Làm gì |
|---|---|
| `/loi` | Liệt kê lỗi chưa `xong` (theo mức độ rồi mã) |
| `/loi <mô tả>` | Ghi lỗi, chưa sửa |
| `/loi sua [L-…]` | Sửa lỗi (không mã → lỗi đầu danh sách mở) |
| `/loi xong L-…` | Thử máy đạt → `xong` |
| `/loi mo L-…` | Thử máy vẫn lỗi → mở lại |

**Trạng thái:** `mới` → `đang sửa` → `chờ thử máy` → `xong` · `không sửa (<lý do>)` · `chờ thiết kế (<phiếu>)`

**Mức độ:**
- `chặn dùng` — không mở được app / không luyện tiếp được, văng app, mất tiến độ hoặc bản ghi âm, micro không thu.
- `khó chịu` — dùng được nhưng sai (chấm điểm sai, đếm ngày sai, chữ/âm sai, phải thao tác lại).
- `nhỏ` — lệch giao diện, chính tả, hiệu ứng.

Mã `L-<số>` tăng dần, không dùng lại.

## Đang mở

## Đã xong
