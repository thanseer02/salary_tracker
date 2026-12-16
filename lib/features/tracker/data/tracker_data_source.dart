import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import 'tracker_dto.dart';

abstract class TrackerDataSource {
  Future<SavingsTrackerDto?> fetchTracker();
  Future<void> saveTracker(SavingsTrackerDto dto);
}

class LocalTrackerDataSource implements TrackerDataSource {
  LocalTrackerDataSource(this._dbProvider);

  final AppDatabase _dbProvider;

  @override
  Future<SavingsTrackerDto?> fetchTracker() async {
    final db = await _dbProvider.database;
    final rows = await db.query('trackers', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;

    final entryRows = await db.query(
      'tracker_entries',
      where: 'tracker_id = 1',
      orderBy: 'month_index ASC',
    );
    final entries = entryRows.map(TrackerEntryDto.fromMap).toList();
    return SavingsTrackerDto.fromMap(rows.first, entries);
  }

  @override
  Future<void> saveTracker(SavingsTrackerDto dto) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      await txn.insert(
        'trackers',
        dto.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        'tracker_entries',
        where: 'tracker_id = ?',
        whereArgs: [dto.id],
      );
      for (final entry in dto.entries) {
        await txn.insert('tracker_entries', entry.toMap());
      }
    });
  }
}

/// Stub for future REST/GraphQL API integration.
class RemoteTrackerDataSource implements TrackerDataSource {
  @override
  Future<SavingsTrackerDto?> fetchTracker() {
    throw UnimplementedError('RemoteTrackerDataSource.fetchTracker not implemented');
  }

  @override
  Future<void> saveTracker(SavingsTrackerDto dto) {
    throw UnimplementedError('RemoteTrackerDataSource.saveTracker not implemented');
  }
}
