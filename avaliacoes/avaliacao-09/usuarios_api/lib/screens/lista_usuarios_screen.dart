import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/usuario_service.dart';
import '../widgets/usuario_card.dart';

/// Os três estados possíveis da tela (gerenciados com setState).
enum Estado { carregando, sucesso, erro }

class ListaUsuariosScreen extends StatefulWidget {
  const ListaUsuariosScreen({super.key});

  @override
  State<ListaUsuariosScreen> createState() => _ListaUsuariosScreenState();
}

class _ListaUsuariosScreenState extends State<ListaUsuariosScreen> {
  final UsuarioService _service = UsuarioService();

  Estado _estado = Estado.carregando;
  List<Usuario> _usuarios = [];
  String _mensagemErro = '';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Busca os dados na API e atualiza o estado da tela.
  /// [mostrarLoading] é false no pull-to-refresh, que tem o próprio indicador.
  Future<void> _carregar({bool mostrarLoading = true}) async {
    if (mostrarLoading) {
      setState(() => _estado = Estado.carregando);
    }

    try {
      final usuarios = await _service.buscarUsuarios();
      if (!mounted) return;
      setState(() {
        _usuarios = usuarios;
        _estado = Estado.sucesso;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mensagemErro = e.mensagem;
        _estado = Estado.erro;
      });
    }
  }

  void _mostrarDetalhes(Usuario usuario) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              usuario.nome,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('Telefone: ${usuario.telefone}'),
            Text('Site: ${usuario.site}'),
            Text('Empresa: ${usuario.empresa}'),
            const SizedBox(height: 8),
            Text(
              '"${usuario.frase}"',
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuários da API'),
        actions: [
          IconButton(
            onPressed: () => _carregar(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Recarregar',
          ),
        ],
      ),
      body: _construirCorpo(),
    );
  }

  Widget _construirCorpo() {
    switch (_estado) {
      case Estado.carregando:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Carregando usuários...'),
            ],
          ),
        );

      case Estado.erro:
        return RefreshIndicator(
          onRefresh: () => _carregar(mostrarLoading: false),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(32),
            children: [
              const SizedBox(height: 80),
              const Icon(Icons.wifi_off_rounded, size: 72, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Ops! Algo deu errado',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(_mensagemErro, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Center(
                child: FilledButton.icon(
                  onPressed: () => _carregar(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              ),
            ],
          ),
        );

      case Estado.sucesso:
        return RefreshIndicator(
          // Pull-to-refresh: puxar a lista para baixo recarrega os dados.
          onRefresh: () => _carregar(mostrarLoading: false),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _usuarios.length,
            itemBuilder: (context, index) {
              final usuario = _usuarios[index];
              return UsuarioCard(
                usuario: usuario,
                onTap: () => _mostrarDetalhes(usuario),
              );
            },
          ),
        );
    }
  }
}
