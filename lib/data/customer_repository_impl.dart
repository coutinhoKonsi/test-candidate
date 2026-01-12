import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../domain/entities/customer.dart';
import '../domain/repositories/customer_repository.dart';
import 'fake_api.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl({
    required this.api,
    required this.uuid,
  });

  final FakeApi api;
  final Uuid uuid;

  List<Customer> _customerList = [];

  @override
  Future<void> loadInitialData() async {
    try {
      await _generateDelay();
      _customerList.addAll(api.seedCustomers([]));
    } catch (e, trace) {
      _handleException(exception: e, trace: trace);
      rethrow;
    }
  }

  @override
  Future<List<Customer>> getCustomerList({
    required String query,
    required bool onlyActive,
  }) async {
    try {
      await _generateDelay();

      final q = query.trim().toLowerCase();
      final filtered = _customerList.where((customer) {
        final matchesQ = q.isEmpty ||
            customer.name.toLowerCase().contains(q) ||
            customer.email.toLowerCase().contains(q) ||
            customer.phone.toLowerCase().contains(q);
        final matchesActive = !onlyActive || customer.isActive;
        return matchesQ && matchesActive;
      }).toList();

      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return filtered;
    } catch (e, trace) {
      _handleException(exception: e, trace: trace);
      return [];
    }
  }

  @override
  Future<Customer> getCustomerById({required String id}) async {
    try {
      await _generateDelay();
      return _customerList.firstWhere((c) => c.id == id);
    } catch (e, trace) {
      _handleException(exception: e, trace: trace);
      rethrow;
    }
  }

  @override
  Future<Customer> create({required Customer customer}) async {
    /// da para melhorar e ja mandar o customer pronto, assim nao teria responsabilidade no repository
    try {
      await _generateDelay();
      final newCustomer = Customer(
        id: uuid.v4(),
        name: customer.name,
        email: customer.email,
        phone: customer.phone,
        isActive: customer.isActive,
        createdAt: DateTime.now(),
      );
      _customerList.add(newCustomer);
      return newCustomer.copy();
    } catch (e, trace) {
      _handleException(exception: e, trace: trace);
      rethrow;
    }
  }

  @override
  Future<Customer> update({required Customer customer}) async {
    try {
      await _generateDelay();

      final idx = _customerList.indexWhere((c) => c.id == customer.id);

      if (idx < 0) {
        throw Exception('Cliente não encontrado.');
      }

      /// revisar
      final currentCustomer = _customerList[idx];
      currentCustomer.copyWith(
        name: customer.name,
        email: customer.email,
        phone: customer.phone,
        isActive: customer.isActive,
      );

      return _customerList[idx].copy();
    } catch (e, trace) {
      _handleException(exception: e, trace: trace);
      rethrow;
    }
  }

  @override
  Future<bool> delete({required String id}) async {
    try {
      await _generateDelay();
      _customerList.removeWhere((c) => c.id == id);
      return true;
    } catch (e, trace) {
      _handleException(exception: e, trace: trace);
      rethrow;
    }
  }

  Future<void> _generateDelay() async {
    await api.delay(350);
    api.maybeFail();
  }

  void _handleException(
      {required Object exception, required StackTrace trace}) {
    // substituir por um service de logger para ter observabilidade
    debugPrint('[CustomerAPI]: $exception $trace');
  }
}
