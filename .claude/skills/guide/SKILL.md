---
name: guide
description: Trợ giúp các lệnh của dự án Hanasu — "có những lệnh gì", "dùng lệnh nào để…", "lệnh X làm gì". Chỉ đọc, không chạy lệnh nào khác.
argument-hint: "[<tên skill> | <việc muốn làm>]"
---

# /guide — trợ giúp

Tham số: $ARGUMENTS

Chỉ đọc. **Mỗi lần chạy đọc thật** frontmatter (`name`, `description`, `argument-hint`) và bảng lệnh (nếu có) của mọi
`.claude/skills/*/SKILL.md` — không dùng danh sách nhớ sẵn.

## Không tham số

1. Bảng `Lệnh · Làm gì · Cửa sổ`:
   - Cửa sổ: `ui-design` → **ngoài VS Code** (claude.ai/code hoặc tab Code của app máy tính); `hanasu-dev` → **tự gọi**
     (Claude tự đọc trước khi sửa code, không cần gõ); còn lại → **VS Code**.
2. Các luồng thường dùng — chỉ ghi luồng mà mọi skill trong đó đều có thật:
   - Tính năng mới: `/lead <yêu cầu>` → duyệt → `/lead tiếp`
   - Lỗi: `/loi <mô tả>` → `/loi sua L-…` → thử máy → `/loi xong L-…` hoặc `/loi mo L-…`
   - Giao diện: `/ui-apply phieu <yêu cầu>` → chép khối sang `/ui-design` → vẽ, "chốt" → `/ui-apply`
   - Kiểm màn: `/ui-apply kiem <Màn>`
3. Lệnh máy hay dùng: `dart tool/check.dart --changed` · `dart tool/rule_trace.dart` · `dart tool/guard.dart pre-commit`.

## `/guide <tên skill>`

Chi tiết một skill: mục đích, bảng lệnh, 2–3 ví dụ gõ thật hợp với Hanasu (vd. `/lead thêm màn luyện nói theo câu mẫu`,
`/loi bấm ghi âm không thu được tiếng`).

## `/guide <việc muốn làm>`

Một lệnh nên dùng + cửa sổ + câu lệnh gõ sẵn trong khối code. Không tự chạy.
