class UserModel {
  final String id;
  final String email;
  final String name;
  final String? accessToken;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.accessToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'accessToken': accessToken,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      accessToken: json['accessToken'],
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? accessToken,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      accessToken: accessToken ?? this.accessToken,
    );
  }
}