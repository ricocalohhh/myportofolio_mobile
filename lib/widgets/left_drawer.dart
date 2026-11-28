import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/experience_form.dart';
import '../screens/menu.dart';
import '../screens/project_form.dart';
import '../screens/project_list_screen.dart';
import '../screens/experience_list_screen.dart';
import '../services/auth_state.dart';
import 'auth_guard.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthState>().isLoggedIn;
    final scaffold = Scaffold.of(context);

    // Context milik halaman tetap aktif setelah drawer ditutup.
    final pageContext = scaffold.context;

    void openPage(Widget page) {
      scaffold.closeDrawer();
      Navigator.pushReplacement(
        pageContext,
        MaterialPageRoute(builder: (_) => page),
      );
    }

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.indigo,
              child: const Text(
                'My Portfolio',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home'),
              onTap: () => openPage(MyHomePage()),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: const Text('Lihat Proyek'),
              onTap: () => openPage(const ProjectListScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Tambah Proyek'),
              onTap: () async {
                scaffold.closeDrawer();
                final allowed = await ensureLoggedIn(pageContext);
                if (!allowed || !pageContext.mounted) return;
                Navigator.pushReplacement(
                  pageContext,
                  MaterialPageRoute(builder: (_) => const ProjectFormPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.work_history),
              title: const Text('Lihat Pengalaman'),
              onTap: () => openPage(const ExperienceListScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.work_outline),
              title: const Text('Tambah Pengalaman'),
              onTap: () async {
                scaffold.closeDrawer();
                final allowed = await ensureLoggedIn(pageContext);
                if (!allowed || !pageContext.mounted) return;
                Navigator.pushReplacement(
                  pageContext,
                  MaterialPageRoute(builder: (_) => const ExperienceFormPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(loggedIn ? Icons.logout : Icons.login),
              title: Text(loggedIn ? 'Logout' : 'Login'),
              onTap: () async {
                scaffold.closeDrawer();
                if (loggedIn) {
                  await logoutWithFeedback(pageContext);
                } else {
                  await ensureLoggedIn(pageContext);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
