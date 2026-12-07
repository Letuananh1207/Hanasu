import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pha của lần đồng bộ Anki gần nhất trong lần mở app này.
enum SyncPhase {
  /// Chưa chạy (vừa mở app).
  idle,

  /// Chưa chọn deck — Trang chủ "Kết nối Anki để bắt đầu".
  notConfigured,
  syncing,
  done,

  /// Không đọc được Anki (chưa cài, mất quyền, lỗi đọc).
  failed,
}

/// Trạng thái đồng bộ cho Trang chủ (thiết kế 2026-12-08.2). Đặt ở tầng dữ liệu để Trang chủ đọc được mà không
/// import logic của tính năng `anki`.
final class AnkiSyncStatus {
  const AnkiSyncStatus(this.phase, {this.firstSync = false});

  static const idle = AnkiSyncStatus(SyncPhase.idle);

  final SyncPhase phase;

  /// Chưa từng đồng bộ xong lần nào — chỉ lần này Trang chủ hiện "Đang lấy từ của bạn từ Anki…".
  final bool firstSync;

  @override
  bool operator ==(Object other) =>
      other is AnkiSyncStatus && other.phase == phase && other.firstSync == firstSync;

  @override
  int get hashCode => Object.hash(phase, firstSync);

  @override
  String toString() => 'AnkiSyncStatus($phase, first: $firstSync)';
}

class AnkiSyncStatusNotifier extends Notifier<AnkiSyncStatus> {
  @override
  AnkiSyncStatus build() => AnkiSyncStatus.idle;

  void set(AnkiSyncStatus status) => state = status;
}

final ankiSyncStatusProvider =
    NotifierProvider<AnkiSyncStatusNotifier, AnkiSyncStatus>(AnkiSyncStatusNotifier.new);
