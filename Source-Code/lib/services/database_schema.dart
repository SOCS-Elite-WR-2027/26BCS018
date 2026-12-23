/// SQLite schema definitions and versioned migrations for SpareSwap.
///
/// Tables covered:
/// - `users`
/// - `vehicles`
/// - `listings`
/// - `fitment`
/// - `photos`
/// - `pickup_requests`
/// - `reviews`
class DatabaseSchema {
  DatabaseSchema._();

  static const int currentVersion = 2;

  static const String enableForeignKeysSql = 'PRAGMA foreign_keys = ON;';

  static const List<String> tableNames = [
    'users',
    'vehicles',
    'listings',
    'fitment',
    'photos',
    'pickup_requests',
    'reviews',
  ];

  /// Version 1: Core relational schema with foreign keys and CHECK constraints.
  static const List<String> migrationV1 = [
    enableForeignKeysSql,
    '''
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT,
  locality TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('buyer', 'seller', 'both')),
  created_at TEXT NOT NULL
);
''',
    '''
CREATE TABLE IF NOT EXISTS vehicles (
  id TEXT PRIMARY KEY,
  type TEXT NOT NULL CHECK (type IN ('car', 'bike')),
  make TEXT NOT NULL,
  model TEXT NOT NULL,
  year_start INTEGER NOT NULL CHECK (year_start >= 1980),
  year_end INTEGER NOT NULL CHECK (year_end >= year_start AND year_end <= 2030)
);
''',
    '''
CREATE TABLE IF NOT EXISTS listings (
  id TEXT PRIMARY KEY,
  seller_id TEXT NOT NULL,
  part_number TEXT NOT NULL,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('likeNew', 'good', 'fair', 'forParts')),
  price_inr REAL NOT NULL CHECK (price_inr > 0),
  locality TEXT NOT NULL,
  known_defects TEXT DEFAULT '',
  availability TEXT NOT NULL CHECK (availability IN ('available', 'reserved', 'sold')),
  is_draft INTEGER NOT NULL DEFAULT 0 CHECK (is_draft IN (0, 1)),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (seller_id) REFERENCES users (id) ON DELETE RESTRICT
);
''',
    '''
CREATE TABLE IF NOT EXISTS fitment (
  id TEXT PRIMARY KEY,
  listing_id TEXT NOT NULL,
  vehicle_id TEXT NOT NULL,
  fitment_note TEXT DEFAULT '',
  UNIQUE (listing_id, vehicle_id),
  FOREIGN KEY (listing_id) REFERENCES listings (id) ON DELETE CASCADE,
  FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE RESTRICT
);
''',
    '''
CREATE TABLE IF NOT EXISTS photos (
  id TEXT PRIMARY KEY,
  listing_id TEXT NOT NULL,
  path TEXT NOT NULL,
  caption TEXT DEFAULT '',
  FOREIGN KEY (listing_id) REFERENCES listings (id) ON DELETE CASCADE
);
''',
    '''
CREATE TABLE IF NOT EXISTS pickup_requests (
  id TEXT PRIMARY KEY,
  listing_id TEXT NOT NULL,
  buyer_id TEXT NOT NULL,
  seller_id TEXT NOT NULL,
  preferred_date TEXT NOT NULL,
  time_window TEXT NOT NULL,
  pickup_area TEXT NOT NULL,
  note TEXT DEFAULT '',
  status TEXT NOT NULL CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled', 'declined')),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  CHECK (buyer_id != seller_id),
  FOREIGN KEY (listing_id) REFERENCES listings (id) ON DELETE RESTRICT,
  FOREIGN KEY (buyer_id) REFERENCES users (id) ON DELETE RESTRICT,
  FOREIGN KEY (seller_id) REFERENCES users (id) ON DELETE RESTRICT
);
''',
    '''
CREATE TABLE IF NOT EXISTS reviews (
  id TEXT PRIMARY KEY,
  pickup_request_id TEXT NOT NULL UNIQUE,
  reviewer_id TEXT NOT NULL,
  seller_id TEXT NOT NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT DEFAULT '',
  created_at TEXT NOT NULL,
  FOREIGN KEY (pickup_request_id) REFERENCES pickup_requests (id) ON DELETE RESTRICT,
  FOREIGN KEY (reviewer_id) REFERENCES users (id) ON DELETE RESTRICT,
  FOREIGN KEY (seller_id) REFERENCES users (id) ON DELETE RESTRICT
);
''',
  ];

  /// Version 2: Adds photo sort ordering and query indexes.
  static const List<String> migrationV2 = [
    'ALTER TABLE photos ADD COLUMN sort_order INTEGER NOT NULL DEFAULT 0;',
    'CREATE INDEX IF NOT EXISTS idx_listings_seller ON listings (seller_id);',
    'CREATE INDEX IF NOT EXISTS idx_listings_part_no ON listings (part_number);',
    'CREATE INDEX IF NOT EXISTS idx_fitment_vehicle ON fitment (vehicle_id);',
    'CREATE INDEX IF NOT EXISTS idx_pickup_listing ON pickup_requests (listing_id);',
    'CREATE INDEX IF NOT EXISTS idx_reviews_seller ON reviews (seller_id);',
  ];

  /// Returns ordered SQL statements needed to migrate from [fromVersion] to [toVersion].
  static List<String> migrationsForRange(int fromVersion, int toVersion) {
    final sql = <String>[];
    if (fromVersion < 1 && toVersion >= 1) {
      sql.addAll(migrationV1);
    }
    if (fromVersion < 2 && toVersion >= 2) {
      sql.addAll(migrationV2);
    }
    return sql;
  }
}
