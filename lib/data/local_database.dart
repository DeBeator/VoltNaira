import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../domain/energy_calculator.dart';
import '../models/energy_reading.dart';

/// Storage abstraction for persisted telemetry and daily energy summaries.
///
/// Simulated readings must never be persisted through customer telemetry storage.
abstract class TelemetryStorage {
  Future<void> insertReading(EnergyReading reading);
  Future<void> insertReadingsBatch(List<EnergyReading> readings);
  Future<List<EnergyReading>> loadRealReadings({int limit = 2000});
  Future<void> upsertDailySummary(EnergySummary summary);
  Future<void> upsertDailySummariesBatch(List<EnergySummary> summaries);
  Future<Map<String, EnergySummary>> loadDailySummaries();
  Future<void> clearAllTelemetry();
}

/// SQLite-backed implementation using `sqflite`.
class SqfliteTelemetryStorage implements TelemetryStorage {
  static const String _dbName = 'voltnaira_telemetry.db';
  static const int _dbVersion = 2;
  static const String _readingsTable = 'energy_readings';
  static const String _summariesTable = 'daily_summaries';
  static const String _legacyMigratedKey = 'manual_readings_migrated_v1';

  Database? _db;

  Future<Database> _getDb() async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    _db = await openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_readingsTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp TEXT NOT NULL,
            solar_watts REAL NOT NULL,
            load_watts REAL NOT NULL,
            battery_percent REAL NOT NULL,
            grid_status INTEGER NOT NULL,
            source TEXT NOT NULL,
            origin TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_readings_ts ON $_readingsTable (timestamp)',
        );
        await db.execute(
          'CREATE INDEX idx_readings_origin ON $_readingsTable (origin)',
        );
        await db.execute(
          'CREATE UNIQUE INDEX idx_readings_ts_origin ON $_readingsTable (timestamp, origin)',
        );
        await db.execute('''
          CREATE TABLE $_summariesTable (
            date_key TEXT PRIMARY KEY,
            solar_kwh REAL NOT NULL,
            load_kwh REAL NOT NULL,
            clean_served_kwh REAL NOT NULL,
            grid_used_kwh REAL NOT NULL,
            outage_hours REAL NOT NULL,
            measured_hours REAL NOT NULL,
            savings_vs_grid_ngn REAL NOT NULL,
            savings_vs_gen_ngn REAL NOT NULL,
            total_savings_ngn REAL NOT NULL,
            reading_count INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Deduplicate any pre-existing (timestamp, origin) rows before adding unique index.
          await db.execute('''
            DELETE FROM $_readingsTable
            WHERE id NOT IN (
              SELECT MIN(id)
              FROM $_readingsTable
              GROUP BY timestamp, origin
            )
          ''');
          await db.execute(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_readings_ts_origin ON $_readingsTable (timestamp, origin)',
          );
        }
      },
    );
    return _db!;
  }

  Map<String, dynamic> _readingToRow(EnergyReading r) {
    return {
      'timestamp': r.timestamp.toIso8601String(),
      'solar_watts': r.solarWatts,
      'load_watts': r.loadWatts,
      'battery_percent': r.batteryPercent,
      'grid_status': r.gridStatus ? 1 : 0,
      'source': r.source,
      'origin': r.origin.name,
    };
  }

  EnergyReading _rowToReading(Map<String, dynamic> row) {
    return EnergyReading(
      id: row['id'] as int?,
      timestamp: DateTime.parse(row['timestamp'] as String),
      solarWatts: (row['solar_watts'] as num).toDouble(),
      loadWatts: (row['load_watts'] as num).toDouble(),
      batteryPercent: (row['battery_percent'] as num).toDouble(),
      gridStatus: (row['grid_status'] as int) == 1,
      source: row['source'] as String,
      origin: DataOrigin.fromString(row['origin'] as String?),
    );
  }

  @override
  Future<void> insertReading(EnergyReading reading) async {
    // Defense-in-depth: never persist simulated readings into customer storage.
    if (reading.isSimulated) return;
    final db = await _getDb();
    await db.insert(
      _readingsTable,
      _readingToRow(reading),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<void> insertReadingsBatch(List<EnergyReading> readings) async {
    final persistable = readings.where((r) => !r.isSimulated).toList();
    if (persistable.isEmpty) return;
    final db = await _getDb();
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final r in persistable) {
        batch.insert(
          _readingsTable,
          _readingToRow(r),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<List<EnergyReading>> loadRealReadings({int limit = 2000}) async {
    final db = await _getDb();
    final rows = await db.query(
      _readingsTable,
      where: 'origin != ?',
      whereArgs: [DataOrigin.simulated.name],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.map(_rowToReading).toList().reversed.toList();
  }

  @override
  Future<void> upsertDailySummary(EnergySummary summary) async {
    final db = await _getDb();
    await db.insert(
      _summariesTable,
      summary.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> upsertDailySummariesBatch(List<EnergySummary> summaries) async {
    if (summaries.isEmpty) return;
    final db = await _getDb();
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final s in summaries) {
        batch.insert(
          _summariesTable,
          s.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<Map<String, EnergySummary>> loadDailySummaries() async {
    final db = await _getDb();
    final rows = await db.query(_summariesTable, orderBy: 'date_key ASC');
    final map = <String, EnergySummary>{};
    for (final row in rows) {
      final summary = EnergySummary.fromMap(row);
      map[summary.dateKey] = summary;
    }
    return map;
  }

  @override
  Future<void> clearAllTelemetry() async {
    final db = await _getDb();
    await db.transaction((txn) async {
      await txn.delete(_readingsTable);
      await txn.delete(_summariesTable);
    });
  }

  /// One-time migration for legacy `SharedPreferences` `'manual_readings'`.
  Future<void> migrateLegacyManualReadings(SharedPreferences prefs) async {
    if (prefs.getBool(_legacyMigratedKey) == true) return;
    final rawList = prefs.getStringList('manual_readings') ?? [];
    if (rawList.isNotEmpty) {
      final migrated = <EnergyReading>[];
      for (final item in rawList) {
        try {
          final decoded = jsonDecode(item) as Map<String, dynamic>;
          final reading = EnergyReading.fromJson(decoded).copyWith(
            origin: DataOrigin.manual,
          );
          migrated.add(reading);
        } catch (_) {
          // Skip malformed legacy entries.
        }
      }
      if (migrated.isNotEmpty) {
        await insertReadingsBatch(migrated);
      }
    }
    await prefs.setBool(_legacyMigratedKey, true);
  }
}

/// In-memory implementation for unit tests and non-SQLite test environments.
class InMemoryTelemetryStorage implements TelemetryStorage {
  final List<EnergyReading> _readings = [];
  final Map<String, EnergySummary> _summaries = {};
  int _nextId = 1;

  @override
  Future<void> insertReading(EnergyReading reading) async {
    if (reading.isSimulated) return;
    final exists = _readings.any(
      (r) =>
          r.timestamp.toIso8601String() ==
              reading.timestamp.toIso8601String() &&
          r.origin == reading.origin,
    );
    if (exists) return;
    _readings.add(reading.copyWith(id: _nextId++));
  }

  @override
  Future<void> insertReadingsBatch(List<EnergyReading> readings) async {
    for (final r in readings) {
      await insertReading(r);
    }
  }

  @override
  Future<List<EnergyReading>> loadRealReadings({int limit = 2000}) async {
    final real = _readings.where((r) => !r.isSimulated).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    if (real.length <= limit) return List.unmodifiable(real);
    return List.unmodifiable(real.sublist(real.length - limit));
  }

  @override
  Future<void> upsertDailySummary(EnergySummary summary) async {
    _summaries[summary.dateKey] = summary;
  }

  @override
  Future<void> upsertDailySummariesBatch(List<EnergySummary> summaries) async {
    for (final s in summaries) {
      _summaries[s.dateKey] = s;
    }
  }

  @override
  Future<Map<String, EnergySummary>> loadDailySummaries() async {
    return Map.unmodifiable(_summaries);
  }

  @override
  Future<void> clearAllTelemetry() async {
    _readings.clear();
    _summaries.clear();
  }
}
