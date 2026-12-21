enum CoverField {
  university('University'),
  faculty('Faculty / school'),
  department('Department'),
  programme('Programme'),
  course('Course'),
  registration('Registration number'),
  supervisor('Supervisor'),
  submission('Submission date');

  final String label;
  const CoverField(this.label);
}

/// Absence inherits the current course setting. An explicit empty edit hides it.
class ResearchCover {
  final Map<CoverField, String> _courseDefaults;
  final Map<CoverField, String> _overrides = {};

  ResearchCover({Map<CoverField, String> courseDefaults = const {}})
      : _courseDefaults = Map.of(courseDefaults);

  void syncCourse(Map<CoverField, String> defaults) {
    _courseDefaults
      ..clear()
      ..addAll(defaults);
  }

  void edit(CoverField field, String value) => _overrides[field] = value.trim();
  void useCourseSetting(CoverField field) => _overrides.remove(field);
  bool hasOverride(CoverField field) => _overrides.containsKey(field);
  String value(CoverField field) =>
      (_overrides[field] ?? _courseDefaults[field] ?? '').trim();

  List<String> get leadingLines => [
        for (final field in [
          CoverField.university,
          CoverField.faculty,
          CoverField.department
        ])
          if (value(field).isNotEmpty) value(field),
      ];

  List<String> get detailLines => [
        for (final field in CoverField.values.skip(3))
          if (value(field).isNotEmpty) '${field.label}: ${value(field)}',
      ];

  Map<String, String> toStorage() =>
      _overrides.map((field, text) => MapEntry(field.name, text));
  void restoreOverrides(Map<String, dynamic> state) {
    final restored = {
      for (final f in CoverField.values)
        if (state.containsKey(f.name)) f: (state[f.name] as String).trim(),
    };
    _overrides
      ..clear()
      ..addAll(restored);
  }
}
