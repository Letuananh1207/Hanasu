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
