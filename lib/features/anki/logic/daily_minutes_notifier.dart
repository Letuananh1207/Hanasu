import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../budget/data/budget_repository.dart';
import '../../cards/data/card_repository.dart';
import 'daily_budget.dart';

/// Phần phút luyện mỗi ngày trong khay Cài đặt (thiết kế 2026-12-08.7, `SettingsMinutes*`).
final class DailyMinutesView {
  const DailyMinutesView({
    required this.chosen,
    required this.fromTomorrow,
    required this.estimate,
  });

  /// Nút đang chọn (R-NGAN-1).
  final int chosen;

  /// Đã chọn khác giá trị đang áp hôm nay → "Áp dụng từ ngày mai".
  final bool fromTomorrow;

  /// "≈ N từ mới mỗi ngày" theo giá trị đang chọn (R-NGAN-2); 0 → "Chỉ đủ thời gian ôn từ đến hạn".
  final int estimate;
}

final dailyMinutesProvider =
    AsyncNotifierProvider.autoDispose<DailyMinutesNotifier, DailyMinutesView>(
      DailyMinutesNotifier.new,
    );

class DailyMinutesNotifier extends AsyncNotifier<DailyMinutesView> {
  @override
  Future<DailyMinutesView> build() => _read();

  /// Bấm một nút phút: lưu ngay, áp từ ngày học hôm sau (R-NGAN-1).
  Future<void> choose(int minutes) async {
    final budget = ref.read(budgetRepositoryProvider);
    final today = _today();
    await budget.saveMinutes(
      (await budget.minutes()).choose(minutes, today: today),
    );
    if (!ref.mounted) return;
    state = AsyncData(await _read());
  }

  DateTime _today() => studyDay(ref.read(clockProvider).now());

  Future<DailyMinutesView> _read() async {
    final budget = ref.read(budgetRepositoryProvider);
    final today = _today();
    final minutes = await budget.minutes();
    final params = await budget.state();
    final due = await ref.read(cardRepositoryProvider).dueCards(today);
    return DailyMinutesView(
      chosen: minutes.chosen,
      fromTomorrow: minutes.chosen != minutes.valueOn(today),
      // Như R-NGAN-2 lúc đầu ngày: thẻ đến hạn không tính từ mới vào hôm nay, thông số đã hiệu chỉnh.
      estimate: newWordsToday(
        dailyMinutes: minutes.chosen,
        dueCount: due.where((c) => c.addedOn != today).length,
        secPerCard: params.secPerCard,
        cardsPerWord: params.cardsPerWord,
        halved: params.gateOn,
      ),
    );
  }
}
