import '../../../core/speech/speech.dart';
import 'hints.dart';

/// Đề bài theo tầng (R-CHAM-1): tầng 1–2 nghĩa tiếng Việt, tầng 3 tình huống tiếng Việt.
enum PromptKind {
  meaning,
  situation,

  /// Tầng 3 không có tình huống: nghĩa + nói một câu có từ đích và một từ nội dung khác (R-CHAM-1, R-CHAM-14).
  sentence,
}

/// Các trạng thái màn Luyện (design/docs/screen_specs.md). Gợi ý đã mở nằm ở [PracticeViewState.hintsOpened].
enum PracticePhase {
  /// Chờ nói ("Giữ để nói").
  waiting,

  /// Đang thu ("Đang nghe…").
  listening,

  /// Vừa thả mic, chờ kết quả nhận dạng (PracticeRecognizing).
  recognizing,

  /// Kết quả đạt, đang tự chuyển thẻ.
  passed,

  // Kết quả trượt (design Fail*, R-CHAM-7, R-TANG-4, R-NHAC). Tự chạy, người học chỉ thao tác ở bước nhắc lại.

  /// Trượt vì hết giờ (FailTimeout, tầng 2–3).
  failTimeUp,

  /// Trượt vì đã mở hết 3 gợi ý (FailHints).
  failHintsUsedUp,

  /// Đang phát âm mẫu (FailModel).
  failPlayingModel,

  /// Chờ nhắc lại — chờ mãi, không tự chuyển (FailRepeat, R-NHAC-1).
  failAwaitRepeat,

  /// Đang nghe lần nhắc lại (FailRepeatListening).
  failRepeatListening,

  /// Nhắc lại chưa khớp lần 1, đang phát mẫu lại (FailRepeatMismatch, R-NHAC-3).
  failRepeatMismatch,

  /// Nhắc xong, thẻ quay lại trong phiên (FailDone, R-PHIEN-5).
  failDone,

  /// Nhắc xong, trượt lần 3 → gặp lại ngày mai (FailDoneLast, R-PHIEN-5).
  failDoneLast,

  /// Đã bấm "Tôi đã nói đúng" (FailClaimed, R-CHAM-9).
  failClaimed;

  bool get isFail => index >= PracticePhase.failTimeUp.index;

  /// Nút "Tôi đã nói đúng" có ở trạng thái này (R-CHAM-9; design screen_specs "Kết quả trượt").
  bool get canClaimCorrect => switch (this) {
    failTimeUp ||
    failHintsUsedUp ||
    failPlayingModel ||
    failAwaitRepeat ||
    failRepeatMismatch => true,
    _ => false,
  };

  /// Đang phát âm mẫu → nút loa đang phát.
  bool get playingModel =>
      this == failPlayingModel || this == failRepeatMismatch;

  /// Mic bật trong bước nhắc lại.
  bool get micEnabledInFail =>
      this == failAwaitRepeat || this == failRepeatListening;
}

/// Dữ liệu màn Luyện cần để vẽ, do `PracticeNotifier` sinh ra.
final class PracticeViewState {
  const PracticeViewState({
    required this.progress,
    required this.promptKind,
    required this.prompt,
    required this.phase,
    this.timeLimited = false,
    this.timeRemaining = 1,
    this.sentence = '',
    this.highlightStart = 0,
    this.highlightEnd = 0,
    this.target = '',
    this.reading = '',
    this.hintsOpened = 0,
    this.hints,
    this.lastCard = false,
    this.fault,
    this.notHeard = false,
    this.noVoice = false,
    this.voiceHelp = false,
    this.turn = 0,
    this.needSentence = false,
    this.readingChoices = const [],
    this.readingChosen,
  }) : sessionDone = false;

  /// Hết phiên (SessionDone, R-PHIEN-2): header với tiến độ đầy + lời kết, nút về Trang chủ.
  const PracticeViewState.sessionDone()
    : progress = 1,
      promptKind = PromptKind.meaning,
      prompt = '',
      phase = PracticePhase.waiting,
      timeLimited = false,
      timeRemaining = 1,
      sentence = '',
      highlightStart = 0,
      highlightEnd = 0,
      target = '',
      reading = '',
      hintsOpened = 0,
      hints = null,
      lastCard = false,
      fault = null,
      notHeard = false,
      noVoice = false,
      voiceHelp = false,
      turn = 0,
      needSentence = false,
      readingChoices = const [],
      readingChosen = null,
      sessionDone = true;

  /// Tiến độ phiên, 0–1.
  final double progress;

  /// Lượt thẻ thứ mấy trong phiên (thẻ chèn lại là lượt mới) — đổi thì màn chạy chuyển động chuyển thẻ.
  final int turn;
  final PromptKind promptKind;

  /// Nghĩa hoặc tình huống tiếng Việt.
  final String prompt;
  final PracticePhase phase;

  /// Tầng 2–3 có giới hạn thời gian (R-CHAM-5) → vẽ vòng thời gian.
  final bool timeLimited;

  /// Phần thời gian còn lại, 0–1.
  final double timeRemaining;

  /// Câu đã nói (khi [phase] = passed) và vị trí từ đích trong câu.
  final String sentence;
  final int highlightStart;
  final int highlightEnd;

  /// Từ đích và cách đọc (khi trượt: thẻ kết quả trượt).
  final String target;
  final String reading;

  /// Số mức gợi ý đã mở, 0–3 (R-CHAM-6).
  final int hintsOpened;

  /// Nội dung 3 mức gợi ý của thẻ hiện tại; null khi chưa mở mức nào.
  final HintContent? hints;

  /// Kết quả đang hiện là của thẻ cuối phiên (SessionLastCard): mic tắt, không Gợi ý, tự chuyển sang hết phiên.
  final bool lastCard;

  /// Khay lỗi cố định đang mở (MicDenied / MicBlocked / SttMissing, R-CHAM-11, 13): đồng hồ tầng 2–3 tạm dừng.
  /// Đóng bằng `PracticeSpeechFaults.dismissSpeechFault`.
  final SpeechFault? fault;
  bool get speechFaultOpen => fault != null;

  /// Báo nhẹ "Chưa nghe rõ" thay dòng trên mic (PracticeNotHeard / TimedNotHeard, 3 giây).
  final bool notHeard;

  /// Máy không có giọng đọc tiếng Nhật: nút loa tắt, không phát mẫu (FailNoVoice, R-CHAM-12).
  final bool noVoice;

  /// Hiện hàng "Máy chưa có giọng đọc tiếng Nhật. Cách thêm" (lần trượt đầu trong phiên, R-CHAM-12).
  final bool voiceHelp;

  /// Báo nhẹ "Nói thành câu, thêm vài từ nữa" thay dòng trên mic (TimedNoSituationShort, R-CHAM-14, 3 giây).
  final bool needSentence;

  /// Thẻ kết quả đạt hỏi cách đọc (PracticeReading*, R-VAO-7): các cách đọc để chọn; rỗng = không hỏi.
  final List<String> readingChoices;

  /// Cách vừa chọn (PracticeReadingChosen); null = chưa chọn → không tự chuyển thẻ, mic tắt.
  final String? readingChosen;

  /// Đang chờ người học chọn cách đọc.
  bool get awaitingReading =>
      readingChoices.isNotEmpty && readingChosen == null;

  /// Hết phiên (SessionDone).
  final bool sessionDone;
}
