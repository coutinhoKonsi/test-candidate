import 'package:candidate_crud_refactor/domain/models/customer.dart';

abstract class ICustomerRepository {
  Future<List<Customer>> list({required String query, required bool onlyActive});
  Future<Customer> getById(String id);
  Future<Customer> create(Customer input);
  Future<Customer> update(Customer input);
  Future<void> delete(String id);
}