import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/services/sync_audit_service.dart';
import '../../data/models/sync_result.dart';
import 'sync_state.dart';

class SyncController extends StateNotifier<SyncState> {
  SyncController(this.ref, this._auditService) : super(SyncState.initial()) {
    _loadAuditLogs();
  }

  final Ref ref;
  final SyncAuditService _auditService;

  void _loadAuditLogs() {
    state = state.copyWith(auditLogs: _auditService.getRecent());
  }

  Future<String> syncNow() async {
    if (state.isSyncing) return 'Sync is already running.';

    state = state.copyWith(isSyncing: true, lastMessage: 'Sync in progress...');

    try {
      final result = await ref.read(attendanceRepositoryProvider).syncPendingRecords();
      await _auditService.append(result, syncMode: 'local-only');
      _loadAuditLogs();

      final message = _buildMessage(result);

      state = state.copyWith(
        isSyncing: false,
        lastSyncedAtUtc: result.completedAtUtc,
        lastMessage: message,
        lastResult: result,
      );

      ref.read(attendanceControllerProvider.notifier).reload();
      return message;
    } catch (error) {
      final message = 'Sync failed: $error';
      state = state.copyWith(isSyncing: false, lastMessage: message);
      return message;
    }
  }

  String _buildMessage(SyncResult result) {
    if (result.totalPending == 0) {
      return 'No pending records to sync.';
    }

    if (result.failedCount == 0) {
      return 'Synced ${result.syncedCount}/${result.totalPending} records, conflicts: ${result.conflictCount}.';
    }

    return 'Partial sync: ${result.syncedCount} success, ${result.failedCount} failed, conflicts: ${result.conflictCount}.';
  }
}
