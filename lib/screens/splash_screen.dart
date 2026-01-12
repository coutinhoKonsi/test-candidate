import 'package:candidate_crud_refactor/data/customer_repository_impl.dart';
import 'package:candidate_crud_refactor/data/fake_api.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../domain/repositories/customer_repository.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final FakeApi api;
  late final Uuid uuid;
  late final CustomerRepository customerRepository;

  @override
  void initState() {
    super.initState();
    api = FakeApi();
    uuid = Uuid();
    customerRepository = CustomerRepositoryImpl(api: api, uuid: uuid);

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (_) => LoginScreen(
                  customerRepository: customerRepository,
                )),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Candidate CRUD', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}
