import 'package:candidate_crud_refactor/controllers/remove/remove_customer_state.dart';
import 'package:candidate_crud_refactor/data/customer_repository.dart';
import 'package:flutter/foundation.dart';

class RemoveCustomerController extends ValueNotifier<RemoveCustomerState> {
  RemoveCustomerController({
    required String id,
    required CustomerRespositoryContract repository,
  })  : _id = id,
        _repository = repository,
        super(const RemoveCustomerState.initial());

  final String _id;
  final CustomerRespositoryContract _repository;

  Future<void> removeCustomer() async {
    try {
      value = const RemoveCustomerState.removing();

      await _repository.delete(_id);

      value = const RemoveCustomerState.removed();
    } catch (e) {
      value = RemoveCustomerState.error(e.toString());
    }
  }
}
