import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/delivery_model.dart';
import '../services/auth_service.dart';

class CreateDeliveryScreen extends StatefulWidget {
  const CreateDeliveryScreen({super.key});

  @override
  State<CreateDeliveryScreen> createState() => _CreateDeliveryScreenState();
}

class _CreateDeliveryScreenState extends State<CreateDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  String? _selectedClientId;
  String? _selectedClientEmail;
  String? _selectedDelivererId;
  String? _selectedDelivererEmail;
  String _selectedStatus = 'pendente';
  bool _isLoading = false;

  final CollectionReference deliveriesRef = FirebaseFirestore.instance.collection('deliveries');
  final CollectionReference usersRef = FirebaseFirestore.instance.collection('users');

  Future<List<Map<String, dynamic>>> _getClients() async {
    debugPrint('CreateDeliveryScreen._getClients: fetching clients');
    final snapshot = await usersRef.where('role', isEqualTo: 'cliente').get();
    debugPrint('CreateDeliveryScreen._getClients: found ${snapshot.docs.length} clients');
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'email': data['email'] ?? doc.id,
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _getDeliverers() async {
    debugPrint('CreateDeliveryScreen._getDeliverers: fetching deliverers');
    final snapshot = await usersRef.where('role', isEqualTo: 'entregador').get();
    debugPrint('CreateDeliveryScreen._getDeliverers: found ${snapshot.docs.length} deliverers');
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'email': data['email'] ?? doc.id,
      };
    }).toList();
  }

  Future<int> _getNextDeliveryNumber() async {
    final snapshot = await deliveriesRef.orderBy('deliveryNumber', descending: true).limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      final lastDelivery = snapshot.docs.first.data() as Map<String, dynamic>;
      return (lastDelivery['deliveryNumber'] as int) + 1;
    }
    return 1;
  }

  Future<void> _saveDelivery() async {
    debugPrint('CreateDeliveryScreen._saveDelivery: starting delivery creation');
    if (!_formKey.currentState!.validate()) {
      debugPrint('CreateDeliveryScreen._saveDelivery: form validation failed');
      return;
    }

    if (_selectedClientId == null) {
      debugPrint('CreateDeliveryScreen._saveDelivery: no client selected');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um cliente')),
      );
      return;
    }

    if (_selectedDelivererId == null) {
      debugPrint('CreateDeliveryScreen._saveDelivery: no deliverer selected');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um entregador')),
      );
      return;
    }

    setState(() => _isLoading = true);
    debugPrint('CreateDeliveryScreen._saveDelivery: set loading to true');

    try {
      final deliveryNumber = await _getNextDeliveryNumber();
      debugPrint('CreateDeliveryScreen._saveDelivery: got delivery number $deliveryNumber');
      final delivery = DeliveryModel(
        id: '',
        deliveryNumber: deliveryNumber,
        address: _addressController.text.trim(),
        clientId: _selectedClientId!,
        clientEmail: _selectedClientEmail!,
        delivererId: _selectedDelivererId!,
        delivererEmail: _selectedDelivererEmail!,
        status: _selectedStatus,
        createdAt: DateTime.now(),
      );

      debugPrint('CreateDeliveryScreen._saveDelivery: created delivery model, adding to firestore');
      await deliveriesRef.add(delivery.toMap());
      debugPrint('CreateDeliveryScreen._saveDelivery: successfully added to firestore');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrega criada com sucesso!')),
      );

      debugPrint('CreateDeliveryScreen._saveDelivery: popping navigation');
      Navigator.pop(context);
    } catch (e) {
      debugPrint('CreateDeliveryScreen._saveDelivery: error creating delivery: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar entrega: $e')),
      );
    } finally {
      debugPrint('CreateDeliveryScreen._saveDelivery: setting loading to false');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createClient() async {
    final emailController = TextEditingController();
    final senhaController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Criar Cliente'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: senhaController,
              decoration: const InputDecoration(labelText: 'Senha'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Criar'),
          ),
        ],
      ),
    );

    if (result == true && emailController.text.isNotEmpty && senhaController.text.isNotEmpty) {
      try {
        final auth = context.read<AuthService>();
        await auth.registrar(emailController.text, senhaController.text, role: 'cliente');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cliente criado com sucesso!')),
        );
        // Refresh the clients list
        setState(() {});
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao criar cliente: $e')),
        );
      }
    }
  }

  Future<void> _createDeliverer() async {
    final emailController = TextEditingController();
    final senhaController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Criar Entregador'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: senhaController,
              decoration: const InputDecoration(labelText: 'Senha'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Criar'),
          ),
        ],
      ),
    );

    if (result == true && emailController.text.isNotEmpty && senhaController.text.isNotEmpty) {
      try {
        final auth = context.read<AuthService>();
        await auth.registrar(emailController.text, senhaController.text, role: 'entregador');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entregador criado com sucesso!')),
        );
        // Refresh the deliverers list
        setState(() {});
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao criar entregador: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar Entrega'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Endereço',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Campo obrigatório';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _getClients(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return Text('Erro: ${snapshot.error}');
                  }

                  final clients = snapshot.data ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('Cliente', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: _createClient,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Criar Cliente'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedClientId,
                        items: clients.map((client) {
                          return DropdownMenuItem<String>(
                            value: client['id'],
                            child: Text(client['email']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedClientId = value;
                            _selectedClientEmail = clients.firstWhere((c) => c['id'] == value)['email'];
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Selecione um cliente';
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _getDeliverers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return Text('Erro: ${snapshot.error}');
                  }

                  final deliverers = snapshot.data ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('Entregador', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: _createDeliverer,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Criar Entregador'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedDelivererId,
                        items: deliverers.map((deliverer) {
                          return DropdownMenuItem<String>(
                            value: deliverer['id'],
                            child: Text(deliverer['email']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDelivererId = value;
                            _selectedDelivererEmail = deliverers.firstWhere((d) => d['id'] == value)['email'];
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Selecione um entregador';
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                value: _selectedStatus,
                items: const [
                  DropdownMenuItem(value: 'pendente', child: Text('Pendente')),
                  DropdownMenuItem(value: 'concluida', child: Text('Concluída')),
                ],
                onChanged: (value) {
                  setState(() => _selectedStatus = value!);
                },
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveDelivery,
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Salvar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Voltar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }
}