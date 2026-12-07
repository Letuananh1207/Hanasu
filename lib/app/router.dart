import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/anki/logic/anki_sync.dart';
import '../features/anki/ui/anki_sheet.dart';
import '../features/anki/ui/settings_sheet.dart';
import '../features/home/ui/home_screen.dart';
import '../features/practice/ui/practice_screen.dart';

/// Đường dẫn các màn (design/docs/navigation.json). App chỉ có 2 màn (SPEC §1).
abstract final class AppRoutes {
  static const home = '/';
  static const practice = '/practice';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => HomeScreen(
          onStart: () => context.push(AppRoutes.practice),
          // Cài đặt là khay trên Trang chủ, không phải route (navigation.json: route null, SPEC §1).
          onSettings: showSettingsSheet,
          onConnect: showAnkiSheet,
          onRetrySync: () => ref.read(ankiSyncProvider).run().ignore(),
        ),
      ),
      GoRoute(
        path: AppRoutes.practice,
        builder: (context, state) => PracticeScreen(
          onClose: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.home),
        ),
      ),
    ],
  );
});
