import 'dart:convert';

import 'database_schema.dart';

/// Thrown when a write violates a foreign key, uniqueness, or CHECK constraint.
class ReferentialIntegrityException implements Exception {
  const ReferentialIntegrityException(this.message);
  final String message;

  @override
  String toString() => 'ReferentialIntegrityException: $message';
}

/// Offline-first relational store mirroring the SQLite schema in [DatabaseSchema].
/// Enforces foreign keys, uniqueness, CHECK constraints, migrations, and snapshot persistence.
class LocalDatabase {
  LocalDatabase();

  int _schemaVersion = 0;
  int get schemaVersion => _schemaVersion;

  final Map<String, Map<String, dynamic>> users = {};
  final Map<String, Map<String, dynamic>> vehicles = {};
  final Map<String, Map<String, dynamic>> listings = {};
  final Map<String, Map<String, dynamic>> fitment = {};
  final Map<String, Map<String, dynamic>> photos = {};
  final Map<String, Map<String, dynamic>> pickupRequests = {};
  final Map<String, Map<String, dynamic>> reviews = {};

  /// Runs versioned migrations up to [targetVersion].
  List<String> migrate({int targetVersion = DatabaseSchema.currentVersion}) {
    final statements =
        DatabaseSchema.migrationsForRange(_schemaVersion, targetVersion);
    if (targetVersion > _schemaVersion) {
      _schemaVersion = targetVersion;
    }
    return statements;
  }

  void insertUser(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final role = row['role'] as String;
    if (!const {'buyer', 'seller', 'both'}.contains(role)) {
      throw ReferentialIntegrityException('Invalid user role: $role');
    }
    users[id] = Map<String, dynamic>.from(row);
  }

  void insertVehicle(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final type = row['type'] as String;
    final yearStart = row['year_start'] as int;
    final yearEnd = row['year_end'] as int;
    if (!const {'car', 'bike'}.contains(type)) {
      throw ReferentialIntegrityException('Invalid vehicle type: $type');
    }
    if (yearStart < 1980 || yearEnd < yearStart || yearEnd > 2030) {
      throw const ReferentialIntegrityException('Invalid vehicle year range');
    }
    vehicles[id] = Map<String, dynamic>.from(row);
  }

  void insertListing(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final sellerId = row['seller_id'] as String;
    final price = row['price_inr'] as num;
    if (!users.containsKey(sellerId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: seller_id "$sellerId" not found in users',
      );
    }
    if (price <= 0) {
      throw const ReferentialIntegrityException(
        'CHECK failed: price_inr must be > 0',
      );
    }
    listings[id] = Map<String, dynamic>.from(row);
  }

  void insertFitment(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final listingId = row['listing_id'] as String;
    final vehicleId = row['vehicle_id'] as String;
    if (!listings.containsKey(listingId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: listing_id "$listingId" not found in listings',
      );
    }
    if (!vehicles.containsKey(vehicleId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: vehicle_id "$vehicleId" not found in vehicles',
      );
    }
    final duplicate = fitment.values.any(
      (f) => f['listing_id'] == listingId && f['vehicle_id'] == vehicleId,
    );
    if (duplicate) {
      throw const ReferentialIntegrityException(
        'UNIQUE failed: (listing_id, vehicle_id) already exists',
      );
    }
    fitment[id] = Map<String, dynamic>.from(row);
  }

  void insertPhoto(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final listingId = row['listing_id'] as String;
    if (!listings.containsKey(listingId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: listing_id "$listingId" not found in listings',
      );
    }
    photos[id] = Map<String, dynamic>.from(row);
  }

  void insertPickupRequest(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final listingId = row['listing_id'] as String;
    final buyerId = row['buyer_id'] as String;
    final sellerId = row['seller_id'] as String;
    if (!listings.containsKey(listingId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: listing_id "$listingId" not found in listings',
      );
    }
    if (!users.containsKey(buyerId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: buyer_id "$buyerId" not found in users',
      );
    }
    if (!users.containsKey(sellerId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: seller_id "$sellerId" not found in users',
      );
    }
    if (buyerId == sellerId) {
      throw const ReferentialIntegrityException(
        'CHECK failed: buyer_id must differ from seller_id',
      );
    }
    pickupRequests[id] = Map<String, dynamic>.from(row);
  }

  void insertReview(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final pickupId = row['pickup_request_id'] as String;
    final reviewerId = row['reviewer_id'] as String;
    final sellerId = row['seller_id'] as String;
    final rating = row['rating'] as int;
    if (!pickupRequests.containsKey(pickupId)) {
      throw ReferentialIntegrityException(
        'FOREIGN KEY failed: pickup_request_id "$pickupId" not found',
      );
    }
    if (!users.containsKey(reviewerId) || !users.containsKey(sellerId)) {
      throw const ReferentialIntegrityException(
        'FOREIGN KEY failed: reviewer_id or seller_id not found in users',
      );
    }
    if (rating < 1 || rating > 5) {
      throw const ReferentialIntegrityException(
        'CHECK failed: rating must be between 1 and 5',
      );
    }
    final duplicate =
        reviews.values.any((r) => r['pickup_request_id'] == pickupId);
    if (duplicate) {
      throw const ReferentialIntegrityException(
        'UNIQUE failed: review already exists for this pickup_request_id',
      );
    }
    reviews[id] = Map<String, dynamic>.from(row);
  }

  /// Deletes a listing and cascades to dependent fitment and photo rows.
  /// Throws if referenced by a pickup request (`ON DELETE RESTRICT`).
  void deleteListing(String listingId) {
    final hasPickup =
        pickupRequests.values.any((p) => p['listing_id'] == listingId);
    if (hasPickup) {
      throw const ReferentialIntegrityException(
        'FOREIGN KEY RESTRICT: cannot delete listing with pickup requests',
      );
    }
    listings.remove(listingId);
    fitment.removeWhere((_, f) => f['listing_id'] == listingId);
    photos.removeWhere((_, p) => p['listing_id'] == listingId);
  }

  /// Serializes full database state to JSON string for persistence verification.
  String exportSnapshot() {
    return jsonEncode({
      'schema_version': _schemaVersion,
      'users': users,
      'vehicles': vehicles,
      'listings': listings,
      'fitment': fitment,
      'photos': photos,
      'pickup_requests': pickupRequests,
      'reviews': reviews,
    });
  }

  /// Restores a [LocalDatabase] instance from a JSON snapshot.
  static LocalDatabase fromSnapshot(String jsonString) {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final db = LocalDatabase();
    db._schemaVersion = decoded['schema_version'] as int;

    void loadTable(
      String key,
      Map<String, Map<String, dynamic>> target,
    ) {
      final raw = decoded[key] as Map<String, dynamic>? ?? {};
      for (final entry in raw.entries) {
        target[entry.key] = Map<String, dynamic>.from(entry.value as Map);
      }
    }

    loadTable('users', db.users);
    loadTable('vehicles', db.vehicles);
    loadTable('listings', db.listings);
    loadTable('fitment', db.fitment);
    loadTable('photos', db.photos);
    loadTable('pickup_requests', db.pickupRequests);
    loadTable('reviews', db.reviews);
    return db;
  }
}
