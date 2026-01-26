import 'package:candidate_crud_refactor/models/customer.dart';
import 'package:flutter/foundation.dart';

@immutable
class CustomerUI {
  const CustomerUI({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.isActive,
    required this.createdAt,
  });

  factory CustomerUI.fromDataModel(Customer customer) => CustomerUI(
        id: customer.id,
        name: customer.name,
        email: customer.email,
        phone: customer.phone,
        isActive: customer.isActive,
        createdAt: customer.createdAt,
      );

  final String id;
  final String name;
  final String email;
  final String phone;
  final bool isActive;
  final DateTime createdAt;

  CustomerUI copyWith({
    String? name,
    String? email,
    String? phone,
    bool? isActive,
  }) =>
      CustomerUI(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      email.hashCode +
      phone.hashCode +
      isActive.hashCode +
      createdAt.hashCode;

  @override
  bool operator ==(Object other) {
    if (other is CustomerUI) {
      return other.id == id &&
          other.name == name &&
          other.email == email &&
          other.phone == phone &&
          other.isActive == isActive &&
          other.createdAt == createdAt;
    }

    return false;
  }
}
