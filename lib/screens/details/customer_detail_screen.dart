import 'package:candidate_crud_refactor/controllers/detail/customer_detail_controller.dart';
import 'package:candidate_crud_refactor/controllers/detail/customer_detail_state.dart';
import 'package:candidate_crud_refactor/data/customer_repository.dart';
import 'package:candidate_crud_refactor/models/customer_ui.dart';
import 'package:candidate_crud_refactor/screens/components/snack_mixin.dart';
import 'package:candidate_crud_refactor/screens/customer_form_screen.dart';
import 'package:candidate_crud_refactor/screens/details/remove_customer_dialog.dart';
import 'package:candidate_crud_refactor/widgets/loading_overlay.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({
    required this.controller,
    super.key,
  });

  static MaterialPageRoute<T> route<T>({required String id}) {
    return MaterialPageRoute<T>(
      builder: (context) => CustomerDetailScreen(
        controller: CustomerDetailController(
          id: id,
          repository: context.read<CustomerRespositoryContract>(),
        )..loadCustomer(),
      ),
    );
  }

  final CustomerDetailController controller;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen>
    with SnackMixin {
  CustomerDetailController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CustomerDetailState>(
      valueListenable: c,
      builder: (context, CustomerDetailState state, _) {
        return renderScreen(state);
      },
    );
  }

  Widget renderScreen(CustomerDetailState state) {
    return LoadingOverlay(
      visible: state.isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detalhe do cliente'),
          actions: [
            renderEditButton(state.customer),
            renderDeleteButton(state.customer),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Builder(
            builder: (context) {
              if (state.errorMessage case String errorMessage) {
                return renderErrorContent(errorMessage);
              }

              if (state.customer case CustomerUI customer) {
                return renderContent(customer);
              }

              return const Text('Carrengando...');
            },
          ),
        ),
      ),
    );
  }

  Widget renderContent(CustomerUI customer) {
    return Column(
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
      ],
    );
  }

  Widget renderErrorContent(String errorMessage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Nenhum cliente carregado.'),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: c.loadCustomer,
          child: const Text('Recarregar'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(errorMessage),
        ),
      ],
    );
  }

  Widget renderEditButton(CustomerUI? customer) {
    return IconButton(
      onPressed: customer == null
          ? null
          : () async {
              final ok = await Navigator.of(context).push<bool>(
                CustomerFormScreen.route(customer),
              );

              // FIXME: Side effect on UI
              if (ok == true) {
                if (!mounted) return;
                setState(() {}); // smell: força rebuild
                ScaffoldMessenger.of(context)
                    .showSnackBar(snack('Atualizado!'));
              }
            },
      icon: const Icon(Icons.edit),
    );
  }

  Widget renderDeleteButton(CustomerUI? customer) {
    return IconButton(
      onPressed: customer == null
          ? null
          : () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) {
                  return RemoveCustomerDialog.builder(
                    id: customer.id,
                  );
                },
              );
              if (confirm != true || !mounted) return;

              if (confirm == true) {
                Navigator.of(context).pop(true);
              }
            },
      icon: const Icon(Icons.delete),
    );
  }
}
