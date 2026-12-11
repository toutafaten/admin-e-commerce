class AdminModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String token;

  AdminModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.token,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      token: json['token'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'token': token,
    };
  }
}