// The same rules as `normalizeNote` in @flowwave/core, for the notes of
// check-ins (decision 0016) and lifestyle events (decision 0017).

const int noteMaxCharacters = 280;

/// Unicode code points, as PostgreSQL counts `varchar(280)`: an emoji is one.
int codePointLength(String text) => text.runes.length;

/// A note that breaks a rule; features report it under their own field.
class InvalidNote implements Exception {
  const InvalidNote(this.message);

  final String message;

  @override
  String toString() => 'InvalidNote($message)';
}

/// Trims the note with Dart's `String.trim`, whose character set the API
/// uses too; an empty note is no note. Throws [InvalidNote].
String? normalizeNote(Object? value) {
  if (value == null) return null;
  if (value is! String) throw const InvalidNote('Expected text or null.');
  if (value.contains('\u0000')) {
    throw const InvalidNote('Must not contain NUL.');
  }
  // Unpaired surrogates appear as runes in the surrogate range.
  if (value.runes.any((r) => r >= 0xd800 && r <= 0xdfff)) {
    throw const InvalidNote('Must be valid Unicode text.');
  }
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  if (codePointLength(trimmed) > noteMaxCharacters) {
    throw const InvalidNote('At most $noteMaxCharacters characters.');
  }
  return trimmed;
}
