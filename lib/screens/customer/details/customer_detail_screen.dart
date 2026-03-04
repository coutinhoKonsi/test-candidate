import 'package:candidate_crud_refactor/core/router/routes.dart';
import 'package:candidate_crud_refactor/screens/customer/details/customer_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../widgets/loading_overlay.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen(
      {super.key, required this.controller, required this.id});
  final CustomerDetailController controller;
  final String id;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  CustomerDetailController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => controller.selectCustomer(widget.id, setState));
  }

  @override
  Widget build(BuildContext context) {
    final customer = controller.selectedCustomer;

    return LoadingOverlay(
      visible: controller.isLoading || controller.isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detalhe do cliente'),
          actions: [
            IconButton(
              onPressed: customer == null
                  ? null
                  : () async {
                      final ok = context.pushNamed<bool>(
                        RouteNames.customerForm,
                        extra: customer,
                      );
                      if (ok == true) {
                        if (!mounted) return;
                        setState(() {}); // smell: força rebuild
                        ScaffoldMessenger.of(context)
                            .showSnackBar(controller.snack('Atualizado!'));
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
                          content: const Text(
                              'Tem certeza que deseja excluir este cliente?'),
                          actions: [
                            TextButton(
                              onPressed: () => context.pop(false),
                              child: const Text('Cancelar'),
                            ),
                            ElevatedButton(
                              onPressed: () => context.pop(true),
                              child: const Text('Excluir'),
                            ),
                          ],
                        ),
                      );
                      if (confirm != true) return;

                      final ok = await controller.deleteSelected(setState);
                      if (!mounted) return;

                      if (ok) {
                        context.pop(true);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            controller.snackError(controller.lastError));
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
                      onPressed: () =>
                          controller.selectCustomer(widget.id, setState),
                      child: const Text('Recarregar'),
                    ),
                    if (controller.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(controller.lastError),
                      ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Email: ${customer.email}'),
                    Text('Telefone: ${customer.phone}'),
                    const SizedBox(height: 8),
                    Text('Status: ${customer.isActive ? "Ativo" : "Inativo"}'),
                    const SizedBox(height: 8),
                    Text('Criado em: ${customer.createdAt}'),
                    const SizedBox(height: 16),
                    if (controller.hasError)
                      Text('Erro: ${controller.lastError}'),
                  ],
                ),
        ),
      ),
    );
  }
}
