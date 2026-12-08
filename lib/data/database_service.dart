import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../domain/models.dart';

class DatabaseService {
  DatabaseService._(this._db);

  final Database _db;

  static int get _minuteNow => DateTime.now().millisecondsSinceEpoch ~/ 60000;

  static Future<DatabaseService> open() async {
    final db = await openDatabase(
      '${await getDatabasesPath()}/climate.db',
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE readings (sensor TEXT, minute INTEGER, temp REAL, '
          'humidity REAL, PRIMARY KEY (sensor, minute))',
        );
        await db.execute(
          'CREATE TABLE prefs (key TEXT PRIMARY KEY, value TEXT)',
        );
      },
    );
    await db.delete(
      'readings',
      where: 'minute < ?',
      whereArgs: [_minuteNow - 30 * 1440],
    );
    return DatabaseService._(db);
  }

  Future<Map<String, String>> loadSettings() async => {
    for (final row in await _db.query('prefs'))
      row['key']! as String: row['value']! as String,
  };

  Future<void> saveSetting(String key, String value) => _db.insert('prefs', {
    'key': key,
    'value': value,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> saveReading(String sensor, GoveeRecord record) =>
      _db.insert('readings', {
        'sensor': sensor,
        'minute': _minuteNow,
        'temp': record.tempC,
        'humidity': record.humidity,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<List<Reading>> readings(String sensor, Duration window) async {
    final bucket = max(1, window.inMinutes ~/ 360);
    final rows = await _db.rawQuery(
      'SELECT minute / ? * ? AS m, AVG(temp) AS t, AVG(humidity) AS h '
      'FROM readings WHERE sensor = ? AND minute >= ? GROUP BY m ORDER BY m',
      [bucket, bucket, sensor, _minuteNow - window.inMinutes],
    );
    return [
      for (final r in rows)
        Reading(
          DateTime.fromMillisecondsSinceEpoch((r['m']! as int) * 60000),
          (r['t']! as num).toDouble(),
          (r['h']! as num).toDouble(),
        ),
    ];
  }

  Future<void> deleteReadings() => _db.delete('readings');
}
