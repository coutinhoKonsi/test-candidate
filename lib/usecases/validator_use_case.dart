class ValidatorUseCase {
  // validação duplicada e frágil
  String? validateName(String v) {
    if (v.trim().isEmpty) return 'Nome é obrigatório';
    if (v.trim().length < 3) return 'Nome muito curto';
    return null;
  }

  String? validateEmail(String v) {
    if (!v.contains('@')) return 'Email inválido';
    if (v.trim().length < 6) return 'Email inválido';
    if (v.endsWith('@spam.com')) return 'Domínio de email bloqueado';
    return null;
  }

  String? validatePhone(String v) {
    final onlyDigits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (onlyDigits.length < 10) return 'Telefone inválido';
    return null;
  }
}
