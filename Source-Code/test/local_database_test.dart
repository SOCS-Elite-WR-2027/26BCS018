import 'package:flutter_test/flutter_test.dart';
import 'package:spareswap/services/database_schema.dart';
import 'package:spareswap/services/local_database.dart';

void main() {
  test('DatabaseSchema defines all 7 tables and migrations v1->v2', () {
    final statements = DatabaseSchema.migrationsForRange(0, 2);
    expect(statements.first, DatabaseSchema.enableForeignKeysSql);

    final joined = statements.join('\n');
    for (final table in DatabaseSchema.tableNames) {
      expect(joined, contains('CREATE TABLE IF NOT EXISTS $table'));
    }
    expect(joined, contains('ALTER TABLE photos ADD COLUMN sort_order'));
  });

  test('LocalDatabase enforces referential integrity and persists snapshots',
      () {
    final db = LocalDatabase();
    expect(db.schemaVersion, 0);
    db.migrate();
    expect(db.schemaVersion, DatabaseSchema.currentVersion);

    db.insertUser({
      'id': 'u-seller',
      'name': 'Arun Motors',
      'locality': 'Peelamedu',
      'role': 'seller',
      'created_at': '2026-12-23T10:00:00Z',
    });
    db.insertUser({
      'id': 'u-buyer',
      'name': 'Karthik',
      'locality': 'RS Puram',
      'role': 'buyer',
      'created_at': '2026-12-23T10:05:00Z',
    });
    db.insertVehicle({
      'id': 'v-i20',
      'type': 'car',
      'make': 'Hyundai',
      'model': 'i20',
      'year_start': 2018,
      'year_end': 2023,
    });

    // Invalid seller FK should fail
    expect(
      () => db.insertListing({
        'id': 'l-bad',
        'seller_id': 'u-missing',
        'part_number': 'BAD-01',
        'title': 'Bad Listing',
        'category': 'Brakes',
        'condition': 'good',
        'price_inr': 500,
        'locality': 'Peelamedu',
        'availability': 'available',
        'created_at': '2026-12-23T10:10:00Z',
        'updated_at': '2026-12-23T10:10:00Z',
      }),
      throwsA(isA<ReferentialIntegrityException>()),
    );

    db.insertListing({
      'id': 'l-1',
      'seller_id': 'u-seller',
      'part_number': 'BRK-I20-104',
      'title': 'Front Brake Pad Set',
      'category': 'Brakes',
      'condition': 'likeNew',
      'price_inr': 1850,
      'locality': 'Peelamedu',
      'availability': 'available',
      'created_at': '2026-12-23T10:10:00Z',
      'updated_at': '2026-12-23T10:10:00Z',
    });

    db.insertFitment({
      'id': 'f-1',
      'listing_id': 'l-1',
      'vehicle_id': 'v-i20',
      'fitment_note': 'Direct OEM fit',
    });

    db.insertPhoto({
      'id': 'p-1',
      'listing_id': 'l-1',
      'path': 'photos/brake_pad.jpg',
      'caption': 'Front view',
      'sort_order': 0,
    });

    // Buyer == seller pickup should fail
    expect(
      () => db.insertPickupRequest({
        'id': 'pr-bad',
        'listing_id': 'l-1',
        'buyer_id': 'u-seller',
        'seller_id': 'u-seller',
        'preferred_date': '2026-12-24',
        'time_window': '10:00-12:00',
        'pickup_area': 'Peelamedu',
        'status': 'pending',
        'created_at': '2026-12-23T10:20:00Z',
        'updated_at': '2026-12-23T10:20:00Z',
      }),
      throwsA(isA<ReferentialIntegrityException>()),
    );

    db.insertPickupRequest({
      'id': 'pr-1',
      'listing_id': 'l-1',
      'buyer_id': 'u-buyer',
      'seller_id': 'u-seller',
      'preferred_date': '2026-12-24',
      'time_window': '10:00-12:00',
      'pickup_area': 'Peelamedu',
      'status': 'completed',
      'created_at': '2026-12-23T10:20:00Z',
      'updated_at': '2026-12-23T10:20:00Z',
    });

    // Cannot delete listing referenced by pickup request
    expect(
      () => db.deleteListing('l-1'),
      throwsA(isA<ReferentialIntegrityException>()),
    );

    db.insertReview({
      'id': 'r-1',
      'pickup_request_id': 'pr-1',
      'reviewer_id': 'u-buyer',
      'seller_id': 'u-seller',
      'rating': 5,
      'comment': 'Genuine part, smooth pickup.',
      'created_at': '2026-12-23T11:00:00Z',
    });

    // Duplicate review for same pickup request should fail
    expect(
      () => db.insertReview({
        'id': 'r-2',
        'pickup_request_id': 'pr-1',
        'reviewer_id': 'u-buyer',
        'seller_id': 'u-seller',
        'rating': 4,
        'comment': 'Duplicate',
        'created_at': '2026-12-23T11:05:00Z',
      }),
      throwsA(isA<ReferentialIntegrityException>()),
    );

    // Persistence round-trip check
    final snapshot = db.exportSnapshot();
    final restored = LocalDatabase.fromSnapshot(snapshot);
    expect(restored.schemaVersion, DatabaseSchema.currentVersion);
    expect(restored.users.length, 2);
    expect(restored.listings.length, 1);
    expect(restored.fitment.length, 1);
    expect(restored.photos.length, 1);
    expect(restored.pickupRequests.length, 1);
    expect(restored.reviews.length, 1);
  });
}
