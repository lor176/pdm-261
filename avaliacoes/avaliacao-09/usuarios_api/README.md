# usuarios_api

Atividade-09: aplicativo Flutter que consome uma API REST (HTTP GET) e exibe os dados em uma `ListView` dinâmica.

- **API:** https://jsonplaceholder.typicode.com/users
- **Pacote HTTP:** `http`
- **Gerenciamento de estado:** `setState` (estados: carregando, sucesso e erro)
- **Recursos:** indicador de progresso, tratamento de erros (timeout, sem internet, resposta inválida), mensagens amigáveis, pull-to-refresh e botão "Tentar novamente".

## Estrutura

```
lib/
├── main.dart
├── models/usuario.dart
├── services/usuario_service.dart
├── screens/lista_usuarios_screen.dart
└── widgets/usuario_card.dart
```

## Como executar

```
flutter pub get
flutter run -d chrome
```
