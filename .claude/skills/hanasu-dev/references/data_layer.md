# Tầng dữ liệu (`features/<f>/data/`)

Chưa có code mẫu, chưa chọn gói lưu trữ / mạng. Quy ước đã chốt:

- Không import gói UI Flutter (`E-UIIMPORT`), không import `logic/`, `ui/` (`E-LAYER`).
- Mỗi repository có **lớp trừu tượng + một bản thật + provider**, để test ghi đè bằng bản giả:

```dart
// lib/features/lesson/data/lesson_repository.dart
abstract interface class LessonRepository {
  Future<List<Lesson>> loadToday();
}

final lessonRepositoryProvider = Provider<LessonRepository>(
  (ref) => throw UnimplementedError('ghi đè trong main hoặc test'),
);
```

- Model: lớp `final`, trường `final`, `fromJson`/`toJson` viết tay, `==`/`hashCode` khi cần so sánh.
- Nội dung học (câu tiếng Nhật, furigana, audio mẫu) để trong file dữ liệu (`assets/…` hoặc từ server), đọc qua
  repository — không viết thẳng trong code.
- Thêm gói lưu trữ / mạng là quyết định lớn → ghi `decisions/000N-<tên>.md` + cập nhật file này.
- Đổi định dạng dữ liệu đã lưu trên máy người dùng → phải có bước chuyển đổi và test cho dữ liệu cũ.
