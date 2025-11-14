// home_screen.dart

import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home do Aplicativo'),
        backgroundColor: Colors.blueAccent, // Cor de sua preferência
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // TODO: Chamar a função de logout aqui
              _logout(context);
            },
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Bem-vindo!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Você está logado com sucesso.',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  // Função placeholder para o logout
  void _logout(BuildContext context) {
    // 1. Chamar o Firebase:
    // Exemplo: FirebaseAuth.instance.signOut();

    // 2. Navegar de volta para a tela de login/inicial:
    // Use `pushReplacementNamed` ou `pushAndRemoveUntil` para que o usuário não volte para a Home pressionando "voltar"
    Navigator.of(context).pushReplacementNamed('/login'); // Substitua '/login' pela sua rota de login
  }
}