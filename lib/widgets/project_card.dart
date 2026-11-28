import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';

import '../screens/project_list_screen.dart';
import 'auth_guard.dart';
import '../screens/experience_list_screen.dart';

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          switch (item.name) {
            case 'Lihat Pengalaman':
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExperienceListScreen()),
              );
              break;
            case 'Lihat Proyek':
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProjectListScreen()),
              );
              break;

            case 'Tambah Proyek':
              final allowed = await ensureLoggedIn(context);
              if (!allowed || !context.mounted) return;
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProjectFormPage()),
              );
              break;

            case 'Tambah Pengalaman':
              final canAddExperience = await ensureLoggedIn(context);
              if (!canAddExperience || !context.mounted) return;
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExperienceFormPage()),
              );
              break;
            case 'Logout':
              await logoutWithFeedback(context);
              break;
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30.0),
                const SizedBox(height: 6.0),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
