import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../cards/data/card_repository.dart';

/// Số thẻ đến hạn hôm nay, cập nhật mỗi khi kho thẻ đổi.
final _dueCountStreamProvider = StreamProvider.autoDispose<int>((ref) {
  final today = studyDay(ref.watch(clockProvider).now());
  return ref.watch(cardRepositoryProvider).watchDueCount(today);
});

/// Số từ cần nói hôm nay (Trang chủ, R-PHIEN-4, R-PHIEN-6) = thẻ đến hạn, kể cả thẻ tốt nghiệp đến lịch kiểm tra lại
/// và từ mới vào app hôm nay (vào là đến hạn ngay). Thẻ được ghi lịch mới ngay sau lần thử đầu → số giảm dần trong
/// phiên; thẻ chèn lại không làm tăng số.
final dueTodayCountProvider = Provider.autoDispose<int>(
  (ref) => ref.watch(_dueCountStreamProvider).value ?? 0,
);
