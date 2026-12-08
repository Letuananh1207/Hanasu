part of 'practice_notifier.dart';

/// Log speech-to-text (R-CHAM-10).
extension _PracticeSttLog on PracticeNotifier {
  /// R-CHAM-10: ghi văn bản nghe được. Lỗi ghi log không được làm hỏng lần luyện.
  Future<void> _log(
    Card card,
    String transcript, {
    required bool matched,
  }) async {
    try {
      await _ref
          .read(sttLogRepositoryProvider)
          .add(
            SttLogEntry(
              at: _ref.read(clockProvider).now(),
              target: card.target,
              transcript: transcript,
              matched: matched,
            ),
          );
    } on Object {
      // Bỏ qua.
    }
  }
}
