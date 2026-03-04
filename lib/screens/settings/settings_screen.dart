import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Configurações fake (tela extra pro desafio).'),
            SizedBox(height: 12),
            Text('Sugestões de melhoria: tema, feature flags, logout, etcontroller.'),
          ],
        ),
      ),
    );
  }
}
