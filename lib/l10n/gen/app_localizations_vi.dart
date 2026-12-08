// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Hanasu';

  @override
  String get homeCountLabel => 'từ để nói hôm nay';

  @override
  String get homeStart => 'Bắt đầu';

  @override
  String get a11ySettings => 'Cài đặt';

  @override
  String get a11yClose => 'Đóng';

  @override
  String get practicePromptMeaning => 'Nói bằng tiếng Nhật';

  @override
  String get practicePromptSituation => 'Nói một câu';

  @override
  String get practiceHoldToSpeak => 'Giữ để nói';

  @override
  String get practiceListening => 'Đang nghe…';

  @override
  String get practiceHint => 'Gợi ý';

  @override
  String get practicePassed => 'Đạt';

  @override
  String get practiceNextCard => 'Đang chuyển sang từ tiếp theo…';

  @override
  String get a11yResult => 'Kết quả';

  @override
  String get a11yTimeLeft => 'Thời gian còn lại';

  @override
  String get practiceFailed => 'Chưa đạt';

  @override
  String get practiceTimeUp => 'Hết giờ';

  @override
  String get practiceHintsUsedUp => 'Đã mở hết gợi ý';

  @override
  String get practicePlayingModel => 'Đang phát âm mẫu…';

  @override
  String get practiceHoldToRepeat => 'Giữ để nhắc lại';

  @override
  String get practiceCardReturns => 'Từ này sẽ gặp lại trong phiên này';

  @override
  String get a11yReplayModel => 'Nghe lại';

  @override
  String get practiceClaimCorrect => 'Tôi đã nói đúng';

  @override
  String get practiceClaimed => 'Đã ghi nhận';

  @override
  String get practiceCardTomorrow => 'Từ này sẽ gặp lại vào ngày mai';

  @override
  String get practiceRepeatMismatch => 'Chưa khớp, nghe lại rồi nhắc lại';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get ankiTitle => 'Kết nối Anki';

  @override
  String get ankiStatusNotConnected => 'Chưa kết nối';

  @override
  String get ankiStatusConnected => 'Đã kết nối';

  @override
  String get ankiStepDecks => 'Bước 1/2 · Chọn deck';

  @override
  String get ankiStepFields => 'Bước 2/2 · Ghép trường';

  @override
  String get ankiNotInstalledTitle => 'Cần cài AnkiDroid';

  @override
  String get ankiNotInstalledBody =>
      'Hanasu lấy từ bạn đã thuộc trong AnkiDroid. Cài AnkiDroid và đồng bộ bộ thẻ của bạn vào máy này, rồi quay lại đây.';

  @override
  String get ankiOpenPlayStore => 'Mở Google Play';

  @override
  String get ankiCheckAgain => 'Tôi đã cài, kiểm tra lại';

  @override
  String get ankiIosTitle => 'Chưa hỗ trợ iPhone';

  @override
  String get ankiIosBody =>
      'Hiện Hanasu chỉ đọc được thẻ từ AnkiDroid trên Android. Bản cho iPhone sẽ có sau.';

  @override
  String get ankiGotIt => 'Đã hiểu';

  @override
  String get ankiPermissionTitle => 'Cho phép đọc thẻ AnkiDroid';

  @override
  String get ankiPermissionBody =>
      'Hanasu chỉ đọc deck và thẻ để biết từ nào bạn đã thuộc. Không sửa gì trong Anki.';

  @override
  String get ankiAllow => 'Cho phép';

  @override
  String get ankiDeniedTitle => 'Chưa có quyền đọc AnkiDroid';

  @override
  String get ankiDeniedBody =>
      'Bạn đã từ chối quyền này. Mở cài đặt ứng dụng Hanasu, vào Quyền, rồi bật quyền truy cập AnkiDroid.';

  @override
  String get ankiOpenAppSettings => 'Mở cài đặt ứng dụng';

  @override
  String get ankiRetry => 'Thử lại';

  @override
  String get ankiLoading => 'Đang đọc deck từ AnkiDroid…';

  @override
  String get ankiErrorTitle => 'Không đọc được AnkiDroid';

  @override
  String get ankiErrorBody =>
      'Mở AnkiDroid một lần để nó sẵn sàng, rồi thử lại. Nếu vẫn lỗi, hãy cập nhật AnkiDroid.';

  @override
  String get ankiDecksIntro =>
      'Chọn deck có từ bạn muốn luyện nói. Chọn deck cha là gồm cả deck con.';

  @override
  String get ankiContinue => 'Tiếp tục';

  @override
  String get ankiGuessed =>
      'Hanasu đã đoán sẵn theo tên trường. Sửa nếu chưa đúng.';

  @override
  String get ankiFieldTarget => 'Từ đích';

  @override
  String get ankiFieldMeaning => 'Nghĩa tiếng Việt';

  @override
  String get ankiFieldReading => 'Cách đọc';

  @override
  String get ankiFieldSituations => 'Tình huống';

  @override
  String get ankiOptional => '(không bắt buộc)';

  @override
  String get ankiChooseField => 'Chọn trường';

  @override
  String get ankiFieldRequired => 'Cần chọn trường cho mục này';

  @override
  String get ankiSituationsNote =>
      'Mỗi dòng trong trường là một tình huống. Thiếu tình huống thẻ vẫn lên tầng 3: ít hơn 3 thì dùng xoay vòng, không có thì app hỏi bằng nghĩa và bạn nói một câu. Thêm trong Anki, lần mở app sau tự cập nhật.';

  @override
  String get ankiPreviewLabel => 'Thẻ mẫu theo cách ghép này';

  @override
  String get ankiSave => 'Lưu';

  @override
  String get ankiNoteTypeUnmapped => 'chưa ghép';

  @override
  String get ankiUnmappedWarning =>
      'Chưa ghép đủ. Thẻ thuộc note type này sẽ không vào Hanasu cho tới khi chọn đủ Từ đích và Nghĩa tiếng Việt.';

  @override
  String get ankiPickerSituationsHint =>
      'Chọn một hoặc nhiều trường. Mỗi dòng trong một trường là một tình huống.';

  @override
  String get ankiDone => 'Xong';

  @override
  String get ankiFieldEmptySample => '(trống)';

  @override
  String get ankiConnected => 'Đã kết nối AnkiDroid';

  @override
  String get ankiDecksHeading => 'Deck';

  @override
  String get ankiMappingHeading => 'Cách ghép';

  @override
  String get ankiChangeDecks => 'Đổi deck';

  @override
  String get ankiChangeMapping => 'Đổi cách ghép';

  @override
  String get ankiIncludesChildren => '(gồm deck con)';

  @override
  String get ankiAutoSync => 'Hanasu tự đồng bộ với Anki mỗi lần mở app.';

  @override
  String get ankiMatureOnly =>
      'Chỉ những thẻ bạn đã nhớ chắc trong Anki (khoảng cách ôn từ 21 ngày) mới vào Hanasu.';

  @override
  String ankiDeckChildren(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gồm $count deck con',
    );
    return '$_temp0';
  }

  @override
  String ankiNoteType(String name) {
    return 'Note type $name';
  }

  @override
  String ankiPickerTitle(String field) {
    return 'Trường cho $field';
  }

  @override
  String get devAnkiSituationsBold => 'lên tầng 3';

  @override
  String get homeEmptyNote =>
      'Hôm nay không còn từ nào để nói. Từ bạn đã nhớ chắc trong Anki (ôn cách nhau từ 21 ngày) sẽ tự vào đây.';

  @override
  String get homeSyncing => 'Đang lấy từ của bạn từ Anki…';

  @override
  String get homeConnectTitle => 'Kết nối Anki để bắt đầu';

  @override
  String get homeConnectBody =>
      'Hanasu lấy những từ bạn đã thuộc trong AnkiDroid và giúp bạn nói được chúng.';

  @override
  String get homeSyncFailed =>
      'Không đọc được Anki lần này. Đang dùng từ đã có.';

  @override
  String get homeReadErrorBody =>
      'Mở AnkiDroid một lần để nó sẵn sàng, rồi thử lại.';

  @override
  String get practiceRecognizing => 'Đang nhận dạng…';

  @override
  String get practiceHintNext => 'Gợi ý tiếp';

  @override
  String get practiceHintNone => 'Hết gợi ý';

  @override
  String get practiceLastTry => 'Lần nói này là lần cuối';

  @override
  String get hintFirstSound => 'Âm đầu';

  @override
  String get hintRadical => 'Bộ kanji';

  @override
  String get hintMora => 'Số mora';

  @override
  String hintMoraCount(int count) {
    return '$count mora';
  }

  @override
  String get hintLocked => 'Chưa mở';

  @override
  String get practiceLastCardDone => 'Xong từ cuối cùng…';

  @override
  String get sessionDoneTitle => 'Xong hôm nay';

  @override
  String get sessionDoneBody => 'Hẹn gặp lại ngày mai.';

  @override
  String get sessionBackHome => 'Về Trang chủ';

  @override
  String get micDeniedTitle => 'Hanasu cần micro';

  @override
  String get micDeniedBody =>
      'Để nghe bạn nói tiếng Nhật. Âm thanh chỉ dùng để nhận dạng trên máy, không lưu lại.';

  @override
  String get micAllow => 'Cho phép micro';

  @override
  String get micLater => 'Để sau';

  @override
  String get micBlockedTitle => 'Micro đang bị tắt cho Hanasu';

  @override
  String get micBlockedBody => 'Máy không hỏi lại nữa. Bật lại trong cài đặt:';

  @override
  String get micBlockedStep1 => 'Mở cài đặt ứng dụng Hanasu';

  @override
  String get micBlockedStep2 => 'Vào Quyền → Micro';

  @override
  String get micBlockedStep3 => 'Chọn Cho phép khi dùng ứng dụng';

  @override
  String get sttMissingTitle => 'Máy chưa nhận được tiếng Nhật';

  @override
  String get sttMissingBody =>
      'Hanasu dùng dịch vụ nhận giọng nói của máy. Hãy thêm tiếng Nhật:';

  @override
  String get sttMissingStep1 => 'Mở cài đặt giọng nói (Google)';

  @override
  String get sttMissingStep2 => 'Vào Nhận dạng giọng nói ngoại tuyến';

  @override
  String get sttMissingStep3 => 'Tải Tiếng Nhật (日本語), rồi quay lại';

  @override
  String get sttOpenSettings => 'Mở cài đặt giọng nói';

  @override
  String get practiceNotHeard => 'Chưa nghe rõ, giữ mic và nói lại';

  @override
  String get practiceNotHeardShort => 'Chưa nghe rõ, nói lại';

  @override
  String get a11yNoVoice => 'Chưa có giọng đọc tiếng Nhật';

  @override
  String get noVoiceNote => 'Máy chưa có giọng đọc tiếng Nhật.';

  @override
  String get noVoiceHowTo => 'Cách thêm';

  @override
  String get practiceReadThenRepeat => 'Đọc theo cách đọc rồi giữ để nhắc lại';

  @override
  String get voiceMissingTitle => 'Thêm giọng đọc tiếng Nhật';

  @override
  String get voiceMissingBody =>
      'Âm mẫu dùng giọng đọc của máy. Không có cũng vẫn luyện được — chỉ thiếu âm mẫu khi trượt.';

  @override
  String get voiceMissingStep1 => 'Mở cài đặt Chuyển văn bản thành giọng nói';

  @override
  String get voiceMissingStep2 =>
      'Chọn công cụ của Google → Cài đặt dữ liệu giọng nói';

  @override
  String get voiceMissingStep3 => 'Tải Tiếng Nhật (日本語)';

  @override
  String get voiceOpenSettings => 'Mở cài đặt giọng đọc';

  @override
  String get dailyMinutesQuestion => 'Mỗi ngày bạn luyện được bao lâu?';

  @override
  String dailyMinutesOption(int n) {
    return '$n phút';
  }

  @override
  String dailyMinutesEstimate(int n) {
    return '≈ $n từ mới mỗi ngày';
  }

  @override
  String get dailyMinutesNoNew => 'Chỉ đủ thời gian ôn từ đến hạn';

  @override
  String get dailyMinutesNextDay => 'Áp dụng từ ngày mai';

  @override
  String get wordsTitle => 'Từ chờ vào app';

  @override
  String get wordsTabQueue => 'Đang chờ';

  @override
  String get wordsTabInApp => 'Đã vào app';

  @override
  String get wordsTabMissing => 'Thiếu tình huống';

  @override
  String get wordsQueueIntro =>
      'Theo thứ tự sẽ vào app. Bỏ chọn từ bạn không cần luyện nói.';

  @override
  String get wordsInAppIntro =>
      'Bỏ chọn để thôi luyện từ đó. Tiến độ vẫn giữ, chọn lại là luyện tiếp.';

  @override
  String get wordsMissingIntro =>
      'Từ chưa có tình huống, từ sắp cần đến ở trên. Thêm trong Anki, lần mở app sau tự cập nhật.';

  @override
  String get wordsQueueEmptyTitle => 'Chưa có từ nào chờ';

  @override
  String get wordsQueueEmptyBody =>
      'Từ bạn đã nhớ chắc trong Anki (khoảng cách ôn từ 21 ngày) sẽ hiện ở đây.';

  @override
  String get wordsInAppEmptyTitle => 'Chưa có từ nào vào app';

  @override
  String get wordsMissingEmptyTitle => 'Từ nào cũng có tình huống';

  @override
  String get wordsNotConnectedTitle => 'Chưa kết nối Anki';

  @override
  String get wordsNotConnectedBody =>
      'Kết nối Anki để thấy những từ sắp vào app.';

  @override
  String get wordsPickReading => 'Chọn cách đọc';

  @override
  String get readingPickTitle => 'Chọn cách đọc';

  @override
  String get readingPickBody =>
      'Từ này có nhiều cách đọc. Chọn cách bạn học trong Anki — chỉ hỏi một lần.';

  @override
  String get readingPickCurrent => 'đang dùng tạm';

  @override
  String get practiceReadingAsk => 'Từ này đọc là';

  @override
  String get practiceReadingNeeded => 'Chọn cách đọc để sang từ tiếp theo';

  @override
  String get practiceReadingSaved => 'Đã lưu, lần sau không hỏi nữa';

  @override
  String get practicePromptNoSituation => 'Nói một câu có từ';

  @override
  String get practiceNeedSentence => 'Nói thành câu, thêm vài từ nữa';

  @override
  String get practiceReadingNeededFail => 'Chọn cách đọc để nghe âm mẫu';
}
