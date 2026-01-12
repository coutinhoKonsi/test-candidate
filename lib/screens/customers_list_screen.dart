import 'package:flutter/material.dart';
import '../controllers/customers_controller.dart';
import '../widgets/loading_overlay.dart';
import 'customer_detail_screen.dart';
import 'customer_form_screen.dart';
import 'settings_screen.dart';

class CustomersListScreen extends StatefulWidget {
  const CustomersListScreen({super.key, required this.controller});
  final CustomersController controller;

  @override
  State<CustomersListScreen> createState() => _CustomersListScreenState();
}

class _CustomersListScreenState extends State<CustomersListScreen> {
  CustomersController get controller => widget.controller;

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
                await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()));
                // smell: recarrega sempre
                controller.load(setState);
              },
              icon: const Icon(Icons.settings),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final ok = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                  builder: (_) => CustomerFormScreen(
                        controller: controller,
                      )),
            );
            if (ok == true && mounted) {
              // smell: recarrega mesmo que já atualizou lista
              controller.load(setState);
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
              onChanged: (isActive) => controller.toggleOnlyActive(
                isActive: isActive,
                setState: setState,
              ),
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
                  itemCount: controller.customers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final item = controller.customers[i];
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text('${item.email}\n${item.phone}'),
                      isThreeLine: true,
                      trailing:
                          Icon(item.isActive ? Icons.verified : Icons.block),
                      onTap: () async {
                        final ok = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => CustomerDetailScreen(
                              controller: controller,
                              id: item.id,
                            ),
                          ),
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
