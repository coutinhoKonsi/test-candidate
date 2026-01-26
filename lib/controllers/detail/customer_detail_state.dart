import 'package:candidate_crud_refactor/models/customer_ui.dart';
import 'package:flutter/foundation.dart';

@immutable
class CustomerDetailState {
  const CustomerDetailState({
    required this.isLoading,
    required this.errorMessage,
    required this.customer,
  });

  const CustomerDetailState.loading()
      : isLoading = true,
        errorMessage = null,
        customer = null;

  const CustomerDetailState.loaded(CustomerUI this.customer)
      : isLoading = false,
        errorMessage = null;

  const CustomerDetailState.error(String this.errorMessage)
      : isLoading = false,
        customer = null;

  final bool isLoading;
  final String? errorMessage;
  final CustomerUI? customer;

  @override
  int get hashCode =>
      isLoading.hashCode + errorMessage.hashCode + customer.hashCode;

  @override
  bool operator ==(Object other) {
    if (other is CustomerDetailState) {
      return other.isLoading == isLoading &&
          other.errorMessage == errorMessage &&
          other.customer == customer;
    }

    return false;
  }
}
