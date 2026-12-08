import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('vi')];

  /// Tên app, hiện trong trình chuyển app và ở đầu Trang chủ (design/l10n/vi.arb).
  ///
  /// In vi, this message translates to:
  /// **'Hanasu'**
  String get appTitle;

  /// Dưới số từ ở Trang chủ (Main).
  ///
  /// In vi, this message translates to:
  /// **'từ để nói hôm nay'**
  String get homeCountLabel;

  /// Nhãn dưới nút mic ở Trang chủ (Main).
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get homeStart;

  /// Nhãn trợ năng nút ba chấm (Main).
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get a11ySettings;

  /// Nhãn trợ năng nút X ở màn Luyện.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get a11yClose;

  /// Nhãn trên nghĩa tiếng Việt, tầng 1–2 (Practice).
  ///
  /// In vi, this message translates to:
  /// **'Nói bằng tiếng Nhật'**
  String get practicePromptMeaning;

  /// Nhãn trên tình huống, tầng 3 (Timed, Sentence).
  ///
  /// In vi, this message translates to:
  /// **'Nói một câu'**
  String get practicePromptSituation;

  /// Dòng trên nút mic và nhãn trợ năng nút mic (Practice).
  ///
  /// In vi, this message translates to:
  /// **'Giữ để nói'**
  String get practiceHoldToSpeak;

  /// Dòng trên nút mic khi đang thu (Timed).
  ///
  /// In vi, this message translates to:
  /// **'Đang nghe…'**
  String get practiceListening;

  /// Nút gợi ý (Practice, Timed, Sentence).
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý'**
  String get practiceHint;

  /// Dấu kết quả đạt (Sentence).
  ///
  /// In vi, this message translates to:
  /// **'Đạt'**
  String get practicePassed;

  /// Dòng trên nút mic sau khi đạt (Sentence).
  ///
  /// In vi, this message translates to:
  /// **'Đang chuyển sang từ tiếp theo…'**
  String get practiceNextCard;

  /// Nhãn trợ năng vùng thẻ kết quả (Sentence).
  ///
  /// In vi, this message translates to:
  /// **'Kết quả'**
  String get a11yResult;

  /// Nhãn trợ năng vòng thời gian (Timed).
  ///
  /// In vi, this message translates to:
  /// **'Thời gian còn lại'**
  String get a11yTimeLeft;

  /// Dấu kết quả trượt trong thẻ kết quả (Fail*).
  ///
  /// In vi, this message translates to:
  /// **'Chưa đạt'**
  String get practiceFailed;

  /// Dòng trên mic khi trượt vì hết giờ (FailTimeout).
  ///
  /// In vi, this message translates to:
  /// **'Hết giờ'**
  String get practiceTimeUp;

  /// Dòng trên mic khi trượt vì đã mở hết 3 gợi ý (FailHints).
  ///
  /// In vi, this message translates to:
  /// **'Đã mở hết gợi ý'**
  String get practiceHintsUsedUp;

  /// Dòng trên mic khi app đang phát âm mẫu từ đích (FailModel).
  ///
  /// In vi, this message translates to:
  /// **'Đang phát âm mẫu…'**
  String get practicePlayingModel;

  /// Dòng trên mic khi chờ người học nhắc lại sau âm mẫu (FailRepeat).
  ///
  /// In vi, this message translates to:
  /// **'Giữ để nhắc lại'**
  String get practiceHoldToRepeat;

  /// Dòng trong thẻ kết quả trượt khi đã nhắc lại xong (FailDone).
  ///
  /// In vi, this message translates to:
  /// **'Từ này sẽ gặp lại trong phiên này'**
  String get practiceCardReturns;

  /// Nhãn trợ năng nút loa phát lại âm mẫu trong thẻ kết quả trượt (Fail*).
  ///
  /// In vi, this message translates to:
  /// **'Nghe lại'**
  String get a11yReplayModel;

  /// Nút chữ nhỏ trong thẻ kết quả trượt, chỉ trên màn trượt (R-CHAM-9).
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã nói đúng'**
  String get practiceClaimCorrect;

  /// Dấu trong thẻ kết quả sau khi bấm "Tôi đã nói đúng" (FailClaimed).
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận'**
  String get practiceClaimed;

  /// Dòng trong thẻ kết quả khi thẻ rời phiên: trượt lần 3 (FailDoneLast) hoặc đã bấm "Tôi đã nói đúng" (FailClaimed).
  ///
  /// In vi, this message translates to:
  /// **'Từ này sẽ gặp lại vào ngày mai'**
  String get practiceCardTomorrow;

  /// Dòng trên mic khi câu nhắc lại chưa chứa từ đích lần 1, app phát mẫu lại (FailRepeatMismatch).
  ///
  /// In vi, this message translates to:
  /// **'Chưa khớp, nghe lại rồi nhắc lại'**
  String get practiceRepeatMismatch;

  /// Tiêu đề khay Cài đặt (Settings).
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// Dòng trong khay Cài đặt và tiêu đề khay Kết nối Anki (Settings, Anki*).
  ///
  /// In vi, this message translates to:
  /// **'Kết nối Anki'**
  String get ankiTitle;

  /// Trạng thái dưới "Kết nối Anki" trong khay Cài đặt (Settings).
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối'**
  String get ankiStatusNotConnected;

  /// Trạng thái dưới "Kết nối Anki" trong khay Cài đặt khi đã lưu cấu hình.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết nối'**
  String get ankiStatusConnected;

  /// Dòng phụ dưới tiêu đề khay ở bước chọn deck (AnkiLoading, AnkiDecks*).
  ///
  /// In vi, this message translates to:
  /// **'Bước 1/2 · Chọn deck'**
  String get ankiStepDecks;

  /// Dòng phụ dưới tiêu đề khay ở bước ghép trường (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'Bước 2/2 · Ghép trường'**
  String get ankiStepFields;

  /// Tiêu đề khi máy Android chưa cài AnkiDroid (AnkiNotInstalled).
  ///
  /// In vi, this message translates to:
  /// **'Cần cài AnkiDroid'**
  String get ankiNotInstalledTitle;

  /// Mô tả (AnkiNotInstalled).
  ///
  /// In vi, this message translates to:
  /// **'Hanasu lấy từ bạn đã thuộc trong AnkiDroid. Cài AnkiDroid và đồng bộ bộ thẻ của bạn vào máy này, rồi quay lại đây.'**
  String get ankiNotInstalledBody;

  /// Nút chính mở trang AnkiDroid trên Google Play (AnkiNotInstalled).
  ///
  /// In vi, this message translates to:
  /// **'Mở Google Play'**
  String get ankiOpenPlayStore;

  /// Nút chữ kiểm tra lại AnkiDroid (AnkiNotInstalled).
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã cài, kiểm tra lại'**
  String get ankiCheckAgain;

  /// Tiêu đề trên iOS (AnkiIos).
  ///
  /// In vi, this message translates to:
  /// **'Chưa hỗ trợ iPhone'**
  String get ankiIosTitle;

  /// Mô tả (AnkiIos).
  ///
  /// In vi, this message translates to:
  /// **'Hiện Hanasu chỉ đọc được thẻ từ AnkiDroid trên Android. Bản cho iPhone sẽ có sau.'**
  String get ankiIosBody;

  /// Nút đóng khay trên iOS (AnkiIos).
  ///
  /// In vi, this message translates to:
  /// **'Đã hiểu'**
  String get ankiGotIt;

  /// Tiêu đề khi chưa cấp quyền (AnkiPermission).
  ///
  /// In vi, this message translates to:
  /// **'Cho phép đọc thẻ AnkiDroid'**
  String get ankiPermissionTitle;

  /// Mô tả (AnkiPermission).
  ///
  /// In vi, this message translates to:
  /// **'Hanasu chỉ đọc deck và thẻ để biết từ nào bạn đã thuộc. Không sửa gì trong Anki.'**
  String get ankiPermissionBody;

  /// Nút chính mở hộp thoại quyền hệ thống (AnkiPermission).
  ///
  /// In vi, this message translates to:
  /// **'Cho phép'**
  String get ankiAllow;

  /// Tiêu đề khi đã từ chối quyền (AnkiPermissionDenied).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có quyền đọc AnkiDroid'**
  String get ankiDeniedTitle;

  /// Mô tả (AnkiPermissionDenied).
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã từ chối quyền này. Mở cài đặt ứng dụng Hanasu, vào Quyền, rồi bật quyền truy cập AnkiDroid.'**
  String get ankiDeniedBody;

  /// Nút chính mở cài đặt ứng dụng của hệ thống (AnkiPermissionDenied).
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt ứng dụng'**
  String get ankiOpenAppSettings;

  /// Nút thử lại (AnkiPermissionDenied: nút chữ; AnkiError: nút chính).
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get ankiRetry;

  /// Dòng dưới vòng xoay khi đang tải deck / note type (AnkiLoading).
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc deck từ AnkiDroid…'**
  String get ankiLoading;

  /// Tiêu đề khi đọc AnkiDroid lỗi (AnkiError).
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được AnkiDroid'**
  String get ankiErrorTitle;

  /// Mô tả (AnkiError).
  ///
  /// In vi, this message translates to:
  /// **'Mở AnkiDroid một lần để nó sẵn sàng, rồi thử lại. Nếu vẫn lỗi, hãy cập nhật AnkiDroid.'**
  String get ankiErrorBody;

  /// Hướng dẫn đầu bước chọn deck (AnkiDecks*).
  ///
  /// In vi, this message translates to:
  /// **'Chọn deck có từ bạn muốn luyện nói. Chọn deck cha là gồm cả deck con.'**
  String get ankiDecksIntro;

  /// Nút chính sang bước ghép trường; tắt khi chưa chọn deck (AnkiDecks*).
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get ankiContinue;

  /// Dòng đầu bước ghép trường (AnkiMapping, AnkiMappingMulti).
  ///
  /// In vi, this message translates to:
  /// **'Hanasu đã đoán sẵn theo tên trường. Sửa nếu chưa đúng.'**
  String get ankiGuessed;

  /// Nhãn ô chọn trường từ đích, bắt buộc (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'Từ đích'**
  String get ankiFieldTarget;

  /// Nhãn ô chọn trường nghĩa, bắt buộc (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'Nghĩa tiếng Việt'**
  String get ankiFieldMeaning;

  /// Nhãn ô chọn trường cách đọc (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'Cách đọc'**
  String get ankiFieldReading;

  /// Nhãn ô chọn trường tình huống, chọn nhiều (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'Tình huống'**
  String get ankiFieldSituations;

  /// Thêm sau nhãn ô không bắt buộc (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'(không bắt buộc)'**
  String get ankiOptional;

  /// Chữ trong ô chọn trường khi chưa chọn (AnkiMappingMissing).
  ///
  /// In vi, this message translates to:
  /// **'Chọn trường'**
  String get ankiChooseField;

  /// Dòng lỗi dưới ô bắt buộc còn trống (AnkiMappingMissing).
  ///
  /// In vi, this message translates to:
  /// **'Cần chọn trường cho mục này'**
  String get ankiFieldRequired;

  /// Ghi chú dưới ô Tình huống; cụm "lên tầng 3" in đậm (R-TANG-8, R-VAO-6) (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'Mỗi dòng trong trường là một tình huống. Thiếu tình huống thẻ vẫn lên tầng 3: ít hơn 3 thì dùng xoay vòng, không có thì app hỏi bằng nghĩa và bạn nói một câu. Thêm trong Anki, lần mở app sau tự cập nhật.'**
  String get ankiSituationsNote;

  /// Nhãn thẻ mẫu (AnkiMapping, AnkiMappingMulti).
  ///
  /// In vi, this message translates to:
  /// **'Thẻ mẫu theo cách ghép này'**
  String get ankiPreviewLabel;

  /// Nút chính lưu cách ghép (AnkiMapping*).
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get ankiSave;

  /// Sau tên note type chưa ghép đủ, trong tab và trong AnkiConnected.
  ///
  /// In vi, this message translates to:
  /// **'chưa ghép'**
  String get ankiNoteTypeUnmapped;

  /// Khối cảnh báo (AnkiMappingMissing).
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghép đủ. Thẻ thuộc note type này sẽ không vào Hanasu cho tới khi chọn đủ Từ đích và Nghĩa tiếng Việt.'**
  String get ankiUnmappedWarning;

  /// Hướng dẫn khay chọn trường cho Tình huống (AnkiFieldPicker).
  ///
  /// In vi, this message translates to:
  /// **'Chọn một hoặc nhiều trường. Mỗi dòng trong một trường là một tình huống.'**
  String get ankiPickerSituationsHint;

  /// Nút chính đóng khay chọn trường (AnkiFieldPicker).
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get ankiDone;

  /// Giá trị mẫu khi trường của thẻ mẫu trống (AnkiFieldPicker).
  ///
  /// In vi, this message translates to:
  /// **'(trống)'**
  String get ankiFieldEmptySample;

  /// Dấu đầu khay khi đã kết nối (AnkiConnected).
  ///
  /// In vi, this message translates to:
  /// **'Đã kết nối AnkiDroid'**
  String get ankiConnected;

  /// Tiêu đề khối deck (AnkiConnected); nhãn trợ năng danh sách deck.
  ///
  /// In vi, this message translates to:
  /// **'Deck'**
  String get ankiDecksHeading;

  /// Tiêu đề khối cách ghép (AnkiConnected).
  ///
  /// In vi, this message translates to:
  /// **'Cách ghép'**
  String get ankiMappingHeading;

  /// Nút chữ về bước chọn deck (AnkiConnected).
  ///
  /// In vi, this message translates to:
  /// **'Đổi deck'**
  String get ankiChangeDecks;

  /// Nút chữ về bước ghép trường (AnkiConnected).
  ///
  /// In vi, this message translates to:
  /// **'Đổi cách ghép'**
  String get ankiChangeMapping;

  /// Sau tên deck cha đã chọn (AnkiConnected).
  ///
  /// In vi, this message translates to:
  /// **'(gồm deck con)'**
  String get ankiIncludesChildren;

  /// Dòng thông tin (AnkiConnected), R-VAO-3.
  ///
  /// In vi, this message translates to:
  /// **'Hanasu tự đồng bộ với Anki mỗi lần mở app.'**
  String get ankiAutoSync;

  /// Dòng thông tin (AnkiConnected), R-VAO-1.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ những thẻ bạn đã nhớ chắc trong Anki (khoảng cách ôn từ 21 ngày) mới vào Hanasu.'**
  String get ankiMatureOnly;

  /// Dòng phụ dưới deck cha đã chọn — đếm deck con, không phải số thẻ (AnkiDecks).
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{Gồm {count} deck con}}'**
  String ankiDeckChildren(int count);

  /// Dòng chỉ note type đang ghép; tên in đậm (AnkiMapping, AnkiFieldPicker).
  ///
  /// In vi, this message translates to:
  /// **'Note type {name}'**
  String ankiNoteType(String name);

  /// Tiêu đề khay chọn trường; field = nhãn ô, vd. Tình huống (AnkiFieldPicker).
  ///
  /// In vi, this message translates to:
  /// **'Trường cho {field}'**
  String ankiPickerTitle(String field);

  /// Cụm in đậm trong ankiSituationsNote — phải trùng nguyên văn một đoạn của ankiSituationsNote (thiết kế không có khoá riêng).
  ///
  /// In vi, this message translates to:
  /// **'lên tầng 3'**
  String get devAnkiSituationsBold;

  /// Câu dưới số 0 ở Trang chủ (HomeEmpty), R-VAO-1.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay không còn từ nào để nói. Từ bạn đã nhớ chắc trong Anki (ôn cách nhau từ 21 ngày) sẽ tự vào đây.'**
  String get homeEmptyNote;

  /// Thay số từ khi đồng bộ Anki lần đầu (HomeSyncing).
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy từ của bạn từ Anki…'**
  String get homeSyncing;

  /// Tiêu đề Trang chủ khi chưa kết nối Anki (HomeNotConnected).
  ///
  /// In vi, this message translates to:
  /// **'Kết nối Anki để bắt đầu'**
  String get homeConnectTitle;

  /// Mô tả (HomeNotConnected).
  ///
  /// In vi, this message translates to:
  /// **'Hanasu lấy những từ bạn đã thuộc trong AnkiDroid và giúp bạn nói được chúng.'**
  String get homeConnectBody;

  /// Dải dưới đáy Trang chủ khi lần đồng bộ gần nhất lỗi (HomeSyncFailed).
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được Anki lần này. Đang dùng từ đã có.'**
  String get homeSyncFailed;

  /// Mô tả khi không đọc được Anki và chưa có từ nào (HomeReadError).
  ///
  /// In vi, this message translates to:
  /// **'Mở AnkiDroid một lần để nó sẵn sàng, rồi thử lại.'**
  String get homeReadErrorBody;

  /// Dòng trên mic sau khi thả, chờ kết quả nhận dạng (PracticeRecognizing).
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận dạng…'**
  String get practiceRecognizing;

  /// Nút gợi ý khi đã mở 1–2 mức (HintOne, HintTwo, HintTimed).
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý tiếp'**
  String get practiceHintNext;

  /// Nút gợi ý (tắt) khi đã mở đủ 3 mức (HintAll).
  ///
  /// In vi, this message translates to:
  /// **'Hết gợi ý'**
  String get practiceHintNone;

  /// Dòng trên mic khi đã mở hết 3 gợi ý, tầng 1 (HintAll), R-CHAM-7.
  ///
  /// In vi, this message translates to:
  /// **'Lần nói này là lần cuối'**
  String get practiceLastTry;

  /// Nhãn gợi ý mức 1 (Hint*).
  ///
  /// In vi, this message translates to:
  /// **'Âm đầu'**
  String get hintFirstSound;

  /// Nhãn gợi ý mức 2 (Hint*).
  ///
  /// In vi, this message translates to:
  /// **'Bộ kanji'**
  String get hintRadical;

  /// Nhãn gợi ý mức 3 (Hint*).
  ///
  /// In vi, this message translates to:
  /// **'Số mora'**
  String get hintMora;

  /// Giá trị gợi ý mức 3, vd. "5 mora" (Hint*).
  ///
  /// In vi, this message translates to:
  /// **'{count} mora'**
  String hintMoraCount(int count);

  /// Nhãn trợ năng vạch thay giá trị gợi ý chưa mở (Hint*).
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở'**
  String get hintLocked;

  /// Dòng trên mic sau kết quả của thẻ cuối phiên (SessionLastCard).
  ///
  /// In vi, this message translates to:
  /// **'Xong từ cuối cùng…'**
  String get practiceLastCardDone;

  /// Tiêu đề khi hết phiên (SessionDone).
  ///
  /// In vi, this message translates to:
  /// **'Xong hôm nay'**
  String get sessionDoneTitle;

  /// Dòng dưới tiêu đề hết phiên (SessionDone).
  ///
  /// In vi, this message translates to:
  /// **'Hẹn gặp lại ngày mai.'**
  String get sessionDoneBody;

  /// Nút chính khi hết phiên (SessionDone).
  ///
  /// In vi, this message translates to:
  /// **'Về Trang chủ'**
  String get sessionBackHome;

  /// Tiêu đề khay khi vừa từ chối quyền micro (MicDenied).
  ///
  /// In vi, this message translates to:
  /// **'Hanasu cần micro'**
  String get micDeniedTitle;

  /// Mô tả (MicDenied), R-CHAM-10.
  ///
  /// In vi, this message translates to:
  /// **'Để nghe bạn nói tiếng Nhật. Âm thanh chỉ dùng để nhận dạng trên máy, không lưu lại.'**
  String get micDeniedBody;

  /// Nút chính gọi lại hộp thoại quyền micro (MicDenied).
  ///
  /// In vi, this message translates to:
  /// **'Cho phép micro'**
  String get micAllow;

  /// Nút chữ đóng khay lỗi, quay lại chờ nói (MicDenied, MicBlocked, VoiceMissing).
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get micLater;

  /// Tiêu đề khay khi quyền micro bị từ chối hẳn (MicBlocked).
  ///
  /// In vi, this message translates to:
  /// **'Micro đang bị tắt cho Hanasu'**
  String get micBlockedTitle;

  /// Mô tả (MicBlocked).
  ///
  /// In vi, this message translates to:
  /// **'Máy không hỏi lại nữa. Bật lại trong cài đặt:'**
  String get micBlockedBody;

  /// Bước 1 (MicBlocked).
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt ứng dụng Hanasu'**
  String get micBlockedStep1;

  /// Bước 2 (MicBlocked); "Quyền", "Micro" in đậm.
  ///
  /// In vi, this message translates to:
  /// **'Vào Quyền → Micro'**
  String get micBlockedStep2;

  /// Bước 3 (MicBlocked); tên lựa chọn in đậm.
  ///
  /// In vi, this message translates to:
  /// **'Chọn Cho phép khi dùng ứng dụng'**
  String get micBlockedStep3;

  /// Tiêu đề khay khi thiếu dịch vụ / gói nhận giọng tiếng Nhật (SttMissing).
  ///
  /// In vi, this message translates to:
  /// **'Máy chưa nhận được tiếng Nhật'**
  String get sttMissingTitle;

  /// Mô tả (SttMissing).
  ///
  /// In vi, this message translates to:
  /// **'Hanasu dùng dịch vụ nhận giọng nói của máy. Hãy thêm tiếng Nhật:'**
  String get sttMissingBody;

  /// Bước 1 (SttMissing).
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt giọng nói (Google)'**
  String get sttMissingStep1;

  /// Bước 2 (SttMissing); tên mục in đậm.
  ///
  /// In vi, this message translates to:
  /// **'Vào Nhận dạng giọng nói ngoại tuyến'**
  String get sttMissingStep2;

  /// Bước 3 (SttMissing); tên ngôn ngữ in đậm.
  ///
  /// In vi, this message translates to:
  /// **'Tải Tiếng Nhật (日本語), rồi quay lại'**
  String get sttMissingStep3;

  /// Nút chính mở cài đặt nhận giọng nói của máy (SttMissing).
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt giọng nói'**
  String get sttOpenSettings;

  /// Báo nhẹ trên mic khi không nghe được gì, tầng 1 và bước nhắc lại (PracticeNotHeard), R-CHAM-11.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nghe rõ, giữ mic và nói lại'**
  String get practiceNotHeard;

  /// Báo nhẹ trên mic khi không nghe được gì, tầng 2–3 (TimedNotHeard), R-CHAM-11.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nghe rõ, nói lại'**
  String get practiceNotHeardShort;

  /// Nhãn trợ năng nút loa tắt (FailNoVoice).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giọng đọc tiếng Nhật'**
  String get a11yNoVoice;

  /// Hàng cuối thẻ trượt, lần trượt đầu trong phiên (FailNoVoice).
  ///
  /// In vi, this message translates to:
  /// **'Máy chưa có giọng đọc tiếng Nhật.'**
  String get noVoiceNote;

  /// Liên kết mở khay VoiceMissing (FailNoVoice).
  ///
  /// In vi, this message translates to:
  /// **'Cách thêm'**
  String get noVoiceHowTo;

  /// Dòng trên mic khi không có âm mẫu (FailNoVoice).
  ///
  /// In vi, this message translates to:
  /// **'Đọc theo cách đọc rồi giữ để nhắc lại'**
  String get practiceReadThenRepeat;

  /// Tiêu đề khay cách thêm giọng đọc (VoiceMissing).
  ///
  /// In vi, this message translates to:
  /// **'Thêm giọng đọc tiếng Nhật'**
  String get voiceMissingTitle;

  /// Mô tả (VoiceMissing).
  ///
  /// In vi, this message translates to:
  /// **'Âm mẫu dùng giọng đọc của máy. Không có cũng vẫn luyện được — chỉ thiếu âm mẫu khi trượt.'**
  String get voiceMissingBody;

  /// Bước 1 (VoiceMissing); tên mục in đậm.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt Chuyển văn bản thành giọng nói'**
  String get voiceMissingStep1;

  /// Bước 2 (VoiceMissing); tên mục in đậm.
  ///
  /// In vi, this message translates to:
  /// **'Chọn công cụ của Google → Cài đặt dữ liệu giọng nói'**
  String get voiceMissingStep2;

  /// Bước 3 (VoiceMissing); tên ngôn ngữ in đậm.
  ///
  /// In vi, this message translates to:
  /// **'Tải Tiếng Nhật (日本語)'**
  String get voiceMissingStep3;

  /// Nút chính mở cài đặt chuyển văn bản thành giọng nói (VoiceMissing).
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt giọng đọc'**
  String get voiceOpenSettings;

  /// Câu hỏi phần phút luyện mỗi ngày trong khay Cài đặt (SettingsMinutes*).
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày bạn luyện được bao lâu?'**
  String get dailyMinutesQuestion;

  /// Nút chọn phút (10/15/20/30/45/60) trong khay Cài đặt.
  ///
  /// In vi, this message translates to:
  /// **'{n} phút'**
  String dailyMinutesOption(int n);

  /// Dòng ước lượng dưới nút chọn phút khi N ≥ 1 (R-NGAN-2).
  ///
  /// In vi, this message translates to:
  /// **'≈ {n} từ mới mỗi ngày'**
  String dailyMinutesEstimate(int n);

  /// Dòng ước lượng khi N = 0 (SettingsMinutesNoNew).
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đủ thời gian ôn từ đến hạn'**
  String get dailyMinutesNoNew;

  /// Thêm sau dòng ước lượng khi vừa đổi số phút (R-NGAN-1, SettingsMinutesChanged).
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng từ ngày mai'**
  String get dailyMinutesNextDay;

  /// Tiêu đề khay danh sách từ; nhãn dòng trong khay Cài đặt (SettingsWords, Words*).
  ///
  /// In vi, this message translates to:
  /// **'Từ chờ vào app'**
  String get wordsTitle;

  /// Tab từ chờ vào app (Words*).
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get wordsTabQueue;

  /// Tab từ đã vào app (WordsInApp).
  ///
  /// In vi, this message translates to:
  /// **'Đã vào app'**
  String get wordsTabInApp;

  /// Tab / mục lọc thẻ chưa có tình huống (WordsMissing*, R-VAO-9).
  ///
  /// In vi, this message translates to:
  /// **'Thiếu tình huống'**
  String get wordsTabMissing;

  /// Dòng hướng dẫn tab Đang chờ.
  ///
  /// In vi, this message translates to:
  /// **'Theo thứ tự sẽ vào app. Bỏ chọn từ bạn không cần luyện nói.'**
  String get wordsQueueIntro;

  /// Dòng hướng dẫn tab Đã vào app (R-VAO-8).
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chọn để thôi luyện từ đó. Tiến độ vẫn giữ, chọn lại là luyện tiếp.'**
  String get wordsInAppIntro;

  /// Dòng hướng dẫn tab Thiếu tình huống (R-VAO-9).
  ///
  /// In vi, this message translates to:
  /// **'Từ chưa có tình huống, từ sắp cần đến ở trên. Thêm trong Anki, lần mở app sau tự cập nhật.'**
  String get wordsMissingIntro;

  /// Tiêu đề trống tab Đang chờ (WordsQueueEmpty).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có từ nào chờ'**
  String get wordsQueueEmptyTitle;

  /// Mô tả trống tab Đang chờ.
  ///
  /// In vi, this message translates to:
  /// **'Từ bạn đã nhớ chắc trong Anki (khoảng cách ôn từ 21 ngày) sẽ hiện ở đây.'**
  String get wordsQueueEmptyBody;

  /// Tiêu đề trống tab Đã vào app.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có từ nào vào app'**
  String get wordsInAppEmptyTitle;

  /// Tiêu đề trống tab Thiếu tình huống (WordsMissingEmpty).
  ///
  /// In vi, this message translates to:
  /// **'Từ nào cũng có tình huống'**
  String get wordsMissingEmptyTitle;

  /// Tiêu đề khay Từ chờ vào app khi chưa kết nối (WordsNotConnected).
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối Anki'**
  String get wordsNotConnectedTitle;

  /// Mô tả (WordsNotConnected).
  ///
  /// In vi, this message translates to:
  /// **'Kết nối Anki để thấy những từ sắp vào app.'**
  String get wordsNotConnectedBody;

  /// Nút chữ trên dòng từ có nhiều cách đọc chưa chọn (Words*, R-VAO-7).
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách đọc'**
  String get wordsPickReading;

  /// Tiêu đề khay con chọn cách đọc (WordsReadingPick).
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách đọc'**
  String get readingPickTitle;

  /// Mô tả khay con chọn cách đọc.
  ///
  /// In vi, this message translates to:
  /// **'Từ này có nhiều cách đọc. Chọn cách bạn học trong Anki — chỉ hỏi một lần.'**
  String get readingPickBody;

  /// Nhãn cạnh cách đọc app đang tạm dùng (WordsReadingPick).
  ///
  /// In vi, this message translates to:
  /// **'đang dùng tạm'**
  String get readingPickCurrent;

  /// Nhãn trên nút chọn cách đọc ở thẻ kết quả (PracticeReading*).
  ///
  /// In vi, this message translates to:
  /// **'Từ này đọc là'**
  String get practiceReadingAsk;

  /// Dòng trên mic khi chờ chọn cách đọc (PracticeReadingAsk).
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách đọc để sang từ tiếp theo'**
  String get practiceReadingNeeded;

  /// Dòng dưới nút chọn sau khi chọn (PracticeReadingChosen).
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu, lần sau không hỏi nữa'**
  String get practiceReadingSaved;

  /// Nhãn đề tầng 3 khi thẻ không có tình huống, dưới là nghĩa (TimedNoSituation*, R-CHAM-1).
  ///
  /// In vi, this message translates to:
  /// **'Nói một câu có từ'**
  String get practicePromptNoSituation;

  /// Báo nhẹ trên mic khi mới nói mỗi từ đích, còn giờ (TimedNoSituationShort, R-CHAM-14).
  ///
  /// In vi, this message translates to:
  /// **'Nói thành câu, thêm vài từ nữa'**
  String get practiceNeedSentence;

  /// Dòng trên mic khi trượt và đang chờ chọn cách đọc, trước khi phát âm mẫu (FailReadingAsk*, R-VAO-7).
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách đọc để nghe âm mẫu'**
  String get practiceReadingNeededFail;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
