import 'dart:typed_data';

/// Encodes embedding vectors as compact float32 BLOBs for SQLite storage
/// instead of JSON text, keeping a 512-dim embedding at 2KB instead of
/// ~6-8KB and avoiding parse overhead on every search.
class VectorCodec {
  VectorCodec._();

  static Uint8List encode(List<double> vector) {
    final float32 = Float32List.fromList(vector);
    return float32.buffer.asUint8List();
  }

  static List<double> decode(Uint8List bytes) {
    final byteData = ByteData.sublistView(bytes);
    final length = bytes.lengthInBytes ~/ 4;
    final result = List<double>.filled(length, 0);
    for (var i = 0; i < length; i++) {
      result[i] = byteData.getFloat32(i * 4, Endian.host);
    }
    return result;
  }
}
