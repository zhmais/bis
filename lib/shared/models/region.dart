import 'dart:convert';

class Region {
  final int regionId;
  final String name;
  Region({
    required this.regionId,
    required this.name,
  });

  Region copyWith({
    int? regionId,
    String? name,
  }) {
    return Region(
      regionId: regionId ?? this.regionId,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'regionId': regionId,
      'name': name,
    };
  }

  factory Region.fromMap(Map<String, dynamic> map) {
    return Region(
      regionId: map['regionId'],
      name: map['name'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Region.fromJson(String source) => Region.fromMap(json.decode(source));

  @override
  String toString() => 'Region(regionId: $regionId, name: $name)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Region && other.regionId == regionId && other.name == name;
  }

  @override
  int get hashCode => regionId.hashCode ^ name.hashCode;
}
