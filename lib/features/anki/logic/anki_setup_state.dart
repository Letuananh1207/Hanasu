import '../data/models/anki_catalog.dart';
import '../data/models/anki_config.dart';
import 'deck_tree.dart';
import 'mapping_draft.dart';

/// Bước của luồng Kết nối Anki (dòng phụ dưới tiêu đề khay).
enum SetupStep { decks, fields }

/// Trạng thái khay Kết nối Anki — mỗi lớp ứng với một (nhóm) artboard `Anki*` trong thiết kế 2026-12-08.1.
sealed class AnkiSetupState {
  const AnkiSetupState();
}

/// `AnkiIos`.
final class SetupUnsupported extends AnkiSetupState {
  const SetupUnsupported();
}

/// `AnkiNotInstalled`.
final class SetupNotInstalled extends AnkiSetupState {
  const SetupNotInstalled();
}

/// `AnkiPermission`.
final class SetupNeedsPermission extends AnkiSetupState {
  const SetupNeedsPermission();
}

/// `AnkiPermissionDenied`.
final class SetupPermissionDenied extends AnkiSetupState {
  const SetupPermissionDenied();
}

/// `AnkiLoading`. [step] null → lúc kiểm tra ban đầu (chưa biết bước).
final class SetupLoading extends AnkiSetupState {
  const SetupLoading([this.step]);

  final SetupStep? step;
}

/// `AnkiError` — "Thử lại" chạy lại bước vừa lỗi.
final class SetupError extends AnkiSetupState {
  const SetupError(this.step);

  final SetupStep? step;
}

/// `AnkiDecksEmpty` / `AnkiDecks`.
final class SetupDecks extends AnkiSetupState {
  const SetupDecks({required this.decks, required this.selected});

  final List<DeckNode> decks;

  /// Deck đã chọn (không gồm deck con của deck đã chọn — chúng hiện "gồm theo cha").
  final Set<String> selected;

  bool get canContinue => selected.isNotEmpty;

  bool isIncluded(String deck) => includedByParent(deck, selected);
}

/// `AnkiMapping` / `AnkiMappingMulti` / `AnkiMappingMissing`.
final class SetupMapping extends AnkiSetupState {
  const SetupMapping({
    required this.deckNames,
    required this.noteTypes,
    required this.samples,
    required this.drafts,
    required this.currentTypeId,
  });

  final List<String> deckNames;

  /// Note type có trong các deck đã chọn, theo thứ tự gặp.
  final List<AnkiNoteType> noteTypes;

  /// Một note thật mỗi note type — thẻ mẫu và giá trị mẫu trong khay chọn trường.
  final Map<int, RawAnkiNote> samples;
  final Map<int, MappingDraft> drafts;
  final int? currentTypeId;

  AnkiNoteType? get current =>
      noteTypes.where((t) => t.id == currentTypeId).firstOrNull;

  MappingDraft? get currentDraft =>
      currentTypeId == null ? null : drafts[currentTypeId];

  RawAnkiNote? get currentSample =>
      currentTypeId == null ? null : samples[currentTypeId];

  bool isComplete(int typeId) => drafts[typeId]?.isComplete ?? false;

  SetupMapping copyWith({Map<int, MappingDraft>? drafts, int? currentTypeId}) =>
      SetupMapping(
        deckNames: deckNames,
        noteTypes: noteTypes,
        samples: samples,
        drafts: drafts ?? this.drafts,
        currentTypeId: currentTypeId ?? this.currentTypeId,
      );
}

/// `AnkiConnected`.
final class SetupConnected extends AnkiSetupState {
  const SetupConnected({
    required this.config,
    required this.noteTypes,
    this.parentDecks = const {},
  });

  final AnkiConfig config;

  /// Deck đã chọn có deck con — hiện thêm "(gồm deck con)".
  final Set<String> parentDecks;

  /// Note type có trong các deck đã chọn — mỗi dòng của khối "Cách ghép"; chưa có trong [AnkiConfig.mappings] →
  /// "chưa ghép".
  final List<AnkiNoteType> noteTypes;
}
