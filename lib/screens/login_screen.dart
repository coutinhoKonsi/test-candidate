import 'package:flutter/material.dart';
import '../controllers/customers_controller.dart';
import '../domain/repositories/customer_repository.dart';
import 'customers_list_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.customerRepository,
  });

  final CustomerRepository customerRepository;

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

    final controller = CustomersController(widget.customerRepository);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
          builder: (_) => CustomersListScreen(controller: controller)),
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
