import 'package:flutter/material.dart';

/// Every screen of the app, defined once: the drawer and the home screen
/// both read this list.
class Destination {
  const Destination(this.icon, this.title, this.subtitle, this.route);
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
}

const destinations = [
  Destination(Icons.calculate_outlined, 'Calculs',
      'Add, subtract, divide and multiply', '/calculs'),
  Destination(Icons.perm_media_outlined, 'Media',
      'Images, audio and video', '/media'),
  Destination(Icons.cloud_outlined, 'Weather',
      'Current conditions in any city', '/weather'),
  Destination(Icons.school_outlined, 'Students',
      'Create, edit and delete students', '/students'),
  Destination(Icons.home_outlined, 'Home 1', 'A second home page', '/home1'),
];

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = ModalRoute.of(context)?.settings.name;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Text('Demo', style: theme.textTheme.headlineLarge),
            ),
            for (final d in destinations)
              ListTile(
                leading: Icon(d.icon),
                title: Text(d.title, style: theme.textTheme.titleMedium),
                selected: d.route == current,
                selectedTileColor: theme.colorScheme.surfaceContainer,
                selectedColor: theme.colorScheme.primary,
                onTap: () {
                  Navigator.pop(context); // close the drawer
                  if (d.route != current) {
                    Navigator.pushNamed(context, d.route); // static route
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
