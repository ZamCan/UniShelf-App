import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'engine.dart';

const _w = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';
const _r =
    'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
const _pr = 'http://schemas.openxmlformats.org/package/2006/relationships';
const _ct = 'http://schemas.openxmlformats.org/package/2006/content-types';

class AcademicWordStyle {
  final String font;
  final int fontPoints, marginTwips, lineTwips;
  const AcademicWordStyle({
    this.font = 'Times New Roman',
    this.fontPoints = 12,
    this.marginTwips = 1440,
    this.lineTwips = 360,
  });
}

String _xml(String value) => const HtmlEscape(HtmlEscapeMode.attribute).convert(
    String.fromCharCodes(value.runes.where((x) =>
        x == 9 ||
        x == 10 ||
        x == 13 ||
        (x >= 0x20 && x <= 0xd7ff) ||
        (x >= 0xe000 && x <= 0xfffd) ||
        (x >= 0x10000 && x <= 0x10ffff))));

String _run(String value) => value
    .replaceAll('\r\n', '\n')
    .split('\n')
    .map((t) => '<w:r><w:t xml:space="preserve">${_xml(t)}</w:t></w:r>')
    .join('<w:r><w:br/></w:r>');
String _p(String value, {String? style}) =>
    '<w:p>${style == null ? '' : '<w:pPr><w:pStyle w:val="$style"/></w:pPr>'}${_run(value)}</w:p>';

/// Creates a macro-free Word document locally from the same immutable snapshot.
Uint8List makeAcademicDocx(Snapshot doc,
    {AcademicWordStyle style = const AcademicWordStyle()}) {
  if (style.font.trim().isEmpty ||
      style.fontPoints < 8 ||
      style.fontPoints > 32 ||
      style.marginTwips < 360 ||
      style.marginTwips > 2880 ||
      style.lineTwips < 240 ||
      style.lineTwips > 720) {
    throw ArgumentError('Invalid academic page style.');
  }
  final titleSections = doc.sections.where((s) => s.id == 'title');
  if (titleSections.isEmpty ||
      titleSections.first.paragraphs.first.trim().isEmpty) {
    throw StateError(
        'Add the research title before producing the final Word document.');
  }
  final content = StringBuffer();
  final anchors = <String, int>{};
  final ordered = [...doc.body, ...doc.appendices];
  for (var i = 0; i < ordered.length; i++) {
    anchors[ordered[i].id] = i + 1;
  }
  final refsId = ordered.length + 1;
  String heading(String title, int id) =>
      '<w:p><w:pPr><w:pStyle w:val="Heading1"/></w:pPr>'
      '<w:bookmarkStart w:id="$id" w:name="Section$id"/>${_run(title)}'
      '<w:bookmarkEnd w:id="$id"/></w:p>';
  String link(String title, int id) =>
      '<w:p><w:hyperlink w:anchor="Section$id" w:history="1">${_run(title)}</w:hyperlink></w:p>';
  void writeBody(ExportSection section) {
    content.write(heading(section.title, anchors[section.id]!));
    for (final answer in section.paragraphs) {
      for (final block in answer.split(RegExp(r'\r?\n[ \t]*\r?\n'))) {
        content.write(_p(block));
      }
    }
  }

  final cover = titleSections.first.paragraphs;
  for (final line in doc.coverHeading) {
    content.write(_p(line, style: 'Cover'));
  }
  content.write(_p(cover.first, style: 'Title'));
  for (final line in cover.skip(1)) {
    content.write(_p(line, style: 'Cover'));
  }
  content.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
  for (final section in doc.sections
      .where((s) => frontIds.contains(s.id) && s.id != 'title')) {
    content.write(_p(section.title, style: 'Heading1'));
    for (final block in section.paragraphs) {
      content.write(_p(block));
    }
  }
  if (doc.showContents && doc.contents.isNotEmpty) {
    content.write(_p('Contents', style: 'Heading1'));
    for (final sec in doc.body) {
      content.write(link(sec.title, anchors[sec.id]!));
    }
    if (doc.references.isNotEmpty) {
      content.write(link('References', refsId));
    }
    for (final sec in doc.appendices) {
      content.write(link(sec.title, anchors[sec.id]!));
    }
  }
  for (final sec in doc.body) {
    writeBody(sec);
  }
  if (doc.references.isNotEmpty) {
    content.write(heading('References', refsId));
    for (final (i, reference) in doc.references.indexed) {
      content.write(_p('[${i + 1}] $reference'));
    }
  }
  for (final sec in doc.appendices) {
    writeBody(sec);
  }
  final m = style.marginTwips;
  const decl = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  final entries = <String, String>{
    '[Content_Types].xml': '<Types xmlns="$_ct">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
        '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/></Types>',
    '_rels/.rels': '<Relationships xmlns="$_pr">'
        '<Relationship Id="rId1" Type="$_r/officeDocument" Target="word/document.xml"/></Relationships>',
    'word/_rels/document.xml.rels': '<Relationships xmlns="$_pr">'
        '<Relationship Id="rId1" Type="$_r/styles" Target="styles.xml"/>'
        '<Relationship Id="rId2" Type="$_r/footer" Target="footer1.xml"/></Relationships>',
    'word/document.xml':
        '<w:document xmlns:w="$_w" xmlns:r="$_r"><w:body>$content'
            '<w:sectPr><w:footerReference w:type="default" r:id="rId2"/>'
            '<w:pgSz w:w="11906" w:h="16838"/>'
            '<w:pgMar w:top="$m" w:right="$m" w:bottom="$m" w:left="$m"'
            ' w:header="720" w:footer="720" w:gutter="0"/><w:titlePg/>'
            '</w:sectPr></w:body></w:document>',
    'word/styles.xml': '<w:styles xmlns:w="$_w"><w:docDefaults><w:rPrDefault><w:rPr>'
        '<w:rFonts w:ascii="${_xml(style.font)}" w:hAnsi="${_xml(style.font)}"/>'
        '<w:sz w:val="${style.fontPoints * 2}"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr>'
        '<w:spacing w:after="160" w:line="${style.lineTwips}" w:lineRule="auto"/>'
        '</w:pPr></w:pPrDefault></w:docDefaults>'
        '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>'
        '<w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/>'
        '<w:pPr><w:jc w:val="center"/></w:pPr><w:rPr><w:b/><w:sz w:val="36"/></w:rPr></w:style>'
        '<w:style w:type="paragraph" w:styleId="Cover"><w:name w:val="Cover"/>'
        '<w:pPr><w:jc w:val="center"/></w:pPr></w:style>'
        '<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/>'
        '<w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:outlineLvl w:val="0"/></w:pPr>'
        '<w:rPr><w:b/><w:sz w:val="28"/></w:rPr></w:style></w:styles>',
    'word/footer1.xml':
        '<w:ftr xmlns:w="$_w"><w:p><w:pPr><w:jc w:val="center"/></w:pPr>'
            '<w:fldSimple w:instr=" PAGE "><w:r><w:t>1</w:t></w:r></w:fldSimple></w:p></w:ftr>',
  };
  final zip = Archive();
  for (final part in entries.entries) {
    zip.addFile(ArchiveFile.bytes(part.key, utf8.encode('$decl${part.value}')));
  }
  return Uint8List.fromList(ZipEncoder().encode(zip));
}
