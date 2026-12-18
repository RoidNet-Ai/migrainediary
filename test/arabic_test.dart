import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_diary/report/arabic.dart';

void main() {
  test('letters join into presentation forms', () {
    final shaped = shapeLogical('صداع');
    // Every letter must be a presentation form (U+FE70..U+FEFF), never the
    // bare logical letter: bare letters are what makes Arabic look broken.
    for (final rune in shaped.runes) {
      expect(rune, greaterThanOrEqualTo(0xFE70));
      expect(rune, lessThanOrEqualTo(0xFEFF));
    }
    expect(shaped.runes.length, 4);
  });

  test('lam-alef becomes one ligature glyph', () {
    final shaped = shapeLogical('لا');
    expect(shaped.runes.length, 1);
    expect(shaped.runes.first, 0xFEFB);
  });

  test('a right-to-left paragraph comes out in visual order', () {
    final visual = toVisual('ب');
    expect(visual.runes.first, greaterThanOrEqualTo(0xFE70));
    // A latin number inside Arabic stays in reading order.
    final mixed = toVisual('الشدة 7 من 10');
    expect(mixed.contains('10'), isTrue);
    // In display order the rightmost run comes last in the string, so the
    // left-hand number appears first.
    expect(mixed.indexOf('10') < mixed.indexOf('7'), isTrue);
  });

  test('english text is untouched', () {
    expect(toVisualLtr('Severity 7 of 10'), 'Severity 7 of 10');
  });
}
