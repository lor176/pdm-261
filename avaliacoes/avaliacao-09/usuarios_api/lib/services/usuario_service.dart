import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/usuario.dart';

/// Exceção com uma mensagem amigável para mostrar ao usuário.
class ApiException implements Exception {
  final String mensagem;

  ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Responsável por fazer a requisição HTTP GET e converter o JSON em objetos.
class UsuarioService {
  static const String _url = 'https://jsonplaceholder.typicode.com/users';

  Future<List<Usuario>> buscarUsuarios() async {
    try {
      // 1. Requisição HTTP GET com tempo limite (timeout) de 10 segundos.
      final resposta = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));

      // 2. Verifica se o servidor respondeu com sucesso.
      if (resposta.statusCode != 200) {
        throw ApiException(
          'O servidor respondeu com erro (código ${resposta.statusCode}).',
        );
      }

      // 3. Decodifica o JSON retornado pela API.
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (dados is! List) {
        throw ApiException('A resposta da API veio em um formato inesperado.');
      }

      // 4. Converte cada item do JSON em um objeto Usuario.
      return dados
          .map<Usuario>((item) => Usuario.fromJson(item as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'A requisição demorou demais. Verifique sua conexão e tente novamente.',
      );
    } on http.ClientException {
      throw ApiException(
        'Não foi possível conectar ao servidor. Verifique sua internet.',
      );
    } on FormatException {
      throw ApiException('Não foi possível ler a resposta da API.');
    } catch (_) {
      throw ApiException('Ocorreu um erro inesperado. Tente novamente.');
    }
  }
}
