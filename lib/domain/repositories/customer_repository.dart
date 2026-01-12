import '../entities/customer.dart';

abstract class CustomerRepository {
  Future<void> loadInitialData();
  Future<List<Customer>> getCustomerList({
    required String query,
    required bool onlyActive,
  });
  Future<Customer> getCustomerById({required String id});
  Future<Customer> create({required Customer customer});
  Future<Customer> update({required Customer customer});
  Future<bool> delete({required String id});
}
