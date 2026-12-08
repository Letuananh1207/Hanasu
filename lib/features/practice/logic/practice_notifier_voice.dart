part of 'practice_notifier.dart';

/// Âm mẫu sau khi trượt (R-TANG-4, R-CHAM-12).
extension _PracticeVoice on PracticeNotifier {
  Future<bool> _voiceAvailable() async {
    try {
      return await _ref.read(modelVoiceProvider).available();
    } on Object {
      return false;
    }
  }

  Future<void> _playModel() async {
    final card = _card!;
    // R-CHAM-12: không có giọng đọc → bỏ bước phát mẫu, vào thẳng chờ nhắc lại.
    if (!_noVoice) {
      _emit();
      await _ref
          .read(modelVoiceProvider)
          .play(target: card.target, reading: card.reading);
    }
    if (!_ref.mounted || _repeat == null) return;
    _repeat = _repeat!.modelFinished();
    _emit();
  }
}

/// Nút loa trên thẻ trượt.
extension PracticeModelVoice on PracticeNotifier {
  /// Bấm loa lúc chờ nhắc lại → nghe lại âm mẫu.
  Future<void> replayModel() async {
    final repeat = _repeat;
    if (repeat == null || repeat.phase != RepeatPhase.awaitRepeat) return;
    if (_noVoice) return;
    _repeat = repeat.replayStarted();
    await _playModel();
  }
}
