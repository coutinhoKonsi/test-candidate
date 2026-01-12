import 'dart:math';
import '../domain/entities/customer.dart';

class FakeApi {
  final _rng = Random();

  /// Nao existe try catch nem logs
  /// rever delay
  Future<void> delay([int ms = 450]) async =>
      Future.delayed(Duration(milliseconds: ms));

  // 15% chance de falhar (pra forçar handling refatorável)
  void maybeFail() {
    if (_rng.nextInt(100) < 15) {
      throw Exception('Falha de rede simulada. Tente novamente.');
    }
  }

  List<Customer> seedCustomers(List<Customer> current) {
    if (current.isNotEmpty) return current;
    return List.generate(25, (i) {
      final idx = i + 1;
      return Customer(
        id: 'c$idx',
        name: 'Cliente $idx',
        email: 'cliente$idx@email.com',
        phone:
            '(11) 9${_rng.nextInt(9000) + 1000}-${_rng.nextInt(9000) + 1000}',
        isActive: _rng.nextBool(),
        createdAt: DateTime.now().subtract(Duration(days: _rng.nextInt(300))),
      );
    });
  }
}
