# MediaPipe Tasks (reflection-based model loading)
-keep class com.google.mediapipe.** { *; }
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.mediapipe.**

# ML Kit text recognition
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Flutter / plugin generated embedding classes
-keep class io.flutter.embedding.** { *; }

# sqflite
-keep class io.flutter.plugins.sqflite.** { *; }
