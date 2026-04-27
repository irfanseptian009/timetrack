import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';

class AuthState {
  const AuthState({
    required this.isSignedIn,
    required this.isGuest,
    this.email,
  });

  final bool isSignedIn;
  final bool isGuest;
  final String? email;
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this.ref)
    : super(const AuthState(isSignedIn: false, isGuest: false)) {
    _restore();
  }

  final Ref ref;

  void _restore() {
    final box = ref.read(storageServiceProvider).authBox;
    final signedIn = box.get('signedIn', defaultValue: false) as bool;
    final isGuest = box.get('isGuest', defaultValue: false) as bool;
    final email = box.get('email') as String?;
    state = AuthState(isSignedIn: signedIn, isGuest: isGuest, email: email);
  }

  Future<String?> signIn({required String email, required String password}) async {
    if (email.trim().isEmpty || password.length < 4) {
      return 'Email and password are required.';
    }

    final box = ref.read(storageServiceProvider).authBox;
    await box.put('signedIn', true);
    await box.put('isGuest', false);
    await box.put('email', email.trim());

    state = AuthState(isSignedIn: true, isGuest: false, email: email.trim());
    return null;
  }

  Future<void> continueAsGuest() async {
    final box = ref.read(storageServiceProvider).authBox;
    await box.put('signedIn', true);
    await box.put('isGuest', true);
    await box.put('email', null);

    state = const AuthState(isSignedIn: true, isGuest: true);
  }

  Future<void> signOut() async {
    final box = ref.read(storageServiceProvider).authBox;
    await box.put('signedIn', false);
    await box.put('isGuest', false);
    await box.put('email', null);
    state = const AuthState(isSignedIn: false, isGuest: false);
  }
}
