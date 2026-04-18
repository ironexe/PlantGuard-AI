class AppConstants {
  // TODO: Replace with your actual model filename if different
  static const String modelPath = 'assets/models/plant_disease_model.tflite';
  static const String labelsPath = 'assets/models/labels.txt';

  static const int inputImageSize = 224; // Standard MobileNet input size
  static const int numResults = 3;       // Top-N results to return
  static const double confidenceThreshold = 0.4; // Minimum confidence to show result

  // Treatment recommendations map
  // TODO: Expand this map with real treatments for your model's disease labels
  static const Map<String, String> treatmentRecommendations = {
    'Healthy': 'Your plant looks healthy! Continue regular watering and ensure adequate sunlight.',
    'Bacterial Blight': 'Remove infected leaves immediately. Apply copper-based bactericide. Avoid overhead watering.',
    'Leaf Rust': 'Apply fungicide containing tebuconazole. Improve air circulation around plants.',
    'Powdery Mildew': 'Apply neem oil or potassium bicarbonate spray. Reduce humidity and increase airflow.',
    'Early Blight': 'Remove affected foliage. Apply chlorothalonil-based fungicide every 7-10 days.',
    'Late Blight': 'Destroy infected plants. Apply mancozeb fungicide preventatively in humid conditions.',
    // Add more disease → treatment mappings here
    'default': 'Consult a local agronomist for a precise treatment plan for this condition.',
  };
}