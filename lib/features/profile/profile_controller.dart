import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';

class ProfileState {
  const ProfileState({
    required this.name,
    required this.role,
    required this.photoPath,
    required this.email,
    required this.hourlyRate,
  });

  final String name;
  final String role;
  final String? photoPath;
  final String? email;
  final double hourlyRate;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '👤';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  ProfileState copyWith({
    String? name,
    String? role,
    String? photoPath,
    bool clearPhoto = false,
    String? email,
    double? hourlyRate,
  }) {
    return ProfileState(
      name: name ?? this.name,
      role: role ?? this.role,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      email: email ?? this.email,
      hourlyRate: hourlyRate ?? this.hourlyRate,
    );
  }
}

class ProfileController extends StateNotifier<ProfileState> {
  ProfileController(this.ref)
      : super(const ProfileState(
          name: '',
          role: '',
          photoPath: null,
          email: null,
          hourlyRate: 0,
        )) {
    _restore();
  }

  final Ref ref;

  void _restore() {
    final box = ref.read(storageServiceProvider).profileBox;
    final authBox = ref.read(storageServiceProvider).authBox;
    state = ProfileState(
      name: box.get('name', defaultValue: '') as String,
      role: box.get('role', defaultValue: '') as String,
      photoPath: box.get('photoPath') as String?,
      email: authBox.get('email') as String?,
      hourlyRate: (box.get('hourlyRate', defaultValue: 0) as num).toDouble(),
    );
  }

  Future<void> save({
    required String name,
    required String role,
    double? hourlyRate,
  }) async {
    final box = ref.read(storageServiceProvider).profileBox;
    await box.put('name', name.trim());
    await box.put('role', role.trim());
    if (hourlyRate != null) await box.put('hourlyRate', hourlyRate);
    state = state.copyWith(
      name: name.trim(),
      role: role.trim(),
      hourlyRate: hourlyRate,
    );
  }

  Future<void> setPhoto(String? path) async {
    final box = ref.read(storageServiceProvider).profileBox;
    if (path == null) {
      await box.delete('photoPath');
      state = state.copyWith(clearPhoto: true);
      return;
    }
    await box.put('photoPath', path);
    state = state.copyWith(photoPath: path);
  }

  void refresh() => _restore();
}
