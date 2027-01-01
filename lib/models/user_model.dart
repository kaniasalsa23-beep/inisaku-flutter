class UserModel {
  final String name;
  final String email;
  final String password;
  final String phone;

  const UserModel({
    required this.name,
    required this.email,
    required this.password,
    this.phone = '',
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? password,
    String? phone,
  }) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        password: json['password'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
      );
}
