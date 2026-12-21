import 'engine.dart';

const _title = Section('title', 'Title page', [
  Question(
    'title.text',
    'What is the final title of your study?',
    kind: EntryKind.field,
  ),
  Question(
    'title.author',
    'What author or team name should appear?',
    kind: EntryKind.field,
  ),
  Question(
    'title.affiliation',
    'Does your lecturer require a course, institution or submission date?',
    kind: EntryKind.field,
    required: false,
  ),
]);
const _dedication = Section('dedication', 'Dedication', [
  Question(
    'dedication.text',
    'Would you like to dedicate this work to anyone?',
    required: false,
  ),
]);
const _acknowledgements = Section('acknowledgements', 'Acknowledgements', [
  Question(
    'acknowledgements.text',
    'Who contributed support that you should acknowledge?',
    required: false,
  ),
]);
const _idea = Section('problem', 'Introduction and problem', [
  Question(
    'idea',
    'What have you noticed, and what would you like to understand or improve? This idea note stays private.',
    exportable: false,
  ),
  Question(
    'problem',
    'Who or what is affected, what is already known, and why does the problem matter?',
  ),
]);
const _objectives = Section('objectives', 'Aim, objectives and questions', [
  Question('aim', 'What is the single overall aim?'),
  Question(
    'objectives',
    'What specific, achievable objectives support that aim?',
  ),
  Question(
    'questions',
    'Which focused research questions will the study answer?',
  ),
]);
const _literature = Section('literature', 'Literature review', [
  Question(
    'sources',
    'What do the most relevant sources agree or disagree about?',
  ),
  Question('gap', 'What is still unknown, and how does your study address it?'),
]);
const _design = Section('design', 'Methodology and research design', [
  Question(
    'approach',
    'Is your approach quantitative, qualitative, mixed, or another appropriate approach? Why?',
  ),
  Question(
    'design',
    'What design will connect the question to usable evidence? What alternatives did you consider?',
  ),
]);
const _planAnalysis = Section('analysis', 'Analysis plan', [
  Question(
    'analysis',
    'How will you organize and analyse the evidence to answer each question?',
  ),
  Question(
    'missing',
    'How will you handle missing data, contradictions or uncertainty?',
  ),
  Question(
    'integration',
    'If using mixed methods, where will numerical and qualitative evidence be integrated?',
    required: false,
  ),
]);
const _completedAnalysis = Section('analysis', 'Analysis methods', [
  Question('analysis',
      'How did you organize and analyse the evidence for each question?'),
  Question('missing',
      'How did you handle missing data, contradictions or uncertainty?'),
  Question('integration',
      'If using mixed methods, how did you integrate numerical and qualitative evidence?',
      required: false),
]);
const _ethics = Section('ethics', 'Ethics and limitations', [
  Question(
    'ethics',
    'What permissions, consent, privacy or safety measures apply? Explain if a measure is not applicable.',
  ),
  Question(
    'limitations',
    'What could bias or limit the study and what can you do about it?',
  ),
]);
const _appendix = Section('appendix', 'Appendix notes', [
  Question(
    'appendix.text',
    'What optional supporting material should be described here? Do not include participant identities.',
    required: false,
  ),
]);
const _findings = Section('findings', 'Results', [
  Question(
    'results',
    'What did you observe or measure for each question? Include contrary or missing results.',
  ),
]);
const _discussion = Section('discussion', 'Discussion and conclusions', [
  Question(
    'meaning',
    'What do the findings mean in relation to each question and the literature?',
  ),
  Question(
    'conclusions',
    'What conclusions and recommendations are supported, and what remains uncertain?',
  ),
]);
const _journalMethods = Section('evidence', 'Methods and evidence', [
  Question(
    'collection',
    'What empirical data, observations or records did you use, and how were they selected and collected?',
  ),
  Question(
    'procedure',
    'What instruments, variables and procedure would another investigator need to understand the study?',
  ),
]);
const _genericMethods = Section('evidence', 'Planned evidence collection', [
  Question(
    'collection',
    'Who or what will you study, and how will you select it?',
  ),
  Question(
    'procedure',
    'What evidence will you collect, with what instrument and in what sequence?',
  ),
]);
const _softwareMethods = Section('evidence', 'System design and evaluation', [
  Question(
    'collection',
    'Who are the intended users and what requirements or constraints did you establish?',
  ),
  Question(
    'procedure',
    'What did you build and how did you evaluate it? Define tasks, baseline and success criteria.',
  ),
]);
const _surveyMethods = Section(
  'evidence',
  'Population, sampling and instrument',
  [
    Question(
      'collection',
      'Who is the target population, how did you recruit a sample and who may be missing?',
    ),
    Question(
      'procedure',
      'What questionnaire or interview instrument did you pilot, and how did you administer it?',
    ),
  ],
);
const _labMethods = Section('evidence', 'Materials, variables and procedure', [
  Question(
    'collection',
    'Which materials, units, variables and controls did you use?',
  ),
  Question(
    'procedure',
    'How did you calibrate, repeat and record measurements and their uncertainty?',
  ),
]);
const _reviewMethods = Section('evidence', 'Search and selection methods', [
  Question(
    'collection',
    'Which databases, search terms and dates did you use?',
  ),
  Question(
    'procedure',
    'Which inclusion/exclusion, screening and appraisal rules did you follow?',
  ),
]);
const _reviewFindings = Section('findings', 'Search results and synthesis', [
  Question(
    'results',
    'How many studies were found and included, what patterns emerged, and where did studies disagree?',
  ),
]);
const _plan = Section('plan', 'Timeline and resources', [
  Question(
    'timeline',
    'When will you do each stage, and what access or resources are necessary?',
  ),
]);

