part of 'practice_notifier.dart';

/// Hỏi cách đọc lần đầu trên thẻ kết quả (thiết kế `PracticeReading*` 2026-12-08.8, `FailReading*` 2026-12-08.9;
/// R-VAO-7).
extension PracticeReadingAsk on PracticeNotifier {
  /// Chọn một cách đọc: lưu (`readingSource` = `user`, không hỏi nữa). Đạt → chuyển thẻ như thường; trượt → phát âm mẫu
  /// theo cách vừa chọn rồi nhắc lại như cũ.
  Future<void> chooseReading(String reading) async {
    final card = _cards[_before?.ankiNoteId];
    if (!_askReading || _readingChosen != null || card == null) return;
    _readingChosen = reading;
    if (_repeat == null) {
      _emit();
      _scheduleAdvance();
      await _save(card.withChosenReading(reading));
      return;
    }
    // Âm mẫu đọc theo thẻ đã lưu → lưu trước khi phát.
    await _save(card.withChosenReading(reading));
    if (!_ref.mounted || _repeat == null) return;
    await _startModel();
  }

  Future<void> _startModel() async {
    _repeat = _repeat!.modelStarted();
    await _playModel();
  }
}
