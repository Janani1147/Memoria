import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/utils/text_cleaner.dart';

void main() {
  group('TextCleaner.clean', () {
    test('collapses whitespace runs into single spaces', () {
      expect(TextCleaner.clean('Hello    world\n\n\tfoo'), 'Hello world foo');
    });

    test('strips OCR noise glyphs but keeps meaningful punctuation', () {
      final cleaned = TextCleaner.clean('Invoice #123: Rs.500/- @ Store & Co (2024)');
      expect(cleaned, contains('#123'));
      expect(cleaned, contains('@'));
      expect(cleaned, contains('&'));
      expect(cleaned, contains('(2024)'));
    });

    test('drops zero-width and control characters', () {
      final withZeroWidth = 'Hello${String.fromCharCode(0x200B)}world';
      expect(TextCleaner.clean(withZeroWidth), 'Helloworld');
    });
  });

  group('TextCleaner.forNote', () {
    test('preserves punctuation unlike clean()', () {
      const note = "Isn't this great? Yes! \"Absolutely.\"";
      expect(TextCleaner.forNote(note), note);
    });

    test('preserves paragraph breaks (single blank line) but collapses excess', () {
      const note = 'Paragraph one.\n\n\n\n\nParagraph two.';
      expect(TextCleaner.forNote(note), 'Paragraph one.\n\nParagraph two.');
    });

    test('collapses repeated spaces within a line', () {
      expect(TextCleaner.forNote('a    b'), 'a b');
    });
  });

  group('TextCleaner.forEmbedding', () {
    test('lowercases the cleaned text', () {
      expect(TextCleaner.forEmbedding('Hello WORLD'), 'hello world');
    });
  });

  group('TextCleaner.chunk', () {
    test('returns a single chunk when text fits under the limit', () {
      expect(TextCleaner.chunk('short text', 100), ['short text']);
    });

    test('returns no chunks for empty text', () {
      expect(TextCleaner.chunk('', 100), <String>[]);
    });

    test('splits long text into multiple chunks at the limit', () {
      final longText = List.generate(20, (i) => 'Sentence number $i.').join(' ');
      final chunks = TextCleaner.chunk(longText, 50);
      expect(chunks.length, greaterThan(1));
      for (final chunk in chunks) {
        expect(chunk.length, lessThanOrEqualTo(50 + 20)); // allow one long sentence overflow
      }
    });
  });
}
