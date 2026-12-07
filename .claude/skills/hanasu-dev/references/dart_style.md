# Phong cách Dart

- Lint: `flutter_lints` (`analysis_options.yaml`). `flutter analyze` sạch trước khi báo xong.
- Định dạng: `dart format` mặc định (80 cột) cho file mình sửa; không format hàng loạt file không đụng tới.
- Tên: lớp `UpperCamel`, biến/hàm `lowerCamel`, file `snake_case`, hằng không viết HOA (`AppColors.textPrimary`).
- Lớp chỉ chứa hằng: `abstract final class X { static const … }` (mẫu `lib/core/theme/app_colors.dart`).
- Comment: tiếng Việt, `///` cho API công khai; nói **vì sao**, không nhắc lại code.
- `const` constructor mọi chỗ được.
- Async: `async/await`; không `.then` lồng nhau. Không bỏ quên Future (`unawaited(...)` nếu cố ý).
- Lỗi: tầng dữ liệu ném lỗi có kiểu (`class LessonLoadException implements Exception`); UI hiển thị qua
  `AsyncValue.error`. Không `catch (_) {}` nuốt lỗi.
- Không `print`; dùng `debugPrint` khi thật cần, xoá trước commit.
