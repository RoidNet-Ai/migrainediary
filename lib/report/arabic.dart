/// Arabic shaping and bidi for the PDF.
///
/// The PDF library lays glyphs out one after another in the order they are
/// given, with no Arabic joining and no bidirectional reordering. Feeding it
/// logical Arabic produces disconnected letters in the wrong order, which is
/// exactly the machine-mangled text this app is meant to avoid. So: shape each
/// letter into its isolated, initial, medial or final presentation form, then
/// reorder the runs for display.
library;

class _Forms {
  const _Forms(this.isolated, this.final_, this.initial, this.medial);
  final String isolated;
  final String? final_;
  final String? initial;
  final String? medial;

  bool get joinsForward => initial != null;
}

String _c(int code) => String.fromCharCode(code);

final Map<String, _Forms> _forms = {
  'ء': _Forms(_c(0xFE80), null, null, null),
  'آ': _Forms(_c(0xFE81), _c(0xFE82), null, null),
  'أ': _Forms(_c(0xFE83), _c(0xFE84), null, null),
  'ؤ': _Forms(_c(0xFE85), _c(0xFE86), null, null),
  'إ': _Forms(_c(0xFE87), _c(0xFE88), null, null),
  'ئ': _Forms(_c(0xFE89), _c(0xFE8A), _c(0xFE8B), _c(0xFE8C)),
  'ا': _Forms(_c(0xFE8D), _c(0xFE8E), null, null),
  'ب': _Forms(_c(0xFE8F), _c(0xFE90), _c(0xFE91), _c(0xFE92)),
  'ة': _Forms(_c(0xFE93), _c(0xFE94), null, null),
  'ت': _Forms(_c(0xFE95), _c(0xFE96), _c(0xFE97), _c(0xFE98)),
  'ث': _Forms(_c(0xFE99), _c(0xFE9A), _c(0xFE9B), _c(0xFE9C)),
  'ج': _Forms(_c(0xFE9D), _c(0xFE9E), _c(0xFE9F), _c(0xFEA0)),
  'ح': _Forms(_c(0xFEA1), _c(0xFEA2), _c(0xFEA3), _c(0xFEA4)),
  'خ': _Forms(_c(0xFEA5), _c(0xFEA6), _c(0xFEA7), _c(0xFEA8)),
  'د': _Forms(_c(0xFEA9), _c(0xFEAA), null, null),
  'ذ': _Forms(_c(0xFEAB), _c(0xFEAC), null, null),
  'ر': _Forms(_c(0xFEAD), _c(0xFEAE), null, null),
  'ز': _Forms(_c(0xFEAF), _c(0xFEB0), null, null),
  'س': _Forms(_c(0xFEB1), _c(0xFEB2), _c(0xFEB3), _c(0xFEB4)),
  'ش': _Forms(_c(0xFEB5), _c(0xFEB6), _c(0xFEB7), _c(0xFEB8)),
  'ص': _Forms(_c(0xFEB9), _c(0xFEBA), _c(0xFEBB), _c(0xFEBC)),
  'ض': _Forms(_c(0xFEBD), _c(0xFEBE), _c(0xFEBF), _c(0xFEC0)),
  'ط': _Forms(_c(0xFEC1), _c(0xFEC2), _c(0xFEC3), _c(0xFEC4)),
  'ظ': _Forms(_c(0xFEC5), _c(0xFEC6), _c(0xFEC7), _c(0xFEC8)),
  'ع': _Forms(_c(0xFEC9), _c(0xFECA), _c(0xFECB), _c(0xFECC)),
  'غ': _Forms(_c(0xFECD), _c(0xFECE), _c(0xFECF), _c(0xFED0)),
  'ف': _Forms(_c(0xFED1), _c(0xFED2), _c(0xFED3), _c(0xFED4)),
  'ق': _Forms(_c(0xFED5), _c(0xFED6), _c(0xFED7), _c(0xFED8)),
  'ك': _Forms(_c(0xFED9), _c(0xFEDA), _c(0xFEDB), _c(0xFEDC)),
  'ل': _Forms(_c(0xFEDD), _c(0xFEDE), _c(0xFEDF), _c(0xFEE0)),
  'م': _Forms(_c(0xFEE1), _c(0xFEE2), _c(0xFEE3), _c(0xFEE4)),
  'ن': _Forms(_c(0xFEE5), _c(0xFEE6), _c(0xFEE7), _c(0xFEE8)),
  'ه': _Forms(_c(0xFEE9), _c(0xFEEA), _c(0xFEEB), _c(0xFEEC)),
  'و': _Forms(_c(0xFEED), _c(0xFEEE), null, null),
  'ى': _Forms(_c(0xFEEF), _c(0xFEF0), null, null),
  'ي': _Forms(_c(0xFEF1), _c(0xFEF2), _c(0xFEF3), _c(0xFEF4)),
};

