import 'dart:async';

import 'package:candidate_crud_refactor/data/customer_repository.dart';
import 'package:candidate_crud_refactor/models/customer.dart';

class LoadCustomersUseCase {
  const LoadCustomersUseCase({required this.repo});

  final CustomerRepository repo;

  FutureOr<List<Customer>> call({
    required bool onlyActive,
    required String searchQuery,
  }) async {
    try {
      final result = await repo.list(query: searchQuery, onlyActive: onlyActive);

      return result;
    } on Exception catch (_) {
      return [];
    }
  }
}
