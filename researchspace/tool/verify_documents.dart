import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

import '../lib/researchspace.dart';

void main(List<String> args) {
  var count = 0;
  void check(bool value, String message) {
    if (!value) throw StateError(message);
    count++;
  }

  void rejects(void Function() f, String message) {
    try {
      f();
    } on StateError {
      count++;
      return;
    } on FormatException {
      count++;
      return;
    }
    throw StateError(message);
  }

  final guide = researchGuides['proposal']!;
  const prefs = {
    CoverField.university: 'Demo University',
    CoverField.department: 'Department of Computing',
    CoverField.course: 'CS101 Research Skills',
    CoverField.supervisor: 'Private Supervisor Name',
  };
  final missingTitle = Draft(guide);
  missingTitle.write('title.author', 'Not a title');
  rejects(() => makeAcademicDocx(missingTitle.assemble()),
      'An author is not a research title');
  check(
      ResearchIntake.fromUtf8Text(
              'txt', utf8.encode('Paragraph with 14 results.'))
          .blocks
          .single
          .text
          .contains('14'),
      'Read real UTF-8 input bytes');
  rejects(() => ResearchIntake.fromUtf8Text('pdf', utf8.encode('%PDF-1.7')),
      'Do not mistake a PDF byte stream for text');
  final d = Draft(guide, courseDefaults: prefs);
  d.cover.edit(CoverField.department, 'School of Engineering');
  d.cover.edit(CoverField.supervisor, '');
  d.cover.edit(CoverField.registration, 'TEST-1234');
  d.write('title.text', 'An offline research proposal');
  d.write('title.author', 'Demo Student');
  d.write('summary.text', 'The example describes a planned study.');
  d.write('dedication.text', 'For our first readers.');
  d.write('objectives', 'Compare offline reading times.');
  d.note('collection', 'PRIVATE NOTE MARKER');
  const scan = 'Page 2 of 3\n\nThe sample included 12 participants in 2026.\n\n'
      'Lunch and opening hours are on the back.';
  final intake = ResearchIntake('scan-test', const [SourcePage(2, scan)]);
  final q = guide.section('evidence').questions.first;
  final suggestions = intake.suggest(q, keywords: ['sample', 'participants']);
  check(suggestions.first.source.text.contains('12 participants'),
      'Find a relevant excerpt');
  check(intake.blocks.first.likelyPageLabel,
      'Labeled page numbers are not suggested');
  check(!suggestions.any((v) => v.source.likelyPageLabel),
      'Suppress explicit decorative label in ranking');
  check(intake.originalPages.single.text == scan, 'Incoming text is unchanged');

  final edited = intake.review('collection');
  final picked = suggestions.first.source.id;
  edited.edit(
      picked, 'The sample included 12 participants aged 18–24 in 2026.');
  check(edited.preview().isEmpty,
      'Ranking and edits do not automatically select content');
  edited.select(picked);
  rejects(() => edited.apply(d, confirmed: false),
      'Intake must require confirmation');
  final approved = IntakeReview.restore(intake,
      jsonDecode(jsonEncode(edited.toStorage())) as Map<String, dynamic>);
  check(approved.reviewedPages.single == 2, 'Preserve source page');
  rejects(
      () => IntakeReview.restore(
          ResearchIntake(
              'scan-test', [SourcePage(2, scan.replaceFirst('12', '15'))]),
          approved.toStorage()),
      'Reject changed source');
  approved.apply(d, confirmed: true);
  rejects(() => approved.apply(d, confirmed: true),
      'Never overwrite an answer silently');
  check(d.answer('collection').contains('18–24 in 2026'),
      'Retain meaningful numbers');
  check(!d.answer('collection').contains('Lunch'),
      'Do not add irrelevant paragraph');
  d.cite(
      'collection',
      Citation('bookspace:demo', 'Demo author. Research guide.',
          locator: 'p. 2'));
  final stored = jsonDecode(jsonEncode(d.toStorage())) as Map<String, dynamic>;
  final reopened = Draft.restore(guide, stored, courseDefaults: {
    ...prefs,
    CoverField.course: 'CS102 Research Seminar',
  });
  check(reopened.cover.value(CoverField.course) == 'CS102 Research Seminar',
      'Sync changed course default');
  check(reopened.cover.value(CoverField.department) == 'School of Engineering',
      'Persist local edit');
  check(reopened.cover.value(CoverField.supervisor).isEmpty,
      'Explicitly blank cover field stays hidden');
  reopened.cover.useCourseSetting(CoverField.department);
  check(
      reopened.cover.value(CoverField.department) == 'Department of Computing',
      'Reset to course setting');

  final doc = reopened.assemble();
  check(doc.toPrintHtml().contains('Demo University'),
      'Printable HTML has full cover');
  final review = doc.verdict();
  check(review.text!.contains('An offline research proposal'),
      'Verdict retains research title');
  check(
      !review.text!.contains('TEST-1234') &&
          !review.text!.contains('Demo Student') &&
          !review.text!.contains('Demo University'),
      'Verdict omits identifying cover details by default');
  final bytes = makeAcademicDocx(doc);
  final zip = ZipDecoder().decodeBytes(bytes, verify: true);
  String part(String name) => utf8.decode(zip.findFile(name)!.content);
  final xml = part('word/document.xml');
  check(zip.length == 6,
      'Document includes required OPC, styles and footer parts');
  check(
      xml.indexOf('Demo University') <
          xml.indexOf('An offline research proposal'),
      'Institution on cover');
  check(xml.indexOf('For our first readers.') < xml.indexOf('Contents'),
      'Dedication in front matter');
  check(xml.contains('CS102 Research Seminar') && xml.contains('18–24 in 2026'),
      'Word retains edited text');
  check(
      !xml.contains('PRIVATE NOTE') &&
          !xml.contains('Lunch') &&
          !xml.contains('Private Supervisor Name'),
      'Word has no private or discarded text');
  check(part('word/footer1.xml').contains(' PAGE '),
      'Word footer has a real page field');
  check(part('word/styles.xml').contains('Times New Roman'),
      'Academic font defaults');
  if (args.isNotEmpty) File(args.first).writeAsBytesSync(bytes);
  print('PASS: $count cover, intake, privacy and academic Word checks');
}
