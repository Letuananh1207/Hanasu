/// Cách ghép trường Anki → nội dung thẻ cho một note type (R-VAO-5). Lưu theo **tên** trường.
final class FieldMapping {
  const FieldMapping({
    required this.target,
    required this.meaningVi,
    this.reading,
    this.situations = const [],
  });

  /// Trường chứa từ đích (cả cụm, R-VAO-4).
  final String target;

  /// Trường chứa nghĩa tiếng Việt.
  final String meaningVi;

  /// Trường chứa cách đọc kana; không có → cách đọc rỗng.
  final String? reading;

  /// Các trường chứa tình huống; mỗi dòng trong một trường là một tình huống.
  final List<String> situations;

  factory FieldMapping.fromJson(Map<String, Object?> json) => FieldMapping(
        target: json['target']! as String,
        meaningVi: json['meaningVi']! as String,
        reading: json['reading'] as String?,
        situations: (json['situations'] as List? ?? const []).cast<String>(),
      );

  Map<String, Object?> toJson() => {
        'target': target,
        'meaningVi': meaningVi,
        'reading': reading,
        'situations': situations,
      };

  @override
  bool operator ==(Object other) =>
      other is FieldMapping &&
      other.target == target &&
      other.meaningVi == meaningVi &&
      other.reading == reading &&
      _sameList(other.situations, situations);

  @override
  int get hashCode =>
      Object.hash(target, meaningVi, reading, Object.hashAll(situations));

  @override
  String toString() =>
      'FieldMapping(target: $target, reading: $reading, meaningVi: $meaningVi, situations: $situations)';
}

/// Cấu hình đồng bộ Anki do người dùng chọn: deck nào, mỗi note type ghép trường ra sao.
final class AnkiConfig {
  const AnkiConfig({
    this.deckNames = const [],
    this.mappings = const {},
    this.syncedOnce = false,
  });

  /// Chưa chọn gì → không đồng bộ (R-VAO-5).
  static const empty = AnkiConfig();

  /// Tên deck đã chọn (gồm cả deck con).
  final List<String> deckNames;

  /// Cách ghép theo id note type. Note type chưa có cách ghép → bỏ qua note của nó.
  final Map<int, FieldMapping> mappings;

  /// Đã đồng bộ xong ít nhất một lần — các lần sau đồng bộ ngầm, Trang chủ không hiện gì (thiết kế 2026-12-08.2).
  /// Thêm sau bản đầu: JSON cũ không có khoá này → `false`.
  final bool syncedOnce;

  bool get isConfigured => deckNames.isNotEmpty;

  AnkiConfig copyWith({
    List<String>? deckNames,
    Map<int, FieldMapping>? mappings,
    bool? syncedOnce,
  }) =>
      AnkiConfig(
        deckNames: deckNames ?? this.deckNames,
        mappings: mappings ?? this.mappings,
        syncedOnce: syncedOnce ?? this.syncedOnce,
      );

  factory AnkiConfig.fromJson(Map<String, Object?> json) => AnkiConfig(
        deckNames: (json['deckNames'] as List? ?? const []).cast<String>(),
        mappings: {
          for (final e in (json['mappings'] as Map? ?? const {}).entries)
            int.parse(e.key as String):
                FieldMapping.fromJson((e.value as Map).cast<String, Object?>()),
        },
        syncedOnce: json['syncedOnce'] as bool? ?? false,
      );

  Map<String, Object?> toJson() => {
        'deckNames': deckNames,
        'mappings': {
          for (final e in mappings.entries) '${e.key}': e.value.toJson(),
        },
        'syncedOnce': syncedOnce,
      };

  @override
  bool operator ==(Object other) =>
      other is AnkiConfig &&
      other.syncedOnce == syncedOnce &&
      _sameList(other.deckNames, deckNames) &&
      other.mappings.length == mappings.length &&
      mappings.entries.every((e) => other.mappings[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
        syncedOnce,
        Object.hashAll(deckNames),
        Object.hashAllUnordered(mappings.entries.map((e) => Object.hash(e.key, e.value))),
      );
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
