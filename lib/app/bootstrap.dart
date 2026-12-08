import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/db/app_database.dart';
import '../core/speech/device_speech_system.dart';
import '../core/speech/morph_tokenizer.dart';
import '../core/speech/speech.dart';
import '../core/speech/stt_log_repository.dart';
import '../core/speech/stt_speech_recognizer.dart';
import '../core/speech/tts_model_voice.dart';
import '../core/utils/clock.dart';
import '../core/utils/perf_probe.dart';
import '../features/anki/data/android_anki_source.dart';
import '../features/anki/data/anki_config_repository.dart';
import '../features/anki/data/anki_source.dart';
import '../features/anki/data/waiting_repository.dart';
import '../features/anki/logic/anki_sync.dart';
import '../features/budget/data/budget_repository.dart';
import '../features/cards/data/card_repository.dart';
import '../features/cards/data/drift_card_repository.dart';
import 'demo/demo_anki_source.dart';
import 'demo/demo_seed.dart';
import 'demo/perf_log.dart';
import 'demo/scripted_speech.dart';

/// App Hanasu Demo: build với `--dart-define=HANASU_DEMO=true` (id `com.hanasu.app.demo`, cài song song app thật).
/// Thay Anki bằng dữ liệu thử ([DemoAnkiSource]); micro, nhận giọng, âm mẫu vẫn thật.
const isDemo = bool.fromEnvironment('HANASU_DEMO');

/// Container của app chạy trên máy: ghi đè provider bằng bản thật. Provider mặc định là bản trong bộ nhớ / không có
/// Anki để test không đụng đĩa hay kênh nền tảng.
ProviderContainer createAppContainer() {
  final db = AppDatabase.onDevice();
  const system = DeviceSpeechSystem();
  // Bản demo ghi mốc đo trải nghiệm cho tool/device_check.py (R-TN).
  final PerfProbe probe = isDemo ? LoggingPerfProbe() : const NoPerfProbe();
  return ProviderContainer(
    overrides: [
      perfProbeProvider.overrideWithValue(probe),
      speechSystemProvider.overrideWithValue(system),
      cardRepositoryProvider.overrideWithValue(DriftCardRepository(db)),
      ankiConfigRepositoryProvider.overrideWithValue(
        DriftAnkiConfigRepository(db),
      ),
      sttLogRepositoryProvider.overrideWithValue(DriftSttLogRepository(db)),
      budgetRepositoryProvider.overrideWithValue(DriftBudgetRepository(db)),
      waitingRepositoryProvider.overrideWithValue(DriftWaitingRepository(db)),
      // Demo + HANASU_FAKE_STT: câu "nói" lấy từ file adb đẩy vào, âm mẫu im lặng — thử không cần nói, không ồn.
      speechRecognizerProvider.overrideWithValue(
        isDemo && fakeSpeech
            ? ScriptedSpeechRecognizer(
                onMicLive: () => probe.end('mic', afterFrame: false),
              )
            : SttSpeechRecognizer(
                system: system,
                onMicLive: () => probe.end('mic', afterFrame: false),
              ),
      ),
      modelVoiceProvider.overrideWithValue(
        isDemo && fakeSpeech ? const SilentModelVoice() : TtsModelVoice(),
      ),
      if (isDemo)
        ankiSourceProvider.overrideWithValue(DemoAnkiSource.bundled())
      else if (Platform.isAndroid)
        ankiSourceProvider.overrideWithValue(const AndroidAnkiSource()),
      if (Platform.isAndroid)
        morphTokenizerProvider.overrideWithValue(ChannelMorphTokenizer()),
    ],
  );
}

/// Kiểm sẵn nhận giọng tiếng Nhật và nạp từ điển Kuromoji ngầm khi mở app (1–3 giây trên luồng riêng), để lần chấm đầu không phải chờ.
void warmUpSpeech(ProviderContainer container) {
  // Kiểm sẵn "máy nhận được tiếng Nhật" để lúc vào Luyện không phải chờ dịch vụ (L-2). Chưa có quyền micro thì
  // không hỏi gì.
  unawaited(
    container
        .read(speechRecognizerProvider)
        .check()
        .then<void>(
          (_) {},
          onError: (Object e) => debugPrint('Speech pre-check failed: $e'),
        ),
  );
  final tokenizer = container.read(morphTokenizerProvider);
  if (tokenizer is ChannelMorphTokenizer) {
    unawaited(
      tokenizer.warmUp().catchError(
        (Object e) => debugPrint('Kuromoji warm-up failed: $e'),
      ),
    );
  }
}

/// Đồng bộ Anki ngầm khi mở app (R-VAO-3): không chờ, không báo gì lên giao diện.
/// App Hanasu Demo: lần mở đầu gieo dữ liệu thử ([seedDemo]) rồi mới đồng bộ.
void syncAnkiInBackground(ProviderContainer container) {
  Future<void> seed() async {
    if (!isDemo) return;
    final source = container.read(ankiSourceProvider);
    if (source is! DemoAnkiSource) return;
    await seedDemo(
      config: container.read(ankiConfigRepositoryProvider),
      cards: container.read(cardRepositoryProvider),
      budget: container.read(budgetRepositoryProvider),
      source: source,
      clock: container.read(clockProvider),
    );
  }

  unawaited(
    seed()
        .then((_) => container.read(ankiSyncProvider).run())
        .then<void>(
          (_) {},
          onError: (Object e, StackTrace s) =>
              debugPrint('Anki sync failed: $e\n$s'),
        ),
  );
}

/// Ghi công dữ liệu đóng gói trong app (CC BY-SA 4.0 yêu cầu ghi nguồn) vào trang giấy phép của Flutter.
void registerDataLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'KANJIDIC2 (EDRDG)',
    ], await rootBundle.loadString('assets/data/KANJIDIC2_LICENSE.txt'));
  });
}
