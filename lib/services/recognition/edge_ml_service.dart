import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../models/produce_scan_result.dart';

class EdgeMlService {
  static const String _modelPath = 'assets/models/produce_model.tflite';
  static const String _labelsPath = 'assets/models/labels.txt';
  static const int _inputSize = 224;
  static const int _classCount = 20;

  static const Map<String, String> _categories = {
    'Apple': 'Fruit',
    'Avocado': 'Fruit',
    'Banana': 'Fruit',
    'Carrots': 'Vegetable',
    'Cucumber': 'Vegetable',
    'Kiwi': 'Fruit',
    'Lemon': 'Fruit',
    'Lime': 'Fruit',
    'Mango': 'Fruit',
    'Melon': 'Fruit',
    'Mushroom': 'Vegetable',
    'Onion': 'Vegetable',
    'Orange': 'Fruit',
    'Peach': 'Fruit',
    'Pear': 'Fruit',
    'Pepper': 'Vegetable',
    'Potato': 'Vegetable',
    'Plum': 'Fruit',
    'Red-Grapefruit': 'Fruit',
    'Tomato': 'Vegetable',
  };

  Interpreter? _interpreter;
  List<String> _labels = [];
  Future<void>? _initFuture;

  Future<void> initialize() => _initFuture ??= _doInitialize();

  Future<void> _doInitialize() async {
    try {
      final interpreter = await Interpreter.fromAsset(_modelPath);
      final rawLabels = await rootBundle.loadString(_labelsPath);
      final labels = rawLabels
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      final input = interpreter.getInputTensor(0);
      final output = interpreter.getOutputTensor(0);

      if (input.type != TensorType.float32 ||
          input.shape.length != 4 ||
          input.shape[1] != _inputSize ||
          input.shape[2] != _inputSize ||
          input.shape[3] != 3) {
        interpreter.close();
        throw StateError('Unexpected produce model input tensor: ${input.shape}, ${input.type}');
      }

      if (output.type != TensorType.float32 ||
          output.shape.length != 2 ||
          output.shape.last != _classCount ||
          labels.length != _classCount) {
        interpreter.close();
        throw StateError(
          'Produce model output and label map must both contain $_classCount float32 classes.',
        );
      }

      _interpreter = interpreter;
      _labels = labels;
      debugPrint('EdgeMlService initialized with ${labels.length} produce labels.');
    } catch (error) {
      _initFuture = null;
      debugPrint('EdgeMlService initialization failed: $error');
      rethrow;
    }
  }

  Future<ProduceScanResult> classifyProduceImage(
    Uint8List rawImageBytes, {
    double confidenceThreshold = 0.75,
  }) async {
    await initialize();

    final interpreter = _interpreter!;
    final input = await preprocessImageForModel(rawImageBytes, _inputSize);
    final output = [List<double>.filled(_classCount, 0.0)];

    interpreter.run(input, output);

    // tflite_flutter replaces output[0] with a new list instead of filling
    // the one passed in, so read the scores back from `output` after run().
    final probabilities = [
      for (final value in output.first) (value as num).toDouble(),
    ];

    final rankedIndices = List<int>.generate(_classCount, (index) => index)
      ..sort((a, b) => probabilities[b].compareTo(probabilities[a]));

    final topIndex = rankedIndices.first;
    final itemName = _labels[topIndex];
    final confidence = probabilities[topIndex];
    final alternatives = rankedIndices
        .skip(1)
        .take(2)
        .map((index) => _labels[index])
        .toList();

    return ProduceScanResult(
      itemName: itemName,
      category: _categories[itemName] ?? 'Produce',
      confidence: double.parse(confidence.toStringAsFixed(4)),
      source: ScanSource.edgeMl,
      ripeness: null,
      estDaysUntilSpoil: null,
      alternatives: alternatives,
      needsReview: confidence < confidenceThreshold,
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _labels = [];
    _initFuture = null;
  }
}

Future<List<List<List<List<double>>>>> preprocessImageForModel(
  Uint8List rawBytes,
  int targetSize,
) {
  return Isolate.run(
    () => _preprocessImageInIsolate(rawBytes, targetSize),
  );
}

List<List<List<List<double>>>> _preprocessImageInIsolate(
  Uint8List rawBytes,
  int targetSize,
) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    throw const FormatException('Could not decode the selected produce image.');
  }

  final resized = img.copyResize(
    decoded,
    width: targetSize,
    height: targetSize,
    interpolation: img.Interpolation.linear,
  );

  return [
    List.generate(
      targetSize,
      (y) => List.generate(targetSize, (x) {
        final pixel = resized.getPixel(x, y);
        return <double>[
          (pixel.r.toDouble() / 127.5) - 1.0,
          (pixel.g.toDouble() / 127.5) - 1.0,
          (pixel.b.toDouble() / 127.5) - 1.0,
        ];
      }),
    ),
  ];
}
