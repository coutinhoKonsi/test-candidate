import 'dart:async';
import 'package:flutter/material.dart';
import '../data/customer_repository.dart';
import '../models/customer.dart';

/// Controller propositalmente mal feito:
/// - mistura estado de UI, regras, validação, timers, cache local
/// - muitos flags
/// - side effects escondidos
/// - métodos grandes
class CustomersController {
  CustomersController(this.repo);

  final CustomerRepository repo;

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
    setState(() {}); // anti-pattern intencional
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
        customers = await repo.list(query: search, onlyActive: onlyActive);
        lastFetched = customers;
        lastFetchTime = now;
      }

      // filtro duplicado (já filtra no repo)
      if (onlyActive) {
        customers = customers.where((c) => c.isActive).toList();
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

  Future<void> selectCustomer(String id, StateSetter setState) async {
    isLoading = true;
    setState(() {});
    try {
      selectedCustomer = await repo.getById(id);
    } catch (e) {
      hasError = true;
      lastError = e.toString();
    } finally {
      isLoading = false;
      setState(() {});
    }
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

  Future<bool> deleteSelected(StateSetter setState) async {
    final c = selectedCustomer;
    if (c == null) return false;

    isSaving = true;
    setState(() {});

    try {
      await repo.delete(c.id);
      customers.removeWhere((x) => x.id == c.id);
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

  SnackBar snack(String msg) => SnackBar(content: Text(msg));
  SnackBar snackError(String msg) => SnackBar(content: Text('Erro: $msg'));
}
