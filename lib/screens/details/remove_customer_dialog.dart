import 'package:candidate_crud_refactor/controllers/remove/remove_customer_controller.dart';
import 'package:candidate_crud_refactor/data/customer_repository.dart';
import 'package:candidate_crud_refactor/widgets/loading_overlay.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RemoveCustomerDialog extends StatefulWidget {
  const RemoveCustomerDialog({super.key, required this.controller});

  final RemoveCustomerController controller;

  static Widget builder({
    required String id,
  }) {
    return Builder(builder: (context) {
      return RemoveCustomerDialog(
        controller: RemoveCustomerController(
          id: id,
          repository: context.read<CustomerRespositoryContract>(),
        ),
      );
    });
  }

  @override
  State<RemoveCustomerDialog> createState() => _RemoveCustomerDialogState();
}

class _RemoveCustomerDialogState extends State<RemoveCustomerDialog> {
  RemoveCustomerController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: c,
      builder: (context, state, _) {
        if (state.removed) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            Navigator.pop(context, true);
          });
        }

        return LoadingOverlay(
          visible: state.isRemoving,
          child: AlertDialog(
            title: const Text('Excluir'),
            content: Column(
              children: [
                const Text('Tem certeza que deseja excluir este cliente?'),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(state.errorMessage!),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: c.removeCustomer,
                child: const Text('Excluir'),
              ),
            ],
          ),
        );
      },
    );
  }
}
