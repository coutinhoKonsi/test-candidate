import 'package:flutter_test/flutter_test.dart';
import 'package:candidate_crud_refactor/controllers/customers_controller.dart';
import 'package:candidate_crud_refactor/data/repository/customer_repository.dart';
import 'package:candidate_crud_refactor/data/service/fake_api.dart';
import 'package:candidate_crud_refactor/domain/models/customer.dart';

class _NoopApi extends FakeApi {
  @override
  Future<void> delay([int ms = 0]) async {}

  @override
  void maybeFail() {}
}

class _TestRepo extends CustomerRepository {
  _TestRepo(this.data) : super(_NoopApi());

  final List<Customer> data;
  int listCalls = 0;

  @override
  Future<List<Customer>> list({
    required String query,
    required bool onlyActive,
  }) async {
    listCalls++;
    final q = query.trim().toLowerCase();
    final filtered = data.where((c) {
      final matchesQ = q.isEmpty ||
          controller.name.toLowerCase().contains(q) ||
          controller.email.toLowerCase().contains(q) ||
          controller.phone.toLowerCase().contains(q);
      final matchesActive = !onlyActive || controller.isActive;
      return matchesQ && matchesActive;
    }).toList();
    return filtered.map((e) => e.copy()).toList();
  }
}

Customer _customer(
  String id,
  String name, {
  required String email,
  required String phone,
  bool isActive = true,
}) {
  return Customer(
    id: id,
    name: name,
    email: email,
    phone: phone,
    isActive: isActive,
    createdAt: DateTime(2024, 1, 1),
  );
}

void main() {
  test('load should refresh results when the search changes', () async {
    final repo = _TestRepo([
      _customer('1', 'Ana Maria', email: 'ana@test.com', phone: '1199999999'),
      _customer('2', 'Bob', email: 'bob@test.com', phone: '1188888888'),
    ]);
    final controller = CustomersController(repo);

    controller.search = 'ana';
    await controller.load((fn) => fn());
    final firstIds = controller.customers.map((c) => controller.id).toList();

    controller.search = 'bob';
    await controller.load((fn) => fn());
    final secondIds = controller.customers.map((c) => controller.id).toList();

    expect(repo.listCalls, 2);
    expect(secondIds, isNot(equals(firstIds)));
  });

  test('validateEmail should reject emails with spaces', () {
    final controller = CustomersController(_TestRepo([]));
    expect(controller.validateEmail('a@b controller.com'), isNotNull);
  });

  test('validatePhone should reject numbers longer than 11 digits', () {
    final controller = CustomersController(_TestRepo([]));
    expect(controller.validatePhone('119999999999'), isNotNull);
  });
}
