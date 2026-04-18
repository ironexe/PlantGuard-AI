import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../core/constants.dart';
import '../models/diagnosis_result.dart';

/// Handles all TFLite model operations: loading, preprocessing, and inference.
class ClassifierService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  /// Loads the TFLite model and labels from assets.
  /// Call this once during app initialization.
  Future<void> loadModel() async {
    try {
      // TODO: If you rename your model file, update AppConstants.modelPath
      _interpreter = await Interpreter.fromAsset(AppConstants.modelPath);
      await _loadLabels();
      _isLoaded = true;
      print('[ClassifierService] Model loaded successfully.');
    } on FileSystemException catch (e) {
      throw ClassifierException(
          'Model file not found. Ensure "${AppConstants.modelPath}" exists in assets.\n$e');
    } catch (e) {
      throw ClassifierException('Failed to load TFLite model: $e');
    }
  }

  Future<void> _loadLabels() async {
    try {
      final rawLabels = await rootBundle.loadString(AppConstants.labelsPath);
      _labels = rawLabels
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      print('[ClassifierService] Loaded ${_labels.length} labels.');
    } catch (e) {
      throw ClassifierException(
          'Failed to load labels file: "${AppConstants.labelsPath}"\n$e');
    }
  }

  /// Runs inference on a [File] image.
  /// Returns the top [AppConstants.numResults] results sorted by confidence.
  Future<List<DiagnosisResult>> classify(File imageFile) async {
    if (!_isLoaded || _interpreter == null) {
      throw ClassifierException('Model is not loaded. Call loadModel() first.');
    }

    try {
      // --- 1. Preprocess Image ---
      final imageBytes = await imageFile.readAsBytes();
      final decodedImage = img.decodeImage(imageBytes);
      if (decodedImage == null) {
        throw ClassifierException('Could not decode the selected image.');
      }

      final resized = img.copyResize(
        decodedImage,
        width: AppConstants.inputImageSize,
        height: AppConstants.inputImageSize,
      );

      // Raw pixel values [0, 255] for uint8 models
final input = _imageToUint8List(resized);

// --- 2. Prepare Output Buffer ---
final outputShape = _interpreter!.getOutputTensor(0).shape;
final outputSize = outputShape.reduce((a, b) => a * b);

// Detect output type from the tensor and create matching buffer
final outputType = _interpreter!.getOutputTensor(0).type;
final outputBuffer = (outputType.toString().contains('uint8') || 
                      outputType.toString().contains('int'))
    ? List.filled(outputSize, 0).reshape(outputShape)      // int buffer
    : List.filled(outputSize, 0.0).reshape(outputShape);   // double buffer
    
    
    
    // --- 3. Run Inference ---
_interpreter!.run(
  input.reshape([1, AppConstants.inputImageSize, AppConstants.inputImageSize, 3]),
  outputBuffer,
);

      // --- 4. Parse Results ---
// Normalize scores: uint8 models output 0-255, float models output 0.0-1.0
final rawScores = List<num>.from(outputBuffer[0]);
final scores = rawScores.map((s) => s is int ? s / 255.0 : s.toDouble()).toList();
      return _buildResults(scores);
    } catch (e) {
      if (e is ClassifierException) rethrow;
      throw ClassifierException('Inference failed: $e');
    }
  }

  /// Converts a decoded image to a normalized Float32List.
/// Converts a decoded image to a Uint8List (raw 0-255 values).
Uint8List _imageToUint8List(img.Image image) {
  final buffer = Uint8List(
      AppConstants.inputImageSize * AppConstants.inputImageSize * 3);
  int pixelIndex = 0;

  for (int y = 0; y < AppConstants.inputImageSize; y++) {
    for (int x = 0; x < AppConstants.inputImageSize; x++) {
      final pixel = image.getPixel(x, y);
      buffer[pixelIndex++] = pixel.r.toInt();
      buffer[pixelIndex++] = pixel.g.toInt();
      buffer[pixelIndex++] = pixel.b.toInt();
    }
  }
  return buffer;
}
  List<DiagnosisResult> _buildResults(List<double> scores) {
    // Map scores to (index, confidence) pairs and sort descending
    final indexed = scores.asMap().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return indexed
        .take(AppConstants.numResults)
        .where((e) => e.value >= AppConstants.confidenceThreshold)
        .map((e) {
      final label = e.key < _labels.length ? _labels[e.key] : 'Unknown';
      final isHealthy = label.toLowerCase().contains('healthy');
      final treatment = AppConstants.treatmentRecommendations[label] ??
          AppConstants.treatmentRecommendations['default']!;

      return DiagnosisResult(
        diseaseName: label,
        confidence: e.value,
        treatmentRecommendation: treatment,
        isHealthy: isHealthy,
      );
    }).toList();
  }

  void dispose() {
    _interpreter?.close();
    _isLoaded = false;
  }
}

/// Custom exception for classifier-specific errors.
class ClassifierException implements Exception {
  final String message;
  const ClassifierException(this.message);

  @override
  String toString() => 'ClassifierException: $message';
}