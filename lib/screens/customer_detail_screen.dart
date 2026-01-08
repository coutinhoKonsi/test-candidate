import 'package:flutter/material.dart';
import '../controllers/customers_controller.dart';
import '../widgets/loading_overlay.dart';
import 'customer_form_screen.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.controller, required this.id});
  final CustomersController controller;
  final String id;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  CustomersController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => c.selectCustomer(widget.id, setState));
  }

  @override
  Widget build(BuildContext context) {
    final customer = c.selectedCustomer;

    return LoadingOverlay(
      visible: c.isLoading || c.isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detalhe do cliente'),
          actions: [
            IconButton(
              onPressed: customer == null
                  ? null
                  : () async {
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => CustomerFormScreen(
                            controller: c,
                            editCustomer: customer,
                          ),
                        ),
                      );
                      if (ok == true) {
                        if (!mounted) return;
                        setState(() {}); // smell: força rebuild
                        ScaffoldMessenger.of(context)
                            .showSnackBar(c.snack('Atualizado!'));
                      }
                    },
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              onPressed: customer == null
                  ? null
                  : () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Excluir'),
                          content: const Text('Tem certeza que deseja excluir este cliente?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancelar'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Excluir'),
                            ),
                          ],
                        ),
                      );
                      if (confirm != true) return;

                      final ok = await c.deleteSelected(setState);
                      if (!mounted) return;

                      if (ok) {
                        Navigator.of(context).pop(true);
                      } else {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(c.snackError(c.lastError));
                      }
                    },
              icon: const Icon(Icons.delete),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: customer == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nenhum cliente carregado.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => c.selectCustomer(widget.id, setState),
                      child: const Text('Recarregar'),
                    ),
                    if (c.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(c.lastError),
                      ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Email: ${customer.email}'),
                    Text('Telefone: ${customer.phone}'),
                    const SizedBox(height: 8),
                    Text('Status: ${customer.isActive ? "Ativo" : "Inativo"}'),
                    const SizedBox(height: 8),
                    Text('Criado em: ${customer.createdAt}'),
                    const SizedBox(height: 16),
                    if (c.hasError) Text('Erro: ${c.lastError}'),
                  ],
                ),
        ),
      ),
    );
  }
}
