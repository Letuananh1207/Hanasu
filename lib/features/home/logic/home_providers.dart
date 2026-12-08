import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../anki/data/anki_sync_status.dart';
import '../../cards/data/card_repository.dart';

/// Số thẻ đến hạn hôm nay, cập nhật mỗi khi kho thẻ đổi.
final _dueCountStreamProvider = StreamProvider.autoDispose<int>((ref) {
  final today = studyDay(ref.watch(clockProvider).now());
  return ref.watch(cardRepositoryProvider).watchDueCount(today);
});

/// Số từ cần nói hôm nay (Trang chủ, R-PHIEN-4, R-PHIEN-6) = thẻ đến hạn, kể cả thẻ tốt nghiệp đến lịch kiểm tra lại
/// và từ mới vào app hôm nay (vào là đến hạn ngay). Thẻ được ghi lịch mới ngay sau lần thử đầu → số giảm dần trong
/// phiên; thẻ chèn lại không làm tăng số. null = đang đọc (R-TN-3: chưa đọc xong không hiện "0").
final dueTodayCountProvider = Provider.autoDispose<int?>(
  (ref) => ref.watch(_dueCountStreamProvider).value,
);

/// Trạng thái Trang chủ (thiết kế 2026-12-08.2).
enum HomeView {
  /// Số từ hôm nay + "Bắt đầu" (`Main`; 0 từ → `HomeEmpty`).
  words,

  /// `HomeNotConnected`.
  notConnected,

  /// `HomeSyncing` — chỉ lần đồng bộ đầu tiên.
  syncing,

  /// `HomeReadError` — không đọc được Anki và chưa có từ nào.
  readError,
}

/// Có thẻ nào trong app chưa — đọc lại mỗi khi trạng thái đồng bộ đổi.
final _hasCardsProvider = FutureProvider.autoDispose<bool>((ref) async {
  ref.watch(ankiSyncStatusProvider);
  return (await ref.watch(cardRepositoryProvider).all()).isNotEmpty;
});

/// Thứ tự ưu tiên (screen_specs): chưa kết nối → đang đồng bộ lần đầu → lỗi đọc mà chưa có thẻ → số từ hôm nay.
final homeViewProvider = Provider.autoDispose<HomeView>((ref) {
  final status = ref.watch(ankiSyncStatusProvider);
  return switch (status.phase) {
    SyncPhase.notConfigured => HomeView.notConnected,
    SyncPhase.syncing when status.firstSync => HomeView.syncing,
    // Chưa biết có thẻ hay không → coi như có, tránh nháy màn lỗi.
    SyncPhase.failed when !(ref.watch(_hasCardsProvider).value ?? true) =>
      HomeView.readError,
    _ => HomeView.words,
  };
});

/// Dải "Không đọc được Anki lần này" dưới đáy (`HomeSyncFailed`): lần đồng bộ gần nhất lỗi nhưng đã có từ.
final homeSyncFailedProvider = Provider.autoDispose<bool>(
  (ref) =>
      ref.watch(ankiSyncStatusProvider).phase == SyncPhase.failed &&
      ref.watch(homeViewProvider) == HomeView.words,
);
