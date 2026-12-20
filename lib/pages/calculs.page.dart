import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/app_drawer.dart';
import 'home.page.dart';

class CalculsPage extends StatefulWidget {
  const CalculsPage({super.key});

  @override
  State<CalculsPage> createState() => _CalculsPageState();
}

class _CalculsPageState extends State<CalculsPage> {
  final a = TextEditingController();
  final b = TextEditingController();
  double result = 0;

  // Accepts "2,5" as well as "2.5"; empty or invalid input counts as 0.
  double read(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  void calc(String op) {
    final x = read(a), y = read(b);
    setState(() {
      result = switch (op) {
        '+' => x + y,
        '-' => x - y,
        '/' => x / y,
        _ => x * y,
      };
    });
  }

  Widget field(TextEditingController c, String label) => TextField(
        controller: c,
        maxLength: 25,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true, signed: true),
        decoration: InputDecoration(labelText: label, counterText: ''),
      );

  // 4.0 is shown as 4; a division by zero is not a number worth showing.
  String get shown {
    if (result.isNaN) return '–';
    if (result.isInfinite) return '∞';
    return result == result.roundToDouble()
        ? result.toStringAsFixed(0)
        : '$result';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Calculs')),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
        children: [
          field(a, 'First number'),
          const SizedBox(height: 12),
          field(b, 'Second number'),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final op in ['+', '-', '/', '*']) ...[
                if (op != '+') const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 64),
                      shape: const RoundedRectangleBorder(
                          borderRadius: AppTheme.radius),
                    ),
                    onPressed: () => calc(op),
                    child: Text(op,
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 48),
          Text('Result', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(shown,
                style: theme.textTheme.displayMedium
                    ?.copyWith(color: theme.colorScheme.primary)),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            // Goes back without sending the result.
            child: TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Dynamic route: opens Home and sends it the result
        // through its constructor.
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                MyHomePage(msg: 'Hello Dear Student!!!', rslt: shown),
          ),
        ),
        icon: const Icon(Icons.home_outlined),
        label: const Text('Send to home'),
      ),
    );
  }
}
