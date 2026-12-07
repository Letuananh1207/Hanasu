import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/theme/app_theme.dart';
import 'package:hanasu/l10n/gen/app_localizations.dart';

extension PumpApp on WidgetTester {
  /// Đặt màn hình test bằng khung thiết kế 390 × 844 (@3x), tự trả lại sau test.
  void usePhoneSize() {
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
  }

  /// Dựng một widget trong MaterialApp có theme + l10n tiếng Việt + ProviderScope, khung 390 × 844.
  /// Ghi đè provider bằng [overrides] (bản giả repository, trạng thái màn…).
  Future<void> pumpApp(
    Widget child, {
    List<Override> overrides = const [],
  }) async {
    usePhoneSize();
    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: buildAppTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: child,
        ),
      ),
    );
    await pump();
  }
}
