import 'dart:convert';

class UserModel {
  final String name;
  final String token;
  UserModel({
    required this.name,
    required this.token,
  });

  UserModel copyWith({
    String? name,
    String? token,
  }) {
    return UserModel(
      name: name ?? this.name,
      token: token ?? this.token,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'token': token,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name'],
      token: map['token'],
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source));

  @override
  String toString() => 'UserModel(name: $name, token: $token)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel && other.name == name && other.token == token;
  }

  @override
  int get hashCode => name.hashCode ^ token.hashCode;
}
