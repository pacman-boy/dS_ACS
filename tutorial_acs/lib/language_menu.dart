import 'package:flutter/material.dart';

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      tooltip: 'Language',
      onSelected: (_) {},
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'ca', child: Text('Català')),
        PopupMenuItem(value: 'es', child: Text('Español')),
        PopupMenuItem(value: 'en', child: Text('English')),
      ],
    );
  }
}
