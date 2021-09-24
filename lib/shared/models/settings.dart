import 'dart:convert';

class Settings {
  final String host;
  final String port;
  Settings({
    required this.host,
    required this.port,
  });

  Settings copyWith({
    String? host,
    String? port,
  }) {
    return Settings(
      host: host ?? this.host,
      port: port ?? this.port,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'host': host,
      'port': port,
    };
  }

  factory Settings.fromMap(Map<String, dynamic> map) {
    return Settings(
      host: map['host'],
      port: map['port'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Settings.fromJson(String source) =>
      Settings.fromMap(json.decode(source));

  @override
  String toString() => 'Settings(host: $host, port: $port)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Settings && other.host == host && other.port == port;
  }

  @override
  int get hashCode => host.hashCode ^ port.hashCode;
}
