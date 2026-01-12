class Customer {
  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final bool isActive;
  final DateTime createdAt;

  // copywith
  Customer copy() => Customer(
        id: id,
        name: name,
        email: email,
        phone: phone,
        isActive: isActive,
        createdAt: createdAt,
      );

  Customer copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
