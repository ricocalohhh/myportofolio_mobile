import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/login_screen.dart';
import '../services/auth_state.dart';

Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) return true;

  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
  );
  return result ?? false;
}

Future<void> logoutWithFeedback(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final auth = context.read<AuthState>();

  if (!auth.isLoggedIn) {
    messenger.showSnackBar(const SnackBar(content: Text('Kamu belum login.')));
    return;
  }

  try {
    await auth.logout();
    messenger.showSnackBar(const SnackBar(content: Text('Berhasil logout.')));
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Sesi lokal ditutup. Logout di server gagal dikonfirmasi.',
        ),
      ),
    );
  }
}
