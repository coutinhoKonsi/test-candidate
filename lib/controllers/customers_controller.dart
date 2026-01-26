import 'dart:async';
import 'package:candidate_crud_refactor/usecases/load_costumers_use_case.dart';
import 'package:flutter/material.dart';
import '../data/customer_repository.dart';
import '../models/customer.dart';

/// Controller propositalmente mal feito:
/// - mistura estado de UI, regras, validação, timers, cache local
/// - muitos flags
/// - side effects escondidos
/// - métodos grandes
class CustomersController {
  CustomersController(CustomerRepository repo, {required this.loadCustomers})
      : repo = repo;

  final CustomerRepository repo;
  final LoadCustomersUseCase loadCustomers;

  // "UI state"
  bool isLoading = false;
  bool isSaving = false;
  bool onlyActive = false;
  bool hasError = false;
  String lastError = '';
  String search = '';
  int selectedTab = 0;

  // "data"
  List<Customer> customers = [];
  Customer? selectedCustomer;

  // "cache ruim"
  List<Customer> lastFetched = [];
  DateTime? lastFetchTime;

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
  }

  Future<void> load(StateSetter setState) async {
    isLoading = true;
    hasError = false;
    lastError = '';
    setState(() {});

    try {
      // FIXME: Verify cache
      customers = await loadCustomers(
        onlyActive: onlyActive,
        searchQuery: search,
      );
    } catch (e) {
      hasError = true;
      lastError = e.toString();
    } finally {
      isLoading = false;
      setState(() {});
    }
  }

  //TODO: Move to another controller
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
        final updated = await repo.update(draft);
        // atualização manual “meio bugada”
        final idx = customers.indexWhere((c) => c.id == updated.id);
        if (idx >= 0) customers[idx] = updated;
        selectedCustomer = updated;
      } else {
        final created = await repo.create(draft);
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

}
