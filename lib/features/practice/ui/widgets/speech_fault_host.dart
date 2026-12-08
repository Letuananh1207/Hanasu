import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/speech/speech.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../logic/practice_notifier.dart';
import 'speech_fault_sheet.dart';

/// Mở / đóng khay lỗi cố định theo `PracticeViewState.fault` (design 2026-12-08.4, R-CHAM-13): lỗi xuất hiện → khay;
/// lỗi hết (cho phép micro, quay lại app đã sửa) → khay tự đóng; người học đóng khay → `dismissSpeechFault`.
/// Quay lại app (từ cài đặt) → kiểm lại lỗi.
class SpeechFaultHost extends ConsumerStatefulWidget {
  const SpeechFaultHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SpeechFaultHost> createState() => _SpeechFaultHostState();
}

class _SpeechFaultHostState extends ConsumerState<SpeechFaultHost> {
  late final AppLifecycleListener _life;
  bool _open = false;

  /// Khay đang được đóng vì lỗi đã hết (không phải người học đóng).
  bool _closingByHost = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () => ref.read(practiceProvider.notifier).recheckFault(),
    );
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _show() async {
    _open = true;
    await showAppSheet<void>(
      context,
      height: AppSheetHeight.low,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final fault = ref.watch(practiceViewProvider.select((v) => v?.fault));
          if (fault == null) return const SizedBox.shrink();
          final n = ref.read(practiceProvider.notifier);
          final system = ref.read(speechSystemProvider);
          return SpeechFaultSheet(
            help: helpFor(fault),
            onPrimary: switch (fault) {
              SpeechFault.micDenied => n.allowMic,
              SpeechFault.micBlocked => system.openAppSettings,
              SpeechFault.sttMissing => system.openRecognizerSettings,
            },
            onRetry: n.recheckFault,
          );
        },
      ),
    );
    _open = false;
    final byHost = _closingByHost;
    _closingByHost = false;
    if (!mounted) return;
    if (!byHost) {
      ref.read(practiceProvider.notifier).dismissSpeechFault();
    } else if (ref.read(practiceViewProvider)?.fault != null) {
      // Lỗi mới xuất hiện trong lúc khay cũ đang đóng.
      unawaited(_show());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SpeechFault?>(practiceViewProvider.select((v) => v?.fault), (
      _,
      fault,
    ) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (fault != null && !_open) {
          unawaited(_show());
        } else if (fault == null && _open && !_closingByHost) {
          _closingByHost = true;
          Navigator.of(context).pop();
        }
      });
    });
    return widget.child;
  }
}

/// Khay "Thêm giọng đọc tiếng Nhật" (VoiceMissing) — mở từ hàng "Cách thêm" trong thẻ kết quả trượt.
Future<void> showVoiceMissingSheet(BuildContext context, WidgetRef ref) {
  final system = ref.read(speechSystemProvider);
  return showAppSheet<void>(
    context,
    height: AppSheetHeight.low,
    builder: (_) => SpeechFaultSheet(
      help: SpeechHelp.voiceMissing,
      onPrimary: system.openVoiceSettings,
    ),
  );
}
