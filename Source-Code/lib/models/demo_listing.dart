/// Domain model for a SpareSwap marketplace listing item.
class DemoListing {
  const DemoListing({
    required this.id,
    required this.partNumber,
    required this.title,
    required this.category,
    required this.vehicleType,
    required this.vehicleFitment,
    required this.condition,
    required this.priceInr,
    required this.locality,
    required this.sellerRating,
    required this.reviewCount,
    required this.listedAt,
    this.isSold = false,
    this.isFictional = true,
  });

  final String id;
  final String partNumber;
  final String title;
  final String category; // Brakes, Engine, Electrical, Body, Tyres
  final String vehicleType; // 'car' or 'bike'
  final String vehicleFitment;
  final String condition; // likeNew, good, fair, forParts
  final num priceInr;
  final String locality;
  final double sellerRating;
  final int reviewCount;
  final DateTime listedAt;
  final bool isSold;
  final bool isFictional;
}
