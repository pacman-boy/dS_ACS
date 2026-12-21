import 'package:flutter/material.dart';
import 'package:tutorial_acs/translations.dart';

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      tooltip: tr(context, 'language'),
      onSelected: (lang) => currentLang.value = lang,
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'ca', child: Text('Català')),
        PopupMenuItem(value: 'es', child: Text('Español')),
        PopupMenuItem(value: 'en', child: Text('English')),
      ],
    );
  }
}
