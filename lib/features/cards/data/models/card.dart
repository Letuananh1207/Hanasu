/// Tầng của thẻ (SPEC §5).
enum CardTier { tier1, tier2, tier3, graduated }

/// Thẻ luyện nói (SPEC §2). Nội dung (từ, nghĩa, tình huống) đến từ Anki; phần còn lại là tiến độ.
final class Card {
  const Card({
    required this.ankiNoteId,
    required this.target,
    required this.reading,
    required this.meaningVi,
    required this.situationsVi,
    required this.tier,
    required this.tier3PassDays,
    required this.intervalStep,
    required this.dueDate,
    required this.addedOn,
  });

  /// Liên kết về thẻ Anki gốc; cũng là khoá của thẻ trong app.
  final int ankiNoteId;

  /// Từ hoặc cả cụm đích (R-VAO-4), vd. `気を配る`.
  final String target;

  /// Cách đọc kana.
  final String reading;

  /// Nghĩa tiếng Việt — đề bài tầng 1–2.
  final String meaningVi;

  /// ≥ 3 tình huống tiếng Việt — đề bài tầng 3 (R-CHAM-2).
  final List<String> situationsVi;
  final CardTier tier;

  /// Số ngày đã đạt tầng 3 không gợi ý (0–3).
  final int tier3PassDays;

  /// Vị trí trong dãy khoảng ôn 1 → 3 → 7 → 14 (R-LICH-1); sau tốt nghiệp: số lần kiểm tra lại đã đạt (R-TANG-7).
  final int intervalStep;

  /// Ngày học đến hạn (nửa đêm giờ máy, xem `studyDay`).
  final DateTime dueDate;

  /// Ngày học thẻ vào app — đếm từ mới mỗi ngày (R-VAO-2).
  final DateTime addedOn;

  Card copyWith({
    String? target,
    String? reading,
    String? meaningVi,
    List<String>? situationsVi,
    CardTier? tier,
    int? tier3PassDays,
    int? intervalStep,
    DateTime? dueDate,
  }) =>
      Card(
        ankiNoteId: ankiNoteId,
        target: target ?? this.target,
        reading: reading ?? this.reading,
        meaningVi: meaningVi ?? this.meaningVi,
        situationsVi: situationsVi ?? this.situationsVi,
        tier: tier ?? this.tier,
        tier3PassDays: tier3PassDays ?? this.tier3PassDays,
        intervalStep: intervalStep ?? this.intervalStep,
        dueDate: dueDate ?? this.dueDate,
        addedOn: addedOn,
      );

  factory Card.fromJson(Map<String, Object?> json) => Card(
        ankiNoteId: json['ankiNoteId']! as int,
        target: json['target']! as String,
        reading: json['reading']! as String,
        meaningVi: json['meaningVi']! as String,
        situationsVi: (json['situationsVi']! as List).cast<String>(),
        tier: CardTier.values.byName(json['tier']! as String),
        tier3PassDays: json['tier3PassDays']! as int,
        intervalStep: json['intervalStep']! as int,
        dueDate: DateTime.parse(json['dueDate']! as String),
        addedOn: DateTime.parse(json['addedOn']! as String),
      );

  Map<String, Object?> toJson() => {
        'ankiNoteId': ankiNoteId,
        'target': target,
        'reading': reading,
        'meaningVi': meaningVi,
        'situationsVi': situationsVi,
        'tier': tier.name,
        'tier3PassDays': tier3PassDays,
        'intervalStep': intervalStep,
        'dueDate': dueDate.toIso8601String(),
        'addedOn': addedOn.toIso8601String(),
      };

  /// So tiến độ (nội dung đi theo [ankiNoteId]).
  @override
  bool operator ==(Object other) =>
      other is Card &&
      other.ankiNoteId == ankiNoteId &&
      other.tier == tier &&
      other.tier3PassDays == tier3PassDays &&
      other.intervalStep == intervalStep &&
      other.dueDate == dueDate;

  @override
  int get hashCode =>
      Object.hash(ankiNoteId, tier, tier3PassDays, intervalStep, dueDate);

  @override
  String toString() =>
      'Card($target, $tier, pass3=$tier3PassDays, step=$intervalStep, due=${dueDate.toIso8601String().substring(0, 10)})';
}
