import 'package:candidate_crud_refactor/models/customer_ui.dart';
import 'package:uuid/uuid.dart';
import '../models/customer.dart';
import 'fake_api.dart';

abstract class CustomerRespositoryContract {
  Future<CustomerUI> getById(String id);
  Future<void> delete(String id);
}

class CustomerRepository implements CustomerRespositoryContract {
  final FakeApi api;
  final _uuid = const Uuid();
  final List<Customer> _db = [];

  CustomerRepository(this.api) {
    _db.addAll(api.seedCustomers(_db));
  }

  Future<List<Customer>> list({
    required String query,
    required bool onlyActive,
  }) async {
    await api.delay();
    api.maybeFail();

    final q = query.trim().toLowerCase();
    final filtered = _db.where((c) {
      final matchesQ = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q);
      final matchesActive = !onlyActive || c.isActive;
      return matchesQ && matchesActive;
    }).toList();

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered.map((e) => e.copy()).toList();
  }

  @override
  Future<CustomerUI> getById(String id) async {
    await api.delay(300);
    api.maybeFail();
    final found = _db.firstWhere((c) => c.id == id);
    return CustomerUI.fromDataModel(found);
  }

  Future<Customer> create(Customer input) async {
    await api.delay();
    api.maybeFail();

    final newCustomer = Customer(
      id: _uuid.v4(),
      name: input.name,
      email: input.email,
      phone: input.phone,
      isActive: input.isActive,
      createdAt: DateTime.now(),
    );
    _db.add(newCustomer);
    return newCustomer.copy();
  }

  Future<Customer> update(Customer input) async {
    await api.delay();
    api.maybeFail();

    final idx = _db.indexWhere((c) => c.id == input.id);
    if (idx < 0) throw Exception('Cliente não encontrado.');

    _db[idx]
      ..name = input.name
      ..email = input.email
      ..phone = input.phone
      ..isActive = input.isActive;

    return _db[idx].copy();
  }

  @override
  Future<void> delete(String id) async {
    await api.delay(350);
    api.maybeFail();
    _db.removeWhere((c) => c.id == id);
  }
}
