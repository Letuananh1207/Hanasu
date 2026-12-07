import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/theme/app_theme.dart';
import 'package:hanasu/l10n/gen/app_localizations.dart';

/// Dựng một widget trong MaterialApp có theme + l10n tiếng Việt + ProviderScope.
/// Ghi đè provider bằng [overrides] (bản giả repository, đồng hồ…).
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget child, {
    List<Override> overrides = const [],
  }) async {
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
