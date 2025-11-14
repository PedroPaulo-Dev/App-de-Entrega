# Educalog

Projeto Flutter usado para trabalho acadêmico. Este repositório contém o app, serviços e configuração para testar localmente usando o Firebase Emulator Suite.

## Getting Started

Este projeto é um ponto de partida para um app Flutter que usa Firebase Auth e Firestore. Se você nunca usou Flutter antes, veja os links abaixo:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

## Firebase Emulator (recomendado)

Use o Firebase Emulator Suite para testar Auth/Firestore localmente sem ativar billing.

Pré-requisitos:

- Flutter SDK
- Node.js + npm
- Firebase CLI (`npm install -g firebase-tools`)

Inicialização (uma vez por projeto):

```powershell
firebase init emulators
```

Iniciar emuladores e rodar o app (opções):

```powershell
# Usando o script provido
./scripts/run_emulators_and_app.ps1

# Ou manualmente em duas janelas/abas
firebase emulators:start
flutter run -d windows --dart-define=USE_FIREBASE_EMULATOR=true
```

Portas padrão deste projeto:

- Auth: 9099
- Firestore: 8080
- Functions: 5001
- UI: 4000

## Fluxo de autenticação e roles

- Ao registrar um usuário, o app cria um documento em `users/{uid}` com o campo `role` (padrão: `cliente`).
- `AuthService` (Provider) carrega o `UserModel` com `role` e expõe ao UI.
- `AuthCheck` roteia para telas diferentes com base em `role` (`master`, `entregador`, `cliente`).

## Scripts

- `./scripts/run_emulators_and_app.ps1` — inicia os emuladores e executa o app com a flag para usar emuladores.

## Segurança

As roles guardadas no Firestore são práticas para desenvolvimento. Em produção, implemente Custom Claims via Admin SDK ou Cloud Functions e adicione regras de Firestore apropriadas.

## Próximos passos sugeridos

- Adicionar regras de segurança do Firestore para proteger `users/{uid}`.
- Implementar painel admin para alterar roles de forma segura no emulador.
- Criar testes unitários/widget para autenticação.
