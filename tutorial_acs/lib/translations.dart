import 'package:flutter/material.dart';

final ValueNotifier<String> currentLang = ValueNotifier<String>('en');

class LangScope extends InheritedNotifier<ValueNotifier<String>> {
  const LangScope({
    super.key,
    required ValueNotifier<String> super.notifier,
    required super.child,
  });
}

const Map<String, Map<String, String>> _translations = {
  'en': {
    'language': 'Language',
    'go_home': 'Go home',
    'recents': 'Recents',
    'propped_doors': 'Propped doors',
    'no_recent_actions': 'No recent actions',
    'no_propped_doors': 'No propped doors',
    'lock': 'Lock',
    'unlock': 'Unlock',
    'lock_door': 'Lock door',
    'unlock_door': 'Unlock door',
    'open_door': 'Open door',
    'close_door': 'Close door',
    'open': 'open',
    'closed': 'closed',
    'locked': 'locked',
    'unlocked': 'unlocked',
    'unlocked_shortly': 'unlocked shortly',
    'propped': 'propped',
    'mixed': 'mixed',
    'cannot_lock_area': 'Cannot lock the area because',
    'cannot_unlock_area': 'Cannot unlock the area because',
  },
  'es': {
    'language': 'Idioma',
    'go_home': 'Ir al inicio',
    'recents': 'Recientes',
    'propped_doors': 'Puertas forzadas',
    'no_recent_actions': 'Sin acciones recientes',
    'no_propped_doors': 'No hay puertas forzadas',
    'lock': 'Bloquear',
    'unlock': 'Desbloquear',
    'lock_door': 'Bloquear puerta',
    'unlock_door': 'Desbloquear puerta',
    'open_door': 'Abrir puerta',
    'close_door': 'Cerrar puerta',
    'open': 'abierta',
    'closed': 'cerrada',
    'locked': 'bloqueada',
    'unlocked': 'desbloqueada',
    'unlocked_shortly': 'desbloqueo breve',
    'propped': 'forzada',
    'mixed': 'mixto',
    'cannot_lock_area': 'No se puede bloquear el área porque',
    'cannot_unlock_area': 'No se puede desbloquear el área porque',
  },
  'ca': {
    'language': 'Idioma',
    'go_home': "Anar a l'inici",
    'recents': 'Recents',
    'propped_doors': 'Portes forçades',
    'no_recent_actions': 'Sense accions recents',
    'no_propped_doors': 'No hi ha portes forçades',
    'lock': 'Bloquejar',
    'unlock': 'Desbloquejar',
    'lock_door': 'Bloquejar porta',
    'unlock_door': 'Desbloquejar porta',
    'open_door': 'Obrir porta',
    'close_door': 'Tancar porta',
    'open': 'oberta',
    'closed': 'tancada',
    'locked': 'bloquejada',
    'unlocked': 'desbloquejada',
    'unlocked_shortly': 'desbloqueig breu',
    'propped': 'forçada',
    'mixed': 'mixt',
    'cannot_lock_area': "No es pot bloquejar l'àrea perquè",
    'cannot_unlock_area': "No es pot desbloquejar l'àrea perquè",
  },
};

// Retorna el text traduït segons l'idioma actiu i subscriu el widget als canvis d'idioma.
String tr(BuildContext context, String key) {
  final lang = context
          .dependOnInheritedWidgetOfExactType<LangScope>()
          ?.notifier
          ?.value ??
      currentLang.value;
  return _translations[lang]?[key] ?? key;
}