Guide _make(
  String id,
  String title,
  Section evidence, {
  bool proposal = false,
  bool journal = false,
  Section results = _findings,
}) {
  final summary = Section(
    'summary',
    proposal ? 'Proposal summary' : 'Abstract',
    [
      Question(
        'summary.text',
        proposal
            ? 'Now summarise the problem, aim, planned method and expected contribution. Do not report invented findings.'
            : 'Now summarise the question, actual methods, main findings and supported conclusion.',
      ),
    ],
  );
  return Guide(
    id,
    title,
    [
      _title,
      if (!journal) ...[_dedication, _acknowledgements],
      summary,
      _idea,
      _objectives,
      _literature,
      _design,
      evidence,
      proposal ? _planAnalysis : _completedAnalysis,
      _ethics,
      if (proposal) _plan else ...[results, _discussion],
      _appendix,
    ],
    [
      'problem',
      'objectives',
      'literature',
      'design',
      'evidence',
      'analysis',
      'ethics',
      if (proposal) 'plan' else ...['findings', 'discussion'],
      'summary',
      'title',
      if (!journal) ...['dedication', 'acknowledgements'],
      'appendix',
    ],
    [
      'title',
      if (!journal) ...['dedication', 'acknowledgements'],
      'summary',
      'problem',
      'objectives',
      'literature',
      'design',
      'evidence',
      'analysis',
      'ethics',
      if (proposal) 'plan' else ...['findings', 'discussion'],
      'appendix',
    ],
    contentsByDefault: !journal,
  );
}

final researchGuides = Map<String, Guide>.unmodifiable({
  'proposal': _make(
    'proposal',
    'General proposal',
    _genericMethods,
    proposal: true,
  ),
  'computing': _make('computing', 'Computing project report', _softwareMethods),
  'survey': _make(
    'survey',
    'Business and Social Science survey',
    _surveyMethods,
  ),
  'lab': _make('lab', 'Science lab report', _labMethods),
  'review': _make(
    'review',
    'Systematic literature review',
    _reviewMethods,
    results: _reviewFindings,
  ),
  'paper': _make(
    'paper',
    'Empirical research paper',
    _journalMethods,
    journal: true,
  ),
});
