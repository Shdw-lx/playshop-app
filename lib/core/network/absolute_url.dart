import 'package:dio/dio.dart';

/// Le serveur peut renvoyer un chemin relatif (/media/...) : on le rend absolu.
String absoluteUrl(Dio dio, String url) {
  if (url.startsWith('http')) return url;
  final origin = Uri.parse(dio.options.baseUrl).origin;
  return '$origin${url.startsWith('/') ? '' : '/'}$url';
}
