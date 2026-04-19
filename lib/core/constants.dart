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
  'Tomato_healthy':
      'Your tomato plant looks healthy! Maintain regular watering, ensure good airflow between plants, and monitor weekly for early signs of disease.',

  'Tomato_Bacterial_spot':
      'Remove and destroy infected leaves immediately. Apply copper-based bactericide (copper hydroxide) every 7–10 days. Avoid overhead irrigation and working with plants when wet. Rotate crops next season.',

  'Tomato_Early_blight':
      'Remove lower infected leaves and destroy them. Apply chlorothalonil or mancozeb fungicide every 7–10 days. Mulch around the base to prevent soil splash. Ensure adequate plant spacing for airflow.',

  'Tomato_Late_blight':
      'Act immediately — Late blight spreads rapidly. Remove and bag all infected plant material. Apply mancozeb or cymoxanil+mancozeb fungicide. In severe cases, remove the entire plant to protect neighbors.',

  'Tomato_Leaf_Mold':
      'Improve greenhouse ventilation and reduce humidity below 85%. Apply fungicides containing chlorothalonil or copper. Remove infected leaves. Avoid wetting foliage during watering.',

  'Tomato_Septoria_leaf_spot':
      'Remove infected lower leaves immediately. Apply fungicides with chlorothalonil, mancozeb, or copper every 7–14 days. Avoid overhead watering. Rotate tomato crops yearly.',

  'Tomato_Spider_mites_Two_spotted_spider_mite':
      'Spider mites thrive in hot, dry conditions. Spray plants with strong water jets to dislodge mites. Apply insecticidal soap, neem oil, or miticide (abamectin). Increase humidity around plants. Introduce predatory mites if available.',

  'Tomato__Target_Spot':
      'Remove infected leaves and improve air circulation. Apply fungicides containing chlorothalonil or azoxystrobin. Avoid excessive nitrogen fertilization which promotes lush growth susceptible to infection.',

  'Tomato__Tomato_mosaic_virus':
      'No cure exists for mosaic virus. Remove and destroy infected plants immediately to prevent spread. Disinfect tools with bleach solution (10%). Control aphids which spread the virus. Plant resistant varieties next season.',

  'Tomato__Tomato_YellowLeaf__Curl_Virus':
      'No cure exists for Yellow Leaf Curl Virus. Remove infected plants to prevent spread. Control whiteflies (the virus vector) using yellow sticky traps and imidacloprid insecticide. Use reflective mulch to repel whiteflies. Plant virus-resistant tomato varieties.',

  'default':
      'Consult a local agronomist for a precise diagnosis and treatment plan. Document the symptoms with multiple photos for expert review.',
};

}