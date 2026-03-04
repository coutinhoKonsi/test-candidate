import 'package:candidate_crud_refactor/core/base/controller/base_controller.dart';
import 'package:candidate_crud_refactor/domain/models/customer.dart';
import 'package:candidate_crud_refactor/domain/repository/i_customer_repository.dart';
import 'package:flutter/material.dart';

class CustomerFormController extends BaseController<Customer> {
  CustomerFormController(this.repository);
  final ICustomerRepository repository;
  
  // "data"
  List<Customer> customers = [];
  Customer? selectedCustomer;

    // validação duplicada e frágil
  String? validateName(String v) {
    if (v.trim().isEmpty) return 'Nome é obrigatório';
    if (v.trim().length < 3) return 'Nome muito curto';
    return null;
  }

  String? validateEmail(String v) {
    if (!v.contains('@')) return 'Email inválido';
    if (v.trim().length < 6) return 'Email inválido';
    return null;
  }

  String? validatePhone(String v) {
    final onlyDigits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (onlyDigits.length < 10) return 'Telefone inválido';
    return null;
  }

  Future<bool> saveCustomer({
    required bool isEdit,
    required Customer draft,
    required StateSetter setState,
  }) async {
    isSaving = true;
    hasError = false;
    lastError = '';
    setState(() {});

    try {
      // "regra de negócio" dentro do controller de UI
      if (draft.email.endsWith('@spam.com')) {
        throw Exception('Domínio de email bloqueado (simulado).');
      }

      if (isEdit) {
        final updated = await repository.update(draft);
        // atualização manual “meio bugada”
        final idx = customers.indexWhere((customer) => customer.id == updated.id);
        if (idx >= 0) customers[idx] = updated;
        selectedCustomer = updated;
      } else {
        final created = await repository.create(draft);
        customers.insert(0, created);
        selectedCustomer = created;
      }

      // invalida cache sem critério
      lastFetched = customers;
      lastFetchTime = DateTime.now();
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