import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/db/app_database.dart';
import '../features/anki/data/android_anki_source.dart';
import '../features/anki/data/anki_config_repository.dart';
import '../features/anki/data/anki_source.dart';
import '../features/anki/logic/anki_sync.dart';
import '../features/cards/data/card_repository.dart';
import '../features/cards/data/drift_card_repository.dart';

/// Container của app chạy trên máy: ghi đè provider bằng bản thật. Provider mặc định là bản trong bộ nhớ / không có
/// Anki để test không đụng đĩa hay kênh nền tảng.
ProviderContainer createAppContainer() {
  final db = AppDatabase.onDevice();
  return ProviderContainer(
    overrides: [
      cardRepositoryProvider.overrideWithValue(DriftCardRepository(db)),
      ankiConfigRepositoryProvider.overrideWithValue(DriftAnkiConfigRepository(db)),
      if (Platform.isAndroid)
        ankiSourceProvider.overrideWithValue(const AndroidAnkiSource()),
    ],
  );
}

/// Đồng bộ Anki ngầm khi mở app (R-VAO-3): không chờ, không báo gì lên giao diện.
void syncAnkiInBackground(ProviderContainer container) {
  unawaited(
    container.read(ankiSyncProvider).run().then<void>(
          (_) {},
          onError: (Object e, StackTrace s) =>
              debugPrint('Anki sync failed: $e\n$s'),
        ),
  );
}

/// Ghi công dữ liệu đóng gói trong app (CC BY-SA 4.0 yêu cầu ghi nguồn) vào trang giấy phép của Flutter.
void registerDataLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['KANJIDIC2 (EDRDG)'],
      await rootBundle.loadString('assets/data/KANJIDIC2_LICENSE.txt'),
    );
  });
}
