/// Model representing a seller-created listing or draft.
class SellerListingDraft {
  const SellerListingDraft({
    required this.id,
    required this.title,
    required this.partNumber,
    required this.category,
    required this.vehicleType,
    required this.make,
    required this.model,
    required this.yearRange,
    required this.priceInr,
    required this.condition,
    required this.knownDefects,
    required this.availability,
    required this.locality,
    required this.photoLabels,
    required this.isDraft,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String partNumber;
  final String category;
  final String vehicleType; // 'car' or 'bike'
  final String make;
  final String model;
  final String yearRange;
  final num priceInr;
  final String condition; // likeNew, good, fair, forParts
  final String knownDefects;
  final String availability; // available, reserved, sold
  final String locality;
  final List<String> photoLabels;
  final bool isDraft;
  final DateTime updatedAt;

  String get fitmentSummary =>
      '$make $model • $yearRange • ${vehicleType == 'bike' ? 'Bike' : 'Car'}';

  SellerListingDraft copyWith({
    String? title,
    String? partNumber,
    String? category,
    String? vehicleType,
    String? make,
    String? model,
    String? yearRange,
    num? priceInr,
    String? condition,
    String? knownDefects,
    String? availability,
    String? locality,
    List<String>? photoLabels,
    bool? isDraft,
    DateTime? updatedAt,
  }) {
    return SellerListingDraft(
      id: id,
      title: title ?? this.title,
      partNumber: partNumber ?? this.partNumber,
      category: category ?? this.category,
      vehicleType: vehicleType ?? this.vehicleType,
      make: make ?? this.make,
      model: model ?? this.model,
      yearRange: yearRange ?? this.yearRange,
      priceInr: priceInr ?? this.priceInr,
      condition: condition ?? this.condition,
      knownDefects: knownDefects ?? this.knownDefects,
      availability: availability ?? this.availability,
      locality: locality ?? this.locality,
      photoLabels: photoLabels ?? this.photoLabels,
      isDraft: isDraft ?? this.isDraft,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
