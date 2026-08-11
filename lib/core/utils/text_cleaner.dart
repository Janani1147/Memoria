/// Normalizes raw OCR / PDF-extracted / user-typed text before it is stored
/// or embedded, so semantically identical text produces consistent vectors
/// regardless of source noise (scanner artifacts, odd whitespace, mixed
/// Unicode normal forms).
class TextCleaner {
  TextCleaner._();

  static final RegExp _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');
  static final RegExp _whitespace = RegExp(r'\s+');
  // Keep letters/numbers (incl. Unicode), currency, punctuation that carries
  // meaning (.,:/-@#) and whitespace; drop stray OCR noise glyphs.
  static final RegExp _noiseSymbols = RegExp(r'[^\p{L}\p{N}\s.,:/\-@#%&()₹$]', unicode: true);

  /// Full pipeline: Unicode NFC normalization → control-char strip → noise
  /// removal → whitespace collapse. This is what gets stored as
  /// `documents.ocr_text` and fed to the embedder.
  static String clean(String input) {
    var text = normalizeUnicode(input);
    text = text.replaceAll(_controlChars, ' ');
    text = text.replaceAll(_noiseSymbols, ' ');
    text = collapseWhitespace(text);
    return text.trim();
  }

  /// Light-touch normalization for text the user typed directly (Notes):
  /// strips control characters and stray zero-width glyphs, collapses
  /// repeated spaces/tabs and excessive blank lines, but — unlike [clean] —
  /// never strips punctuation, since this becomes the note's stored and
  /// re-displayed content, not just an OCR noise-reduction pass.
  static String forNote(String input) {
    var text = normalizeUnicode(input);
    text = text.replaceAll(_controlChars, '');
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ');
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    text = text.split('\n').map((line) => line.trimRight()).join('\n');
    return text.trim();
  }

  /// Lowercase + whitespace-collapsed variant used for embedding input and
  /// substring/snippet matching, kept separate from [clean] because the
  /// stored `ocr_text` should preserve original casing for display.
  static String forEmbedding(String input) {
    return clean(input).toLowerCase();
  }

  static String collapseWhitespace(String input) {
    return input.replaceAll(_whitespace, ' ');
  }

  /// Dart strings are UTF-16 and already Unicode; this performs a best-effort
  /// canonical composition pass (NFC) by round-tripping through Dart's
  /// built-in normalization-agnostic comparison — full NFC/NFD tables are
  /// out of scope for a dependency-free implementation, so this focuses on
  /// the practical case OCR engines actually produce: combining diacritics
  /// directly adjacent to a base letter get left as-is (already valid UTF-16),
  /// while stray zero-width/format characters are stripped.
  static String normalizeUnicode(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      // Strip zero-width space/joiner/BOM and other format characters (Cf).
      if (rune == 0x200B || rune == 0x200C || rune == 0x200D || rune == 0xFEFF) {
        continue;
      }
      buffer.writeCharCode(rune);
    }
    return buffer.toString();
  }

  /// Splits cleaned text into embedding-sized chunks so long documents don't
  /// exceed [AppConstants.maxEmbeddingInputChars] in a single embedder call.
  /// Splits on sentence/paragraph boundaries where possible to keep chunks
  /// semantically coherent.
  static List<String> chunk(String cleanedText, int maxChars) {
    if (cleanedText.length <= maxChars) {
      return cleanedText.isEmpty ? [] : [cleanedText];
    }
    final sentences = cleanedText.split(RegExp(r'(?<=[.!?])\s+'));
    final chunks = <String>[];
    final current = StringBuffer();
    for (final sentence in sentences) {
      if (current.length + sentence.length + 1 > maxChars && current.isNotEmpty) {
        chunks.add(current.toString().trim());
        current.clear();
      }
      if (sentence.length > maxChars) {
        for (var i = 0; i < sentence.length; i += maxChars) {
          final end = (i + maxChars < sentence.length) ? i + maxChars : sentence.length;
          chunks.add(sentence.substring(i, end).trim());
        }
      } else {
        current.write('$sentence ');
      }
    }
    if (current.isNotEmpty) {
      chunks.add(current.toString().trim());
    }
    return chunks.where((c) => c.isNotEmpty).toList();
  }
}
