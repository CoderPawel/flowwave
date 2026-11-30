import 'package:flutter/services.dart';

import 'note.dart';

/// Limits a text field in code points, the unit the API counts, rather than
/// UTF-16 units or grapheme clusters.
class CodePointLimit extends TextInputFormatter {
  const CodePointLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => codePointLength(newValue.text) > max ? oldValue : newValue;
}