/// Lam followed by an alef takes one ligature glyph and joins nothing after it.
final Map<String, _Forms> _lamAlef = {
  'ا': _Forms(_c(0xFEFB), _c(0xFEFC), null, null),
  'أ': _Forms(_c(0xFEF7), _c(0xFEF8), null, null),
  'إ': _Forms(_c(0xFEF9), _c(0xFEFA), null, null),
  'آ': _Forms(_c(0xFEF5), _c(0xFEF6), null, null),
};

const Set<int> _diacritics = {
  0x064B, 0x064C, 0x064D, 0x064E, 0x064F, 0x0650,
  0x0651, 0x0652, 0x0653, 0x0654, 0x0655, 0x0670,
};

bool _isArabicLetter(int rune) =>
    (rune >= 0x0620 && rune <= 0x064A) || rune == 0x0671;

/// Joins the letters in logical order. The result is shaped but still in
/// logical order; [toVisual] reorders it for display.
String shapeLogical(String input) {
  final runes = input.runes.where((r) => !_diacritics.contains(r)).toList();
  final out = StringBuffer();
  for (var i = 0; i < runes.length; i++) {
    final rune = runes[i];
    final ch = String.fromCharCode(rune);
    if (!_isArabicLetter(rune) || !_forms.containsKey(ch)) {
      out.write(ch);
      continue;
    }
    final prev = i > 0 ? runes[i - 1] : null;
    final prevCh = prev == null ? null : String.fromCharCode(prev);
    final prevJoins = prevCh != null &&
        _forms.containsKey(prevCh) &&
        _forms[prevCh]!.joinsForward;
    final next = i + 1 < runes.length ? runes[i + 1] : null;
    final nextCh = next == null ? null : String.fromCharCode(next);

    if (ch == 'ل' && nextCh != null && _lamAlef.containsKey(nextCh)) {
      final lig = _lamAlef[nextCh]!;
      out.write(prevJoins ? lig.final_ ?? lig.isolated : lig.isolated);
      i++; // the alef is consumed
      continue;
    }

    final forms = _forms[ch]!;
    final joinsNext = forms.joinsForward &&
        nextCh != null &&
        _forms.containsKey(nextCh);
    if (prevJoins && joinsNext) {
      out.write(forms.medial ?? forms.isolated);
    } else if (prevJoins) {
      out.write(forms.final_ ?? forms.isolated);
    } else if (joinsNext) {
      out.write(forms.initial ?? forms.isolated);
    } else {
      out.write(forms.isolated);
    }
  }
  return out.toString();
}

bool _isLtrRune(int rune) =>
    (rune >= 0x30 && rune <= 0x39) || // digits
    (rune >= 0x41 && rune <= 0x5A) ||
    (rune >= 0x61 && rune <= 0x7A) ||
    rune == 0x2E || rune == 0x3A || rune == 0x2F || rune == 0x25 ||
    rune == 0x2B || rune == 0x2D || rune == 0x3D || rune == 0x5F;

String _mirror(String s) {
  const pairs = {'(': ')', ')': '(', '[': ']', ']': '[', '{': '}', '}': '{'};
  return s.split('').map((c) => pairs[c] ?? c).join();
}

/// Logical text in, display-order text out, for a right-to-left paragraph.
String toVisual(String logical) {
  final shaped = shapeLogical(logical);
  final runes = shaped.runes.toList();
  final runs = <(bool ltr, String text)>[];
  var i = 0;
  while (i < runes.length) {
    final ltr = _isLtrRune(runes[i]);
    final start = i;
    while (i < runes.length && _isLtrRune(runes[i]) == ltr) {
      i++;
    }
    final text = String.fromCharCodes(runes.sublist(start, i));
    runs.add((ltr, text));
  }
  final out = StringBuffer();
  for (final run in runs.reversed) {
    if (run.$1) {
      out.write(run.$2);
    } else {
      out.write(_mirror(run.$2).split('').reversed.join());
    }
  }
  return out.toString();
}

/// Same, for one left-to-right paragraph that may contain Arabic words.
String toVisualLtr(String logical) {
  final shaped = shapeLogical(logical);
  final runes = shaped.runes.toList();
  final runs = <(bool ltr, String text)>[];
  var i = 0;
  while (i < runes.length) {
    final ltr = _isLtrRune(runes[i]);
    final start = i;
    while (i < runes.length && _isLtrRune(runes[i]) == ltr) {
      i++;
    }
    runs.add((ltr, String.fromCharCodes(runes.sublist(start, i))));
  }
  final out = StringBuffer();
  for (final run in runs) {
    if (run.$1) {
      out.write(run.$2);
    } else {
      out.write(run.$2.split('').reversed.join());
    }
  }
  return out.toString();
}
