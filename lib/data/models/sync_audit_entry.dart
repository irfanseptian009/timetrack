import 'sync_error.dart';

class SyncAuditEntry {
  const SyncAuditEntry({
    required this.id,
    required this.completedAtUtc,
    required this.totalPending,
    required this.syncedCount,
    required this.conflictCount,
    required this.failedCount,
    required this.syncMode,
    required this.failures,
  });

  final String id;
  final DateTime completedAtUtc;
  final int totalPending;
  final int syncedCount;
  final int conflictCount;
  final int failedCount;
  final String syncMode;
  final List<SyncFailure> failures;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'completedAtUtc': completedAtUtc.toIso8601String(),
      'totalPending': totalPending,
      'syncedCount': syncedCount,
      'conflictCount': conflictCount,
      'failedCount': failedCount,
      'syncMode': syncMode,
      'failures': failures.map((item) => item.toMap()).toList(),
    };
  }

  factory SyncAuditEntry.fromMap(Map<dynamic, dynamic> map) {
    final rawFailures = map['failures'];
    final failures = rawFailures is List
        ? rawFailures
              .whereType<Map>()
              .map(SyncFailure.fromMap)
              .toList()
        : <SyncFailure>[];

    return SyncAuditEntry(
      id: map['id'] as String,
      completedAtUtc: DateTime.parse(map['completedAtUtc'] as String).toUtc(),
      totalPending: (map['totalPending'] as num?)?.toInt() ?? 0,
      syncedCount: (map['syncedCount'] as num?)?.toInt() ?? 0,
      conflictCount: (map['conflictCount'] as num?)?.toInt() ?? 0,
      failedCount: (map['failedCount'] as num?)?.toInt() ?? 0,
      syncMode: map['syncMode'] as String? ?? 'mock',
      failures: failures,
    );
  }
}
