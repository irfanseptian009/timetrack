import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/attendance_record.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';

/// View / edit an existing attendance session, or add a manual one when
/// [record] is null.
class SessionDetailScreen extends ConsumerStatefulWidget {
  const SessionDetailScreen({super.key, this.record, this.initialDate});

  final AttendanceRecord? record;
  final DateTime? initialDate;

  @override
  ConsumerState<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends ConsumerState<SessionDetailScreen> {
  late DateTime _checkIn;
  late DateTime _checkOut;
  late final TextEditingController _noteController;
  late final TextEditingController _locationController;
  bool _saving = false;

  bool get _isNew => widget.record == null;

  @override
  void initState() {
    super.initState();
    final record = widget.record;
    final base = widget.initialDate ?? DateTime.now();
    _checkIn = record?.checkInUtc.toLocal() ??
        DateTime(base.year, base.month, base.day, 9, 0);
    _checkOut = record?.checkOutUtc?.toLocal() ??
        DateTime(base.year, base.month, base.day, 17, 0);
    _noteController = TextEditingController(text: record?.note ?? '');
    _locationController =
        TextEditingController(text: record?.checkInLocation ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isCheckIn}) async {
    final current = isCheckIn ? _checkIn : _checkOut;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) return;
    final combined =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isCheckIn) {
        _checkIn = combined;
      } else {
        _checkOut = combined;
      }
    });
  }

  Future<void> _save() async {
    final t = ref.read(stringsProvider);
    if (!_checkOut.isAfter(_checkIn)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.checkOutBeforeIn)));
      return;
    }
    setState(() => _saving = true);
    final controller = ref.read(attendanceControllerProvider.notifier);
    final note = _noteController.text.trim().isEmpty ? null : _noteController.text.trim();
    final location =
        _locationController.text.trim().isEmpty ? 'Manual entry' : _locationController.text.trim();

    if (_isNew) {
      await controller.addManualRecord(
        checkInLocal: _checkIn,
        checkOutLocal: _checkOut,
        location: location,
        note: note,
      );
    } else {
      final updated = widget.record!.copyWith(
        checkInUtc: _checkIn.toUtc(),
        checkOutUtc: _checkOut.toUtc(),
        checkInLocation: location,
        note: note,
      );
      await controller.updateRecord(updated);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.sessionSaved)));
  }

  Future<void> _delete() async {
    final t = ref.read(stringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteSession),
        content: Text(t.deleteSessionBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref
        .read(attendanceControllerProvider.notifier)
        .deleteRecord(widget.record!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.sessionDeleted)));
  }

  Future<void> _openMaps() async {
    final record = widget.record;
    if (record == null) return;
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${record.checkInLatitude},${record.checkInLongitude}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${record.checkInLatitude}, ${record.checkInLongitude}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final locale = ref.watch(settingsControllerProvider).language.intlCode;
    final record = widget.record;
    final net = Duration(minutes: _checkOut.difference(_checkIn).inMinutes);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? t.newSession : t.editSession),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: t.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (record != null && record.manual)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _Tag(label: t.manualBadge, color: AppColors.info),
            ),
          _TimeTile(
            label: t.checkInTime,
            value: DateTimeUtils.formatDateTime(_checkIn, locale),
            icon: Icons.login_rounded,
            color: AppColors.success,
            onTap: () => _pickDateTime(isCheckIn: true),
            actionLabel: t.setTime,
          ),
          const SizedBox(height: AppSpacing.md),
          _TimeTile(
            label: t.checkOutTime,
            value: DateTimeUtils.formatDateTime(_checkOut, locale),
            icon: Icons.logout_rounded,
            color: AppColors.danger,
            onTap: () => _pickDateTime(isCheckIn: false),
            actionLabel: t.setTime,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: AppRadius.rLg,
              border: theme.brightness == Brightness.dark
                  ? Border.all(color: theme.colorScheme.outline)
                  : null,
              boxShadow: AppShadows.of(context),
            ),
            child: Row(
              children: [
                const Icon(Icons.timelapse_rounded, color: AppColors.primary),
                const SizedBox(width: AppSpacing.md),
                Text(t.netDuration, style: theme.textTheme.titleSmall),
                const Spacer(),
                Text(
                  DateTimeUtils.formatDuration(net.isNegative ? Duration.zero : net),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (record != null && record.breaks.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: t.breakTime),
            Text(
              DateTimeUtils.formatDuration(record.breakDurationAt(record.checkOutUtc ?? DateTime.now().toUtc())),
              style: theme.textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _locationController,
            decoration: InputDecoration(
              labelText: t.location,
              prefixIcon: const Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _noteController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: t.noteLabel,
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
          ),
          if (record != null && !record.manual) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _openMaps,
              icon: const Icon(Icons.map_outlined),
              label: Text(t.openInMaps),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: t.save,
            icon: Icons.save_rounded,
            busy: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.actionLabel,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.rLg,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: AppRadius.rLg,
            border: isLight ? null : Border.all(color: theme.colorScheme.outline),
            boxShadow: AppShadows.of(context),
          ),
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isLight ? 0.14 : 0.20),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Text(value, style: theme.textTheme.titleSmall),
                  ],
                ),
              ),
              Icon(Icons.edit_calendar_rounded,
                  size: 18, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: AppRadius.rPill,
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
