# Tầng logic (`features/<f>/logic/`)

Chưa có code mẫu trong dự án — mẫu dưới là quy ước đã chốt (Riverpod 3, không codegen). Khi tính năng đầu tiên có
logic thật, thay mẫu bằng trích từ code và ghi đường dẫn file gốc.

## Quy tắc

- Không import `package:flutter/material.dart` / `widgets.dart` (`E-UIIMPORT`). Dùng `flutter_riverpod` được.
- Logic nghiệp vụ tính toán (chấm điểm phát âm, lịch ôn, chuỗi ngày học…) viết thành **hàm/lớp thuần**, không
  phụ thuộc Riverpod, để unit test trực tiếp. Notifier chỉ nối logic thuần với repository.
- Thời gian hiện tại lấy qua provider đồng hồ (`clockProvider` ở `lib/core/utils/clock.dart` khi cần lần đầu),
  không gọi `DateTime.now()` trong logic — để test cố định giờ.
- Repository lấy qua provider (`ref.watch(xRepositoryProvider)`), không `new` trong notifier.

## Mẫu

```dart
// lib/features/practice/logic/practice_notifier.dart
final practiceProvider =
    AsyncNotifierProvider<PracticeNotifier, PracticeState>(PracticeNotifier.new);

class PracticeNotifier extends AsyncNotifier<PracticeState> {
  @override
  Future<PracticeState> build() async {
    final repo = ref.watch(lessonRepositoryProvider);
    return PracticeState.initial(await repo.loadToday());
  }

  Future<void> submit(Answer answer) async {
    final current = state.requireValue;
    state = AsyncData(current.withAnswer(answer)); // logic thuần nằm trong PracticeState
  }
}
```

- Provider đơn giản (giá trị dẫn xuất) → `Provider((ref) => …)`.
- State bất biến: lớp `final` + `copyWith` viết tay (chưa dùng freezed).
