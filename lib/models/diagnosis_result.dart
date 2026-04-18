/// Immutable model representing a single inference result from the classifier.
class DiagnosisResult {
  final String diseaseName;
  final double confidence;
  final String treatmentRecommendation;
  final bool isHealthy;

  const DiagnosisResult({
    required this.diseaseName,
    required this.confidence,
    required this.treatmentRecommendation,
    this.isHealthy = false,
  });

  /// Confidence as a 0–100 percentage string, e.g. "92.3%"
  String get confidencePercent =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  /// Severity level based on confidence + disease type
  DiagnosisSeverity get severity {
    if (isHealthy) return DiagnosisSeverity.none;
    if (confidence >= 0.85) return DiagnosisSeverity.high;
    if (confidence >= 0.60) return DiagnosisSeverity.medium;
    return DiagnosisSeverity.low;
  }

  @override
  String toString() =>
      'DiagnosisResult(disease: $diseaseName, confidence: $confidencePercent)';
}

enum DiagnosisSeverity { none, low, medium, high }