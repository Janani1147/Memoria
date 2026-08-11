import 'package:flutter/services.dart';
import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/core/error/exceptions.dart';

/// Dart-side wrapper around the native MediaPipe Tasks `TextEmbedder`
/// platform channel (see android/.../embedding/TextEmbedderChannel.kt).
/// This is the only class in the app that knows about the channel wire
/// format; everything else calls [embed] and gets back a plain vector.
class EmbeddingService {
  EmbeddingService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('com.memoria.app/text_embedder');

  final MethodChannel _channel;

  bool _initialized = false;
  int _dimension = AppConstants.fallbackEmbeddingDimension;

  int get dimension => _dimension;
  bool get isInitialized => _initialized;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    try {
      final result = await _channel.invokeMethod<int>('initialize', {
        'modelAssetPath': AppConstants.embeddingModelAssetPath,
      });
      _dimension = result ?? AppConstants.fallbackEmbeddingDimension;
      _initialized = true;
    } on PlatformException catch (e) {
      if (e.code == 'MODEL_NOT_FOUND') {
        throw ModelNotFoundException(e.message ?? const ModelNotFoundException().message);
      }
      throw EmbeddingFailedException(e.message ?? 'MediaPipe TextEmbedder failed to initialize.');
    } on MissingPluginException {
      // Occurs only when running on a platform without the native channel
      // registered (e.g. a plain `flutter test` host) — surfaced the same
      // way a missing model would be, since embedding is unavailable either way.
      throw const ModelNotFoundException(
        'Native text embedder channel is unavailable on this platform.',
      );
    }
  }

  Future<List<double>> embed(String text) async {
    await ensureInitialized();
    try {
      final result = await _channel.invokeMethod<List<Object?>>('embed', {'text': text});
      if (result == null) {
        throw const EmbeddingFailedException('Native embedder returned no result.');
      }
      return result.map((e) => (e as num).toDouble()).toList(growable: false);
    } on PlatformException catch (e) {
      throw EmbeddingFailedException(e.message ?? 'Failed to embed text.');
    }
  }

  Future<void> dispose() async {
    if (!_initialized) return;
    await _channel.invokeMethod<void>('dispose');
    _initialized = false;
  }
}
