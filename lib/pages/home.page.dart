import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';

class MyHomePage extends StatelessWidget {
  // The constructor receives the data sent by another page.
  // The default values are used when the app starts.
  const MyHomePage({super.key, this.msg = 'Welcome', this.rslt = '0.0'});

  final String msg;
  final String rslt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text(msg, style: theme.textTheme.headlineLarge),
          const SizedBox(height: 40),
          Text('Last result', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(rslt,
              style:
                  theme.textTheme.displayMedium?.copyWith(color: cs.primary)),
          const SizedBox(height: 48),
          for (final d in destinations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: cs.surfaceContainerLow,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(6))),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  minVerticalPadding: 16,
                  leading: Icon(d.icon, color: cs.primary),
                  title: Text(d.title, style: theme.textTheme.titleMedium),
                  subtitle: Text(d.subtitle),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => Navigator.pushNamed(context, d.route),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
