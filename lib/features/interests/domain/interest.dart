/// Un centre d'intérêt = une catégorie du serveur.
class Interest {
  const Interest({required this.id, required this.name});

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  static Interest? fromJson(Object? m) => m is Map<String, dynamic>
      ? Interest(id: m['id'] as String, name: m['name'] as String)
      : null;
}
