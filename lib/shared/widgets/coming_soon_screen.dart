import 'package:flutter/material.dart';

/// Placeholder for a module whose screens land in a later phase — the tab
/// exists now so the bottom nav shell's shape is final, without blocking on
/// every module's UI being built.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Coming soon')),
    );
  }
}
