import 'dart:convert';

class UserModel {
  final String representativeId;
  final String token;
  UserModel({
    required this.representativeId,
    required this.token,
  });

  UserModel copyWith({
    String? representativeId,
    String? token,
  }) {
    return UserModel(
      representativeId: representativeId ?? this.representativeId,
      token: token ?? this.token,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'representativeId': representativeId,
      'token': token,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      representativeId: map['representativeId'],
      token: map['token'],
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source));

  @override
  String toString() =>
      'UserModel(representativeId: $representativeId, token: $token)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.representativeId == representativeId &&
        other.token == token;
  }

  @override
  int get hashCode => representativeId.hashCode ^ token.hashCode;
}
