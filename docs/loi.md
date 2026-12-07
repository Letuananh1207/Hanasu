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
- `chặn dùng` — không mở được app / không luyện tiếp được, văng app, mất tiến độ thẻ (tầng, lịch ôn), micro không thu, không đồng bộ được từ Anki.
- `khó chịu` — dùng được nhưng sai (nói đúng mà bị chấm trượt, sai tầng hoặc sai ngày đến hạn, vòng thời gian sai, chữ/âm sai).
- `nhỏ` — lệch giao diện, chính tả, hiệu ứng.

Mã `L-<số>` tăng dần, không dùng lại.

## Đang mở

## Đã xong
