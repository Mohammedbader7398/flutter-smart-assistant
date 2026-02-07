import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class EmotionResult {
  final String label;
  final double confidence;
  final List<MapEntry<String, double>> top3;

  EmotionResult({
    required this.label,
    required this.confidence,
    required this.top3,
  });
}

class EmotionService {
  static final EmotionService instance = EmotionService._();
  EmotionService._();

  Interpreter? _interpreter;
  List<String> _labels = [];

  static const int imgSize = 96;

  Future<void> init() async {
    if (_interpreter != null) return;

    _interpreter = await Interpreter.fromAsset('assets/models/emotion_model.tflite');

    final labelsStr = await rootBundle.loadString('assets/models/class_names.txt');
    _labels = labelsStr
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<EmotionResult> predictFromBytes(Uint8List bytes) async {
    await init();

    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception('Cannot decode image');
    }

    final resized = img.copyResize(
      decoded,
      width: imgSize,
      height: imgSize,
      interpolation: img.Interpolation.average,
    );

    /// ✅ (1, 96, 96, 3) float32 (0..255) نفس تدريبك
    final input = List.generate(
      1,
      (_) => List.generate(
        imgSize,
        (y) => List.generate(
          imgSize,
          (x) {
            final p = resized.getPixel(x, y); // Pixel/Color in image v4+
            return [
              p.r.toDouble(),
              p.g.toDouble(),
              p.b.toDouble(),
            ];
          },
        ),
      ),
    );

    /// ✅ output شكلها الصحيح: [1][numLabels]
    final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    _interpreter!.run(input, output);

    final probs = List<double>.from(output[0]);
    final idxs = List<int>.generate(probs.length, (i) => i)
      ..sort((a, b) => probs[b].compareTo(probs[a]));

    final top3 = idxs.take(3).map((i) => MapEntry(_labels[i], probs[i])).toList();
    final best = top3.first;

    return EmotionResult(
      label: best.key,
      confidence: best.value,
      top3: top3,
    );
  }
}
