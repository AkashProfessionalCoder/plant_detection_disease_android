/// Data model for plant disease detection API response
class PlantDiseaseResponse {
  /// The detected plant name (e.g., "Potato")
  final String plant;

  /// The detected disease name (e.g., "Early blight")
  final String disease;

  /// Confidence score as a decimal (0-1)
  final double confidence;

  /// Whether the detection is confident (based on threshold)
  final bool isConfident;

  /// Treatment advice or recommendations
  final String advice;

  PlantDiseaseResponse({
    required this.plant,
    required this.disease,
    required this.confidence,
    required this.isConfident,
    required this.advice,
  });

  /// Factory constructor to create PlantDiseaseResponse from JSON
  factory PlantDiseaseResponse.fromJson(Map<String, dynamic> json) {
    // Extract detection object
    final detection = json['detection'] as Map<String, dynamic>? ?? {};

    // Extract advice - handle both nested object and fallback
    final adviceObj = json['advice'] as Map<String, dynamic>? ?? {};
    String adviceText = '';

    if (adviceObj['success'] == true && adviceObj['advice'] != null) {
      adviceText = adviceObj['advice'] as String;
    } else if (adviceObj['fallback_advice'] != null) {
      adviceText = adviceObj['fallback_advice'] as String;
    } else {
      adviceText = 'No advice available. Please consult a plant specialist.';
    }

    return PlantDiseaseResponse(
      plant: detection['plant'] as String? ?? 'Unknown',
      disease: detection['disease'] as String? ?? 'Unknown',
      confidence: (detection['confidence'] as num?)?.toDouble() ?? 0.0,
      isConfident: detection['is_confident'] as bool? ?? false,
      advice: adviceText,
    );
  }

  /// Convert confidence to percentage string
  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  /// Get disease class in format "Plant - Disease"
  String get diseaseClass => '$plant - $disease';

  /// Get healthy status as readable string
  String get healthyStatus => disease.toLowerCase() == 'healthy' ? 'Yes' : 'No';
}
