import 'package:candidate_crud_refactor/usecases/load_costumers_use_case.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/customers_controller.dart';
import '../data/customer_repository.dart';
import '../data/fake_api.dart';
import 'customers_list_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// login fake: qualquer coisa entra
class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(text: 'admin@konsi.com');
  final pass = TextEditingController(text: '123456');
  bool loading = false;

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> doLogin() async {
    setState(() => loading = true);
    await Future.delayed(const Duration(milliseconds: 450));
    setState(() => loading = false);

    final repo = CustomerRepository(FakeApi());
    final LoadCustomersUseCase loadCustomers = LoadCustomersUseCase(repo: repo);
    final controller =
        CustomersController(repo, loadCustomers: loadCustomers);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) {
          return MultiProvider(providers: [
            Provider<CustomersController>.value(value: controller),
            Provider<CustomerRespositoryContract>.value(value: repo)
          ], child: CustomersListScreen(controller: controller));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: email,
                decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(
                controller: pass,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Senha')),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : doLogin,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Entrar'),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Obs: login é fake (qualquer coisa entra).'),
          ],
        ),
      ),
    );
  }
}
