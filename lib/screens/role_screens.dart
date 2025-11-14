import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:educalog/services/auth_service.dart';
import '../models/delivery_model.dart';
import 'create_user_screen.dart';
import 'user_management_screen.dart';
import 'contacts_screen.dart';

class MasterHome extends StatefulWidget {
  const MasterHome({super.key});

  @override
  State<MasterHome> createState() => _MasterHomeState();
}

class _MasterHomeState extends State<MasterHome> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CollectionReference deliveriesRef = FirebaseFirestore.instance.collection('deliveries');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: const Text('Painel Master'),
        actions: const [],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Criar Entrega'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/create_delivery');
              },
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts),
              title: const Text('Gerenciar usuários'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UserManagementScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.contacts),
              title: const Text('Contatos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ContactsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: () async {
                Navigator.pop(context);
                final auth = Provider.of<AuthService>(context, listen: false);
                await auth.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Você foi deslogado.'), duration: Duration(seconds: 2)),
                );
              },
            ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: deliveriesRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Erro: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Nenhuma entrega encontrada'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final d = docs[index];
              final data = d.data() as Map<String, dynamic>;
              final delivery = DeliveryModel.fromMap(d.id, data);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text('Entrega #${delivery.deliveryNumber}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cliente: ${delivery.clientEmail}'),
                      Text('Entregador: ${delivery.delivererEmail}'),
                      Text('Endereço: ${delivery.address}'),
                      Text('Status: ${delivery.status == 'pendente' ? 'Pendente' : 'Concluída'}'),
                      Text('Criado em: ${delivery.createdAt.toLocal().toString().split('.')[0]}'),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (newStatus) async {
                      await deliveriesRef.doc(d.id).update({'status': newStatus});
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'pendente', child: Text('Marcar como Pendente')),
                      const PopupMenuItem(value: 'concluida', child: Text('Marcar como Concluída')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class EntregadorHome extends StatefulWidget {
  const EntregadorHome({super.key});

  @override
  State<EntregadorHome> createState() => _EntregadorHomeState();
}

class _EntregadorHomeState extends State<EntregadorHome> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CollectionReference deliveriesRef = FirebaseFirestore.instance.collection('deliveries');

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final currentUserId = auth.usuario?.uid;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: const Text('Minhas Entregas'),
        actions: const [],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: () async {
                Navigator.pop(context);
                final auth = Provider.of<AuthService>(context, listen: false);
                await auth.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Você foi deslogado.'), duration: Duration(seconds: 2)),
                );
              },
            ),
          ],
        ),
      ),
      body: currentUserId == null
          ? const Center(child: Text('Usuário não identificado'))
          : StreamBuilder<QuerySnapshot>(
              stream: deliveriesRef
                  .where('delivererId', isEqualTo: currentUserId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Erro: ${snapshot.error}'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('Nenhuma entrega atribuída'));
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final d = docs[index];
                          final data = d.data() as Map<String, dynamic>;
                          final delivery = DeliveryModel.fromMap(d.id, data);

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              title: Text('Entrega #${delivery.deliveryNumber}'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Cliente: ${delivery.clientEmail}'),
                                  Text('Endereço: ${delivery.address}'),
                                  Text('Status: ${delivery.status == 'pendente' ? 'Pendente' : 'Concluída'}'),
                                  Text('Criado em: ${delivery.createdAt.toLocal().toString().split('.')[0]}'),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (newStatus) async {
                                  await deliveriesRef.doc(d.id).update({'status': newStatus});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Status alterado para ${newStatus == 'pendente' ? 'Pendente' : 'Concluída'}')),
                                  );
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'pendente', child: Text('Marcar como Pendente')),
                                  const PopupMenuItem(value: 'concluida', child: Text('Marcar como Concluída')),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        border: Border(top: BorderSide(color: Colors.blue.shade200)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(
                            'Total de entregas: ${docs.length}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class ClienteHome extends StatefulWidget {
  const ClienteHome({super.key});

  @override
  State<ClienteHome> createState() => _ClienteHomeState();
}

class _ClienteHomeState extends State<ClienteHome> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CollectionReference deliveriesRef = FirebaseFirestore.instance.collection('deliveries');

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final currentUserId = auth.usuario?.uid;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: const Text('Minhas Entregas'),
        actions: const [],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: () async {
                Navigator.pop(context);
                final auth = Provider.of<AuthService>(context, listen: false);
                await auth.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Você foi deslogado.'), duration: Duration(seconds: 2)),
                );
              },
            ),
          ],
        ),
      ),
      body: currentUserId == null
          ? const Center(child: Text('Usuário não identificado'))
          : StreamBuilder<QuerySnapshot>(
              stream: deliveriesRef
                  .where('clientId', isEqualTo: currentUserId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Erro: ${snapshot.error}'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('Nenhuma entrega encontrada'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final d = docs[index];
                    final data = d.data() as Map<String, dynamic>;
                    final delivery = DeliveryModel.fromMap(d.id, data);

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text('Entrega #${delivery.deliveryNumber}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Entregador: ${delivery.delivererEmail ?? 'Não atribuído'}'),
                            Text('Endereço: ${delivery.address}'),
                            Text('Status: ${delivery.status == 'pendente' ? 'Pendente' : 'Concluída'}'),
                            Text('Criado em: ${delivery.createdAt.toLocal().toString().split('.')[0]}'),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
