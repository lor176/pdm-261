/// Modelo que representa um usuário retornado pela API.
class Usuario {
  final int id;
  final String nome;
  final String username;
  final String email;
  final String telefone;
  final String site;
  final String empresa;
  final String frase;
  final String cidade;

  const Usuario({
    required this.id,
    required this.nome,
    required this.username,
    required this.email,
    required this.telefone,
    required this.site,
    required this.empresa,
    required this.frase,
    required this.cidade,
  });

  /// Converte um mapa JSON (já decodificado) em um objeto Usuario.
  factory Usuario.fromJson(Map<String, dynamic> json) {
    final empresa = json['company'] as Map<String, dynamic>? ?? {};
    final endereco = json['address'] as Map<String, dynamic>? ?? {};

    return Usuario(
      id: json['id'] as int? ?? 0,
      nome: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      telefone: json['phone']?.toString() ?? '',
      site: json['website']?.toString() ?? '',
      empresa: empresa['name']?.toString() ?? '',
      frase: empresa['catchPhrase']?.toString() ?? '',
      cidade: endereco['city']?.toString() ?? '',
    );
  }

  /// Iniciais do nome, usadas no avatar do card (ex.: "Leanne Graham" -> "LG").
  String get iniciais {
    final partes = nome.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }
}
