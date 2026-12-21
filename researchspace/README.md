# UniShelf ResearchSpace | offline research core

This additive Dart package models the workflow. It does not modify UniShelf’s published APK,
recover its widget source, use an AI API, or alter BookSpace.

## Engineering handoff
- [Product design and engineering requirements](docs/ENGINEERING_SPEC.md): ResearchSpace, Field Reports and the shared academic document system.
- [Implementation sequence and acceptance gates](docs/IMPLEMENTATION_HANDOFF.md): start here when continuing the build.

## Writing versus publication
- Writing starts at the researcher’s private idea, then builds a publishable problem statement.
  It progresses through aims/objectives/questions, literature, design, evidence, analysis,
  ethics and limitations, then timeline (proposal) or results/discussion (completed work).
  Summary and title details can be completed later. The guide offers a next question;
  the student can write answers in any order.
- The document begins with title information, optional dedication and acknowledgements
  where applicable, then abstract/summary, optional linked contents, ordered body
  sections, references and any included appendix. Empty optional sections are omitted.
- Presets: general proposal, Computing project, Business/Social Science survey,
  Science lab report, systematic review, and empirical paper. These starter guides are
  not university rubrics or publication checklists. Title page = front matter;
  each stable question ID is an editable response block belonging to a section.
- Lecturer-supplied word and paragraph limits are configurable per answer. A blank line
  starts a paragraph. Sidebar progress maps to not started, needs work and ready for
  review; green does not assess methods or evidence. Page limits and final page numbers
  need the host’s actual paginated PDF renderer. The current HTML has linked headings,
  not guessed page numbers. Review and export may be used on incomplete drafts.

## Flutter adapter boundary
- Import `package:unishelf_researchspace/researchspace.dart` from the actual
  Flutter project using a path dependency. Supply text fields/cards for each guide
  section and question, call `Draft.progress` / `checkAnswer`, and store
  `Draft.toStorage()` in the app’s private storage. Restore with the same guide
  version and rubric. Private storage state is never a share payload.
- Bind BookSpace references through `Citation` with a stable source ID and a readable
  reference/optional page locator. Only references belonging to included answer blocks
  appear in export. This core never opens or attaches source file bytes.
- Use a single `assemble()` snapshot for preview and export. Output is plain text or
  standalone printable A4 HTML or editable Word. Native Save as PDF and page-numbered
  contents are still Flutter integration work. No shell or browser access from this code.
- Verdict prepares copyable research text or printable HTML for longer work plus a
  draft-specific supervisor instruction. Preview the resulting packet and ask the
  student before copying/sharing externally. The private idea, private notes and
  excluded sections never enter the packet. Still ask the student to check included
  text for personal data; this engine does not detect every identifier. Attach any
  returned feedback to the student's own project without changing answers.
- Next integration test: write Methodology first, finish Summary last, exclude a
  private note, restart offline, and inspect the preview in a separate viewer. Verify
  the printed section order and that the marker and source PDF are absent.

## Verify
Requires Dart 3.3 or later. Word packages use the pinned Dart archive library.
```sh
dart pub get
dart analyze
dart run tool/verify.dart
dart run tool/verify_documents.dart /tmp/ResearchSpace.docx
dart run tool/verify.dart /tmp/researchspace-demo.html
```

## Cover, document intake and Word
- Feed the selected course profile into `Draft(courseDefaults: ...)` or call
  `cover.syncCourse`. Project overrides take precedence (including an explicit
  blank); a reset returns to inheritance. Saved project state records overrides,
  not a copy of the course profile. A new preview snapshot reflects new defaults.
- `ResearchIntake.fromUtf8Text` can accept a plain-text file; PDF/Word readers
  and camera OCR can provide ordered `SourcePage` text. A plain-text block number
  is not a verified printed page number. Keep the original file in the host app,
  separately from original extracted text and the user's edited excerpts.
- `suggest` is local keyword relevance ranking, not an AI model or academic
  verification. It ignores standalone labeled page numbers in ranking, never
  removes meaningful numbers, and never automatically selects or inserts text.
  The editor works on selected paragraphs in source order; confirm before insertion.
  Save review edits in private storage via `toStorage`; restore rejects changed
  original blocks. No automatic citations: the student confirms source details.
- `makeAcademicDocx` creates editable Word OOXML from the existing export
  snapshot. Defaults are A4, one-inch margins, 12-point Times New Roman, 1.5-line
  spacing, headings, linked contents and a page-number field. These are defaults,
  not an assertion of a particular institution’s requirements. Set Word-specific
  font, margins and spacing with `AcademicWordStyle`. Word layouts and page fields
  rely on the reader to paginate. Verdict omits identifying cover fields by default.
- Follow up in the actual Flutter checkout with document picking, parsing/OCR,
  an editable review screen, on-device print-to-PDF and a test on a real handset.

Academic starting points: [OpenStax research methods](https://openstax.org/books/introduction-sociology-3e/pages/2-2-research-methods),
[MIT research reports](https://web.mit.edu/21w732/www/Handouts/scientific-paper.htm),
[NIH mixed methods guidance](https://obssr.od.nih.gov/sites/g/files/mnhszr296/files/Best_Practices_for_Mixed_Methods_Research.pdf#page=9),
and [EQUATOR’s design-specific reporting guidance](https://www.equator-network.org/library/).
