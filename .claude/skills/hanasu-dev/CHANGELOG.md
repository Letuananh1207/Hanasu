# Nhật ký bộ chuẩn

- 2026-12-07: Tạo bộ chuẩn. Feature-first + Riverpod 3 + go_router + gen-l10n (vi). Quy tắc E: LAYER, UIIMPORT, STRUCT. W: CROSS, COLOR, FONT, STRING, LONG.
- 2026-12-07: Theo tài liệu gốc (docs/SPEC.md, design/DESIGN.md): token mới AppColors/AppTextStyles/AppFonts/AppSpacing(sNN)/AppRadius/AppSizes; mẫu tầng logic/data dùng Card, CardRepository; bỏ ví dụ tự bịa.
- 2026-12-07: logic_layer trỏ code mẫu thật (practice/logic, core/utils/clock).
- 2026-12-07: data_layer: lưu thẻ bằng drift (decisions/0002), mẫu nối bản thật qua app/bootstrap.dart.
- 2026-12-08: giọng nói (decisions/0003): speech_to_text, Kuromoji qua kênh hanasu/morph + luật so khớp Dart, flutter_tts, log STT trong DB (schema 2).
- 2026-12-08: trải nghiệm là quy tắc (R-TN): quy trình bước 5, luật E-BUILDWAIT, mốc đo PerfProbe (core/utils/perf_probe.dart), đo trên máy `tool/device_check.py`.
