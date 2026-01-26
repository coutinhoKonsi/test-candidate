import 'package:candidate_crud_refactor/controllers/detail/customer_detail_state.dart';
import 'package:candidate_crud_refactor/data/customer_repository.dart';
import 'package:flutter/foundation.dart';

class CustomerDetailController extends ValueNotifier<CustomerDetailState> {
  CustomerDetailController({
    required String id,
    required CustomerRespositoryContract repository,
  })  : this._id = id,
        this._repository = repository,
        super(const CustomerDetailState.loading());

  final String _id;
  final CustomerRespositoryContract _repository;

  Future<void> loadCustomer() async {
    try {
      final customer = await _repository.getById(_id);
      value = CustomerDetailState.loaded(customer);
    } on Exception catch (e) {
      value = CustomerDetailState.error(e.toString());
    }
  }
}
