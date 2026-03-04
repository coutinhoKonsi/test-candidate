import 'package:candidate_crud_refactor/core/base/controller/base_controller.dart';
import 'package:candidate_crud_refactor/domain/models/customer.dart';
import 'package:candidate_crud_refactor/domain/repository/i_customer_repository.dart';
import 'package:flutter/material.dart';

class CustomerDetailController extends BaseController {
  CustomerDetailController(this.repository);
  final ICustomerRepository repository;

    List<Customer> customers = [];
  Customer? selectedCustomer;
  
    Future<void> selectCustomer(String id, StateSetter setState) async {
    isLoading = true;
    setState(() {});
    try {
      selectedCustomer = await repository.getById(id);
    } catch (e) {
      hasError = true;
      lastError = e.toString();
    } finally {
      isLoading = false;
      setState(() {});
    }
  }

    Future<bool> deleteSelected(StateSetter setState) async {
    final customer = selectedCustomer;
    if (customer == null) return false;

    isSaving = true;
    setState(() {});

    try {
      await repository.delete(customer.id);
      customers.removeWhere((customer) => customer.id == customer.id);
      selectedCustomer = null;
      return true;
    } catch (e) {
      hasError = true;
      lastError = e.toString();
      return false;
    } finally {
      isSaving = false;
      setState(() {});
    }
  }
}