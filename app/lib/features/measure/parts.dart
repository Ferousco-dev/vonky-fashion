/// The parts offered on a new form, in the order a tailor takes them.
/// A part is stored in lower case and shown with a capital.
const standardParts = [
  'neck',
  'shoulder',
  'chest',
  'bust',
  'waist',
  'hip',
  'sleeve',
  'round sleeve',
  'wrist',
  'top length',
  'trouser length',
  'thigh',
  'knee',
  'ankle',
];

/// Other words people use for the same part.
const _sameAs = {
  'shoulders': 'shoulder',
  'hips': 'hip',
  'sleeves': 'sleeve',
  'sleeve length': 'sleeve',
  'arm': 'round sleeve',
  'bicep': 'round sleeve',
  'length': 'top length',
  'trouser': 'trouser length',
  'trousers': 'trouser length',
  'lap': 'thigh',
};

/// Tidies a typed part name: "  Hips " becomes "hip".
String partKey(String typed) {
  final key = typed.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  return _sameAs[key] ?? key;
}

String partLabel(String key) =>
    key.isEmpty ? key : key[0].toUpperCase() + key.substring(1);

/// Parts to start with for a kind of cloth nobody here has measured yet.
/// The first rule whose word is in the name wins; anything else gets the
/// standard list.
const _byKind = {
  'cap': ['head'],
  'hat': ['head'],
  'fila': ['head'],
  'gele': ['head'],
  'trouser': ['waist', 'hip', 'thigh', 'knee', 'ankle', 'trouser length'],
  'short': ['waist', 'hip', 'thigh', 'trouser length'],
  'skirt': ['waist', 'hip', 'skirt length'],
  'shirt': ['neck', 'shoulder', 'chest', 'sleeve', 'wrist', 'top length'],
  'blouse': ['shoulder', 'bust', 'waist', 'sleeve', 'top length'],
  'gown': ['shoulder', 'bust', 'waist', 'hip', 'sleeve', 'gown length'],
  'dress': ['shoulder', 'bust', 'waist', 'hip', 'sleeve', 'gown length'],
};

List<String> startingParts(String kind) {
  final name = kind.toLowerCase();
  for (final rule in _byKind.entries) {
    if (name.contains(rule.key)) return rule.value;
  }
  return standardParts;
}
