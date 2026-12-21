import 'dart:convert';
import 'dart:io';

import '../lib/researchspace.dart';

void main(List<String> args) {
  var count = 0;
  void check(bool result, String message) {
    if (!result) throw StateError(message);
    count++;
  }

  void rejects(void Function() action, String message) {
    try {
      action();
    } on ArgumentError {
      count++;
      return;
    }
    throw StateError(message);
  }

  for (final g in researchGuides.values) {
    check(
      Draft(g).nextQuestionId == 'idea',
      'Start with the researcher’s idea: ${g.id}',
    );
    check(g.document.first == 'title', 'Title first in output: ${g.id}');
    check(
      g.interview.indexOf('summary') > g.interview.indexOf('evidence'),
      'Summary after method',
    );
  }
  final base = researchGuides['proposal']!;
  final g = base.adapt(
    headings: {'evidence': 'Evidence and sampling'},
    limits: {
      'collection': const Question(
        'collection',
        '',
        minWords: 5,
        minParagraphs: 2,
      ),
    },
  );
  rejects(
    () => base.adapt(
      limits: {
        'collection': const Question(
          'collection',
          '',
          minWords: 10,
          maxWords: 3,
        ),
      },
    ),
    'Reversed limits must fail',
  );
  final d = Draft(g);
  d.write('collection', 'I will use public records.');
  check(
    d.progress('evidence') == Progress.needsWork,
    'Incomplete section must stay amber',
  );
  d.write(
    'collection',
    'I will use public records.\n\nThe records cover one term.',
  );
  d.write(
    'procedure',
    'I will record the date, location and reported numbers.',
  );
  check(
    d.progress('evidence') == Progress.readyForReview,
    'Valid guide returns ready, not academic approval',
  );
  d.write('idea', 'PRIVATE IDEA MARKER');
  d.write('summary.text', 'A short summary.');
  d.write('title.text', 'Research <script> & study');
  d.write('title.author', 'Demo author');
  d.write('objectives', 'Compare two samples.');
  d.write('appendix.text', 'PRIVATE TEST MARKER');
  d.note('title.text', 'PRIVATE NOTE MARKER');
  d.cite(
    'collection',
    Citation('bookspace:test', 'Demo reference', locator: 'p. 7'),
  );
  d.cite(
    'appendix.text',
    Citation('bookspace:secret', 'PRIVATE REFERENCE MARKER'),
  );
  d.include('appendix', false);
  rejects(() => d.include('title', false), 'Title may not be excluded');
  rejects(
    () => d.setExportOrder(d.exportOrder.reversed.toList()),
    'Front matter must stay in front',
  );
  final ordered = [...d.exportOrder]
    ..remove('objectives')
    ..insert(4, 'objectives');
  d.setExportOrder(ordered);
  final encoded = jsonEncode(d.toStorage());
  final restored = Draft.restore(
    g,
    jsonDecode(encoded) as Map<String, dynamic>,
  );
  check(
    restored.privateNote('title.text') == 'PRIVATE NOTE MARKER',
    'Private note persisted only in storage',
  );
  check(!restored.isIncluded('appendix'), 'Exclusion survives restart');
  final doc = restored.assemble();
  final plain = doc.toPlainText(), html = doc.toPrintHtml();
  check(
    doc.contents.join('|') ==
        'Aim, objectives and questions|Evidence and sampling|References',
    'Needs the chosen ordering and actual non-empty sections',
  );
  check(
    plain.indexOf('Proposal summary') < plain.indexOf('Contents'),
    'Summary is front matter',
  );
  check(
    plain.contains('[1, p. 7]') && doc.references.single == 'Demo reference',
    'Locator + reference',
  );
  check(
    !plain.contains('PRIVATE') && !html.contains('PRIVATE'),
    'No private content in export',
  );
  check(
    !plain.contains('bookspace:test') && !html.contains('bookspace:test'),
    'Keep source IDs internal',
  );
  check(
    !html.contains('<script>') && html.contains('&lt;script&gt; &amp;'),
    'Escape markup',
  );
  check(
    html.contains('href="#evidence"') && html.contains('id="evidence"'),
    'Contents link matches heading',
  );
  final brief = doc.verdict(shareCoverDetails: true),
      long = doc.verdict(inlineWordLimit: 1, shareCoverDetails: true);
  check(
    brief.text == plain && brief.printableHtml == null,
    'Short Verdict uses plain text',
  );
  check(
    long.printableHtml == html && long.text == null,
    'Long Verdict uses same snapshot in printable HTML',
  );
  check(
    brief.instruction.contains('invent references'),
    'Review instruction carries the citation safeguard',
  );
  final appendixDraft =
      Draft.restore(g, jsonDecode(encoded) as Map<String, dynamic>);
  appendixDraft.include('appendix', true);
  appendixDraft.write('appendix.text', 'An included instrument description.');
  final withAppendix = appendixDraft.assemble();
  check(withAppendix.contents.last == 'Appendix notes',
      'Appendix follows references in contents');
  check(
      withAppendix
              .toPlainText()
              .indexOf('An included instrument description.') >
          withAppendix.toPlainText().lastIndexOf('Demo reference'),
      'Appendix follows reference body');
  check(withAppendix.toPrintHtml().contains('href="#appendix"'),
      'Appendix contents link');
  check(!doc.toPlainText().contains('PRIVATE IDEA MARKER'),
      'Private idea must not appear in review');
  check(!researchGuides['paper']!.contentsByDefault,
      'Journal guide does not default to contents');
  restored.write('procedure', 'Later edit');
  check(doc.toPlainText() == plain, 'Preview snapshot does not mutate on edit');
  check(wordCount('السلام Kiswahili 101') == 3, 'Count non-ASCII words');
  check(paragraphCount('A\r\n\r\nB') == 2, 'Windows paragraphs');
  if (args.isNotEmpty) File(args.first).writeAsStringSync(html);
  print(
    'PASS: $count ResearchSpace checks across ${researchGuides.length} guides',
  );
}
