import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../providers/auth_provider.dart';
import 'admin_login_screen.dart';
import 'admin_shell.dart';

/// Shows the login screen or the admin panel depending on the session.
class AdminGate extends StatelessWidget {
  const AdminGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.initialized) {
      return const Scaffold(body: LoadingView());
    }
    return auth.isLoggedIn ? const AdminShell() : const AdminLoginScreen();
  }
}
