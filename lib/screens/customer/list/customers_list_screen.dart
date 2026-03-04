import 'package:candidate_crud_refactor/core/router/routes.dart';
import 'package:candidate_crud_refactor/screens/customer/list/customer_list_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../widgets/loading_overlay.dart';

class CustomersListScreen extends StatefulWidget {
  const CustomersListScreen({super.key, required this.controller});
  final CustomerListController controller;

  @override
  State<CustomersListScreen> createState() => _CustomersListScreenState();
}

class _CustomersListScreenState extends State<CustomersListScreen> {
  CustomerListController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    // smell: carregar no init e depender de setState do widget
    WidgetsBinding.instance
        .addPostFrameCallback((_) => controller.load(setState));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      visible: controller.isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Clientes'),
          actions: [
            IconButton(
              onPressed: () async {
                await context.pushNamed(RouteNames.settings);
                // // smell: recarrega sempre
                // controller.load(setState);
              },
              icon: const Icon(Icons.settings),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final ok = await context.pushNamed<bool>(RouteNames.customerForm);
            if (ok == true && mounted) {
              // // smell: recarrega mesmo que já atualizou lista
              // controller.load(setState);
            }
          },
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar por nome/email/telefone',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => controller.onSearchChanged(v, setState),
              ),
            ),
            SwitchListTile(
              value: controller.onlyActive,
              onChanged: (v) => controller.toggleOnlyActive(v, setState),
              title: const Text('Somente ativos'),
            ),
            if (controller.hasError)
              Padding(
                padding: const EdgeInsets.all(12),
                child: MaterialBanner(
                  content: Text(controller.lastError),
                  actions: [
                    TextButton(
                      onPressed: () => controller.clearError(setState),
                      child: const Text('Fechar'),
                    ),
                    TextButton(
                      onPressed: () => controller.load(setState),
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => controller.load(setState),
                child: ListView.separated(
                  itemCount: controller.shownCustomers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final item = controller.shownCustomers[i];
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text('${item.email}\n${item.phone}'),
                      isThreeLine: true,
                      trailing:
                          Icon(item.isActive ? Icons.verified : Icons.block),
                      onTap: () async {
                        final ok = await context.pushNamed<bool>(
                          RouteNames.customerDetails,
                          extra: item.id,
                        );
                        if (ok == true && mounted) {
                          // smell: recarrega de novo
                          controller.load(setState);
                        }
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
