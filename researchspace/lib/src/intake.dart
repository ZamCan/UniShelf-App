import 'dart:convert';

import 'engine.dart';

final _token = RegExp(r'[\p{L}\p{N}]+', unicode: true);
final _blank = RegExp(r'\n[ \t]*\n+');
final _pageLabel = RegExp(
    r'^(?:page|ukurasa)\s+\d+(?:\s+(?:of|kati ya)\s+\d+)?$',
    caseSensitive: false);
const _stop = {
  'the',
  'and',
  'or',
  'for',
  'are',
  'was',
  'were',
  'who',
  'what',
  'which',
  'why',
  'how',
  'will',
  'did',
  'does',
  'that',
  'this',
  'with',
  'you',
  'your',
  'using',
  'study',
  'their',
  'from',
  'would',
  'have',
  'can',
  'about',
  'used',
};

class SourcePage {
  final int number;
  final String text;
  const SourcePage(this.number, this.text);
}

class ImportedParagraph {
  final String id, text;
  final int page;
  final bool likelyPageLabel;
  const ImportedParagraph(this.id, this.page, this.text, this.likelyPageLabel);
}

class ExcerptSuggestion {
  final ImportedParagraph source;
  final int matches;
  const ExcerptSuggestion(this.source, this.matches);
}

/// Receives text extracted by a document reader or OCR adapter. No file leaves the device.
class ResearchIntake {
  final String sourceId;
  final List<SourcePage> originalPages;

  ResearchIntake(this.sourceId, Iterable<SourcePage> pages)
      : originalPages = List.unmodifiable(pages) {
    if (sourceId.trim().isEmpty ||
        originalPages.isEmpty ||
        originalPages.any((p) => p.number < 1) ||
        originalPages.map((p) => p.number).toSet().length !=
            originalPages.length) {
      throw ArgumentError(
          'Supply a source ID and distinct positive page numbers.');
    }
  }

  /// Direct UTF-8 text support. Binary documents require an extraction adapter.
  factory ResearchIntake.fromUtf8Text(String sourceId, List<int> bytes) {
    if (bytes.isEmpty || bytes.length > 4 * 1024 * 1024) {
      throw const FormatException('Text must be nonempty and at most 4 MiB.');
    }
    final text = utf8.decode(bytes);
    if (text.contains(String.fromCharCode(0)) ||
        text.trim().isEmpty ||
        text.startsWith('%PDF-') ||
        text.startsWith('PK\u0003\u0004')) {
      throw const FormatException('Select a readable UTF-8 text file.');
    }
    return ResearchIntake(sourceId, [SourcePage(1, text)]);
  }

  List<ImportedParagraph> get blocks {
    final result = <ImportedParagraph>[];
    for (final page in originalPages) {
      var i = 0;
      for (final block in page.text.replaceAll('\r\n', '\n').split(_blank)) {
        final text = block.trim();
        if (text.isEmpty) continue;
        result.add(ImportedParagraph('${page.number}:${i++}', page.number, text,
            _pageLabel.hasMatch(text)));
      }
    }
    return List.unmodifiable(result);
  }

  Set<String> _terms(String text) => _token
      .allMatches(text.toLowerCase())
      .map((m) => m.group(0)!)
      .where((t) => t.length >= 3 && !_stop.contains(t))
      .toSet();

  List<ExcerptSuggestion> suggest(Question question,
      {Iterable<String> keywords = const [], int limit = 5}) {
    if (limit < 1) throw ArgumentError.value(limit);
    final wanted = _terms([question.prompt, ...keywords].join(' '));
    final hits = <ExcerptSuggestion>[];
    for (final block in blocks) {
      if (block.likelyPageLabel) continue;
      final score = _terms(block.text).intersection(wanted).length;
      if (score > 0) hits.add(ExcerptSuggestion(block, score));
    }
    hits.sort((a, b) {
      final score = b.matches.compareTo(a.matches);
      if (score != 0) return score;
      final page = a.source.page.compareTo(b.source.page);
      if (page != 0) return page;
      return int.parse(a.source.id.split(':').last)
          .compareTo(int.parse(b.source.id.split(':').last));
    });
    return List.unmodifiable(hits.take(limit));
  }

  IntakeReview review(String questionId) => IntakeReview._(this, questionId);
}

class IntakeReview {
  final ResearchIntake source;
  final String questionId;
  final Map<String, String> _edited = {};
  final Set<String> _selected = {};
  IntakeReview._(this.source, this.questionId);

  ImportedParagraph _block(String id) =>
      source.blocks.firstWhere((p) => p.id == id);
  void select(String id, {bool include = true}) {
    _block(id);
    include ? _selected.add(id) : _selected.remove(id);
  }

  void edit(String id, String value) {
    _block(id);
    _edited[id] = value.trim();
  }

  void resetEdit(String id) {
    _block(id);
    _edited.remove(id);
  }

  String preview() => source.blocks
      .where((p) => _selected.contains(p.id))
      .map((p) => _edited[p.id] ?? p.text)
      .where((s) => s.isNotEmpty)
      .join('\n\n');
  List<int> get reviewedPages => List.unmodifiable(source.blocks
      .where((p) =>
          _selected.contains(p.id) && (_edited[p.id] ?? p.text).isNotEmpty)
      .map((p) => p.page)
      .toSet());

  Map<String, Object> toStorage() => {
        'schema': 1,
        'source': source.sourceId,
        'question': questionId,
        'selected': _selected.toList(),
        'edited': Map.of(_edited),
        'sourceBlocks': {
          for (final b in source.blocks)
            if (_selected.contains(b.id) || _edited.containsKey(b.id))
              b.id: b.text,
        },
      };

  factory IntakeReview.restore(
      ResearchIntake source, Map<String, dynamic> state) {
    if (state['schema'] != 1 || state['source'] != source.sourceId) {
      throw const FormatException('Incompatible intake source.');
    }
    final review = source.review(state['question'] as String);
    final savedBlocks = Map<String, dynamic>.from(state['sourceBlocks'] as Map);
    for (final entry in savedBlocks.entries) {
      if (review._block(entry.key).text != entry.value) {
        throw const FormatException('The original excerpt changed.');
      }
    }
    for (final id in List<String>.from(state['selected'] as List)) {
      if (!savedBlocks.containsKey(id))
        throw const FormatException('Missing original excerpt.');
      review.select(id);
    }
    Map<String, String>.from(state['edited'] as Map).forEach((id, value) {
      if (!savedBlocks.containsKey(id))
        throw const FormatException('Missing original excerpt.');
      review.edit(id, value);
    });
    return review;
  }

  /// No import can silently replace an existing answer.
  void apply(Draft draft, {required bool confirmed, bool append = false}) {
    if (!confirmed)
      throw StateError('Preview and approve the selected text first.');
    final text = preview();
    if (text.isEmpty) throw StateError('Select at least one readable excerpt.');
    final old = draft.answer(questionId).trim();
    if (old.isNotEmpty && !append)
      throw StateError(
          'Existing answer must be kept or explicitly appended to.');
    draft.write(questionId, old.isEmpty ? text : '$old\n\n$text');
  }
}
