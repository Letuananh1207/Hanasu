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
}
