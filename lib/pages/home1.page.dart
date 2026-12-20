import 'package:flutter/material.dart';

class Home1Page extends StatelessWidget {
  const Home1Page({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home 1')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Text('Home 1',
            style: Theme.of(context).textTheme.headlineLarge),
      ),
    );
  }
}
