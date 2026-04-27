import 'sync_error.dart';

class SyncResult {
  const SyncResult({
    required this.syncedCount,
    required this.conflictCount,
    required this.failedCount,
    required this.totalPending,
    required this.completedAtUtc,
    required this.failures,
  });

  final int syncedCount;
  final int conflictCount;
  final int failedCount;
  final int totalPending;
  final DateTime completedAtUtc;
  final List<SyncFailure> failures;
}
