import 'dart:io';
import 'package:flutter/material.dart';

import '../models/diagnosis_result.dart';
import '../services/classifier_service.dart';

enum DiagnosisState { idle, loading, success, error }

/// Central state holder for the diagnosis workflow.
class DiagnosisProvider extends ChangeNotifier {
  final ClassifierService _classifier = ClassifierService();

  DiagnosisState _state = DiagnosisState.idle;
  List<DiagnosisResult> _results = [];
  String _errorMessage = '';
  File? _selectedImage;

  DiagnosisState get state => _state;
  List<DiagnosisResult> get results => _results;
  String get errorMessage => _errorMessage;
  File? get selectedImage => _selectedImage;

  bool get hasResults => _results.isNotEmpty;
  DiagnosisResult? get topResult => _results.isNotEmpty ? _results.first : null;

  /// Initialize the classifier — call from main or app startup.
  Future<void> initClassifier() async {
    try {
      await _classifier.loadModel();
    } on ClassifierException catch (e) {
      _setError(e.message);
    }
  }

  /// Runs the full pipeline: set image → classify → update state.
  Future<void> diagnose(File imageFile) async {
    _selectedImage = imageFile;
    _setState(DiagnosisState.loading);

    try {
      if (!_classifier.isLoaded) {
        await _classifier.loadModel();
      }

      final results = await _classifier.classify(imageFile);

      if (results.isEmpty) {
        _setError(
            'No disease detected above the confidence threshold. Try a clearer photo.');
        return;
      }

      _results = results;
      _setState(DiagnosisState.success);
    } on ClassifierException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('An unexpected error occurred: $e');
    }
  }

  void reset() {
    _results = [];
    _selectedImage = null;
    _errorMessage = '';
    _setState(DiagnosisState.idle);
  }

  void _setState(DiagnosisState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _setState(DiagnosisState.error);
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }
}