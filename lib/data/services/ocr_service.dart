import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:memoria/core/error/exceptions.dart';

/// Wraps Google ML Kit's on-device text recognizer. The model is bundled
/// with Play Services / downloaded once on first use and then runs fully
/// offline — no network call is made by this class itself.
class OcrService {
  OcrService() : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  Future<String> recognizeImageFile(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final result = await _recognizer.processImage(inputImage);
      return result.text;
    } catch (e) {
      throw OcrFailedException('OCR failed for $imagePath: $e');
    }
  }

  Future<void> dispose() => _recognizer.close();
}
