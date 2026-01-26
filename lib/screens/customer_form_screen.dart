import 'package:candidate_crud_refactor/models/customer_ui.dart';
import 'package:candidate_crud_refactor/screens/components/snack_mixin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/customers_controller.dart';
import '../models/customer.dart';
import '../widgets/loading_overlay.dart';

class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, required this.controller, this.editCustomer});

  static MaterialPageRoute<T> route<T>(CustomerUI customer) => MaterialPageRoute<T>(builder: (context) {    
    return CustomerFormScreen(
      controller: context.read<CustomersController>(),
    );
  });

  final CustomersController controller;
  final Customer? editCustomer;

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> with SnackMixin {
  CustomersController get c => widget.controller;

  late final TextEditingController name;
  late final TextEditingController email;
  late final TextEditingController phone;

  bool active = true;
  bool autoValidate = false;

  @override
  void initState() {
    super.initState();
    final e = widget.editCustomer;
    name = TextEditingController(text: e?.name ?? '');
    email = TextEditingController(text: e?.email ?? '');
    phone = TextEditingController(text: e?.phone ?? '');
    active = e?.isActive ?? true;
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() => autoValidate = true);

    final nameErr = c.validateName(name.text);
    final emailErr = c.validateEmail(email.text);
    final phoneErr = c.validatePhone(phone.text);

    if (nameErr != null || emailErr != null || phoneErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(snackError('Corrija os campos'));
      return;
    }

    final isEdit = widget.editCustomer != null;
    final draft = Customer(
      id: widget.editCustomer?.id ?? 'tmp',
      name: name.text.trim(),
      email: email.text.trim(),
      phone: phone.text.trim(),
      isActive: active,
      createdAt: widget.editCustomer?.createdAt ?? DateTime.now(),
    );

    final ok = await c.saveCustomer(isEdit: isEdit, draft: draft, setState: setState);
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(snackError(c.lastError));
    }
  }

  String? showErr(String? err) => autoValidate ? err : null;

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editCustomer != null;

    return LoadingOverlay(
      visible: c.isSaving,
      child: Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'Editar cliente' : 'Novo cliente')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              TextField(
                controller: name,
                decoration: InputDecoration(
                  labelText: 'Nome',
                  errorText: showErr(c.validateName(name.text)),
                ),
                onChanged: (_) => setState(() {}), // smell: rebuild a cada tecla
              ),
              const SizedBox(height: 12),
              TextField(
                controller: email,
                decoration: InputDecoration(
                  labelText: 'Email',
                  errorText: showErr(c.validateEmail(email.text)),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phone,
                decoration: InputDecoration(
                  labelText: 'Telefone',
                  errorText: showErr(c.validatePhone(phone.text)),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: active,
                title: const Text('Ativo'),
                onChanged: (v) => setState(() => active = v),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: save,
                  child: Text(isEdit ? 'Salvar alterações' : 'Criar cliente'),
                ),
              ),
              if (c.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text('Erro: ${c.lastError}'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
