import 'package:cloud_firestore/cloud_firestore.dart';

class ScanHistory {
  final String? id;
  final String diseaseName;
  final double confidence;
  final String treatment;
  final String? imagePath;   // local path
  final String? imageUrl;    // Firebase Storage URL
  final DateTime scannedAt;

  const ScanHistory({
    this.id,
    required this.diseaseName,
    required this.confidence,
    required this.treatment,
    this.imagePath,
    this.imageUrl,
    required this.scannedAt,
  });

  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  Map<String, dynamic> toMap({String? imageUrl}) => {
    'diseaseName': diseaseName,
    'confidence': confidence,
    'treatment': treatment,
    'imageUrl': imageUrl ?? this.imageUrl,
    'scannedAt': Timestamp.fromDate(scannedAt),
  };

  factory ScanHistory.fromMap(String id, Map<String, dynamic> map) {
    return ScanHistory(
      id: id,
      diseaseName: map['diseaseName'] ?? '',
      confidence: (map['confidence'] ?? 0).toDouble(),
      treatment: map['treatment'] ?? '',
      imageUrl: map['imageUrl'],
      scannedAt: (map['scannedAt'] as Timestamp).toDate(),
    );
  }
}