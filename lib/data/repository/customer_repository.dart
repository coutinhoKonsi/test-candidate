import 'package:candidate_crud_refactor/domain/repository/i_customer_repository.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/customer.dart';
import '../service/fake_api.dart';



class CustomerRepository implements ICustomerRepository {
  final FakeApi api;
  final _uuid = const Uuid();
  final List<Customer> _db = [];

  CustomerRepository(this.api) {
    _db.addAll(api.seedCustomers(_db));
  }

  Future<List<Customer>> list({required String query, required bool onlyActive}) async {
    await api.delay();
    api.maybeFail();

    final q = query.trim().toLowerCase();
    final filtered = _db.where((customer) {
      final matchesQ = q.isEmpty ||
          customer.name.toLowerCase().contains(q) ||
          customer.email.toLowerCase().contains(q) ||
          customer.phone.toLowerCase().contains(q);
      final matchesActive = !onlyActive || customer.isActive;
      return matchesQ && matchesActive;
    }).toList();

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered.map((e) => e.copy()).toList();
  }

  Future<Customer> getById(String id) async {
    await api.delay(300);
    api.maybeFail();
    final found = _db.firstWhere((customer) => customer.id == id);
    return found.copy();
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

    final idx = _db.indexWhere((customer) => customer.id == input.id);
    if (idx < 0) throw Exception('Cliente não encontrado.');

    _db[idx]
      ..name = input.name
      ..email = input.email
      ..phone = input.phone
      ..isActive = input.isActive;

    return _db[idx].copy();
  }

  Future<void> delete(String id) async {
    await api.delay(350);
    api.maybeFail();
    _db.removeWhere((customer) => customer.id == id);
  }
}
