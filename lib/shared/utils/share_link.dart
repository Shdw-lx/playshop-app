import 'package:flutter/foundation.dart' show kIsWeb;

/// Lien partageable vers un écran (par exemple « /offers/12 »).
/// Sur le web : l'adresse du site actuel, avec le « # » si l'app l'utilise.
/// TODO : sur mobile, remplacer par le vrai domaine du site (à demander au
/// boss) ; en attendant on partage le chemin seul.
String shareLink(String path) {
  if (!kIsWeb) return path;
  final base = Uri.base;
  final hash = base.fragment.startsWith('/');
  return '${base.origin}${hash ? '/#' : ''}$path';
}
