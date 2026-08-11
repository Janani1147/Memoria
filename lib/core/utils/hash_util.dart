import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// SHA-256 file hashing used by incremental indexing to detect new,
/// modified, and (by absence) deleted documents without re-processing
/// unchanged files.
class HashUtil {
  HashUtil._();

  /// Streams the file through SHA-256 rather than loading it fully into
  /// memory, so multi-hundred-MB PDFs don't blow the heap during indexing.
  static Future<String> sha256OfFile(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static String sha256OfString(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }
}
