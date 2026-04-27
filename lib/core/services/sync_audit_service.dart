import 'package:uuid/uuid.dart';

import '../../data/models/sync_audit_entry.dart';
import '../../data/models/sync_result.dart';
import 'storage_service.dart';

class SyncAuditService {
  SyncAuditService(this._storageService);

  final StorageService _storageService;
  final _uuid = const Uuid();

  static const String _logsKey = 'sync_audit_logs';
  static const int _maxLogs = 30;

  Future<void> append(SyncResult result, {required String syncMode}) async {
    final current = getRecent();

    final entry = SyncAuditEntry(
      id: _uuid.v4(),
      completedAtUtc: result.completedAtUtc,
      totalPending: result.totalPending,
      syncedCount: result.syncedCount,
      conflictCount: result.conflictCount,
      failedCount: result.failedCount,
      syncMode: syncMode,
      failures: result.failures,
    );

    final next = [entry, ...current];
    if (next.length > _maxLogs) {
      next.removeRange(_maxLogs, next.length);
    }

    await _storageService.syncMetaBox.put(
      _logsKey,
      next.map((item) => item.toMap()).toList(),
    );
  }

  List<SyncAuditEntry> getRecent() {
    final value = _storageService.syncMetaBox.get(_logsKey);
    if (value is! List) return const [];

    final logs = value.whereType<Map>().map(SyncAuditEntry.fromMap).toList();
    logs.sort((a, b) => b.completedAtUtc.compareTo(a.completedAtUtc));
    return logs;
  }
}
