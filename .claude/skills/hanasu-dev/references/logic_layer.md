# Tầng logic (`features/<f>/logic/`)

Code mẫu thật: logic thuần `lib/features/practice/logic/grading.dart`, `session.dart`, `repeat_step.dart`; notifier
`lib/features/practice/logic/practice_notifier.dart` (AsyncNotifier.autoDispose, nối kho + speech qua provider);
đồng hồ `lib/core/utils/clock.dart` (`clockProvider`, `studyDay` — ngày học bắt đầu 4:00). Mẫu dưới là dạng rút gọn.

## Quy tắc

- Không import `package:flutter/material.dart` / `widgets.dart` (`E-UIIMPORT`). Dùng `flutter_riverpod` được.
- Logic nghiệp vụ (chuyển tầng R-TANG, lịch ôn R-LICH, hàng đợi phiên R-PHIEN, so từ đích R-CHAM-3, lọc thẻ vào
  R-VAO) viết thành **hàm/lớp thuần**, không phụ thuộc Riverpod, để unit test trực tiếp theo sổ quy tắc. Notifier chỉ
  nối logic thuần với repository.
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
    final repo = ref.watch(cardRepositoryProvider);
    return PracticeState.start(await repo.dueCards(ref.read(clockProvider).today()));
  }

  Future<void> submit(Attempt attempt) async {
    final current = state.requireValue;
    state = AsyncData(current.withAttempt(attempt)); // chuyển tầng / lịch ôn là logic thuần
  }
}
```

- Provider đơn giản (giá trị dẫn xuất) → `Provider((ref) => …)`.
- State bất biến: lớp `final` + `copyWith` viết tay (chưa dùng freezed).
