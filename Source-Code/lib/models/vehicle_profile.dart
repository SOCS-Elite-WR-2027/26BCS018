/// Represents a user's saved car or bike profile.
/// Unknown optional fields remain null and are never guessed.
class VehicleProfile {
  const VehicleProfile({
    required this.id,
    required this.type,
    required this.make,
    required this.model,
    this.year,
    this.variant,
    this.engineDetails,
    this.trim,
  });

  final String id;
  final String type; // 'car' or 'bike'
  final String make;
  final String model;
  final int? year;
  final String? variant;
  final String? engineDetails;
  final String? trim;

  String get yearLabel => year != null ? '$year' : 'Unknown';
  String get variantLabel =>
      (variant != null && variant!.trim().isNotEmpty) ? variant! : 'Unknown';
  String get engineLabel =>
      (engineDetails != null && engineDetails!.trim().isNotEmpty)
          ? engineDetails!
          : 'Unknown';
  String get trimLabel =>
      (trim != null && trim!.trim().isNotEmpty) ? trim! : 'Unknown';
}
