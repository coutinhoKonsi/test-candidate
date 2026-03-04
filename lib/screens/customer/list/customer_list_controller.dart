import 'dart:async';

import 'package:candidate_crud_refactor/core/base/controller/base_controller.dart';
import 'package:candidate_crud_refactor/domain/models/customer.dart';
import 'package:candidate_crud_refactor/domain/repository/i_customer_repository.dart';
import 'package:flutter/material.dart';

class CustomerListController extends BaseController<Customer> {
CustomerListController(this.repository);
final ICustomerRepository repository;


  bool onlyActive = false;
  String search = '';

  List<Customer> customers = [];
  Customer? selectedCustomer;

    // debounce tosco
  Timer? _debounce;

  void dispose() {
    _debounce?.cancel();
  }

  void onSearchChanged(String v, StateSetter setState) {
    search = v;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      await load(setState);
    });
    setState(() {}); // anti-pattern intencional
  }


  // piora proposital: muda config e recarrega tudo no mesmo método
  Future<void> toggleOnlyActive(bool v, StateSetter setState) async {
    onlyActive = v;
    setState(() {});
    await load(setState);
  }

  void clearError(StateSetter setState) {
    hasError = false;
    lastError = '';
    setState(() {});
  }

    Future<void> load(StateSetter setState) async {
    isLoading = true;
    hasError = false;
    lastError = '';
    setState(() {});

    try {
      // bug/cheiro: cache por tempo, mas a tela também filtra localmente depois
      final now = DateTime.now();
      final canUseCache =
          lastFetchTime != null && now.difference(lastFetchTime!).inSeconds < 10;

      if (canUseCache && lastFetched.isNotEmpty) {
        customers = lastFetched;
      } else {
        customers = await repository.list(query: search, onlyActive: onlyActive);
        lastFetched = customers;
        lastFetchTime = now;
      }

      // filtro duplicado (já filtra no repo)
      if (onlyActive) {
        customers = customers.where((customer) => customer.isActive).toList();
      }

      // ordenação duplicada
      customers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      hasError = true;
      lastError = e.toString();
    } finally {
      isLoading = false;
      setState(() {});
    }
  }
}