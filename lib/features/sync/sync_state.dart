import '../../data/models/sync_audit_entry.dart';
import '../../data/models/sync_result.dart';

class SyncState {
  const SyncState({
    required this.isSyncing,
    required this.lastSyncedAtUtc,
    required this.lastMessage,
    required this.lastResult,
    required this.auditLogs,
  });

  final bool isSyncing;
  final DateTime? lastSyncedAtUtc;
  final String lastMessage;
  final SyncResult? lastResult;
  final List<SyncAuditEntry> auditLogs;

  SyncState copyWith({
    bool? isSyncing,
    DateTime? lastSyncedAtUtc,
    String? lastMessage,
    SyncResult? lastResult,
    List<SyncAuditEntry>? auditLogs,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncedAtUtc: lastSyncedAtUtc ?? this.lastSyncedAtUtc,
      lastMessage: lastMessage ?? this.lastMessage,
      lastResult: lastResult ?? this.lastResult,
      auditLogs: auditLogs ?? this.auditLogs,
    );
  }

  factory SyncState.initial() {
    return const SyncState(
      isSyncing: false,
      lastSyncedAtUtc: null,
      lastMessage: 'No sync executed yet.',
      lastResult: null,
      auditLogs: [],
    );
  }
}
