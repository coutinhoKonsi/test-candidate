class RemoveCustomerState {
  const RemoveCustomerState({
    required this.isRemoving,
    required this.errorMessage,
    required this.removed,
  });

  const RemoveCustomerState.initial()
      : isRemoving = false,
        errorMessage = null,
        removed = false;

  const RemoveCustomerState.removing()
      : isRemoving = true,
        errorMessage = null,
        removed = false;

  const RemoveCustomerState.error(String this.errorMessage)
      : isRemoving = false,
        removed = false;

  const RemoveCustomerState.removed()
      : isRemoving = false,
        errorMessage = null,
        removed = true;

  final bool isRemoving;
  final String? errorMessage;
  final bool removed;

  @override
  int get hashCode {
    return Object.hash(
      isRemoving,
      errorMessage,
      removed,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is! RemoveCustomerState) return false;

    return other.isRemoving == isRemoving &&
        other.errorMessage == errorMessage &&
        other.removed == removed;
  }
}
