//FIXME: Separar entidade de UI/Dominio de entidade de Data
class Customer {
  final String id;
  String name;
  String email;
  String phone;
  bool isActive;
  DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.isActive,
    required this.createdAt,
  });

  Customer copy() => Customer(
        id: id,
        name: name,
        email: email,
        phone: phone,
        isActive: isActive,
        createdAt: createdAt,
      );
}
