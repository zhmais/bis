import 'dart:convert';

class DiscountsGroups {
  final int? idEmpresa;
  final String? grupoDescParc;
  final String? grupoDescProd;
  final String? grupoDescRep;
  final double? percDesc;

  DiscountsGroups({
    this.idEmpresa,
    this.grupoDescParc,
    this.grupoDescProd,
    this.grupoDescRep,
    this.percDesc,
  });

  DiscountsGroups copyWith({
    int? idEmpresa,
    String? grupoDescParc,
    String? grupoDescProd,
    String? grupoDescRep,
    double? percDesc,
  }) {
    return DiscountsGroups(
      idEmpresa: idEmpresa ?? this.idEmpresa,
      grupoDescParc: grupoDescParc ?? this.grupoDescParc,
      grupoDescProd: grupoDescProd ?? this.grupoDescProd,
      grupoDescRep: grupoDescRep ?? this.grupoDescRep,
      percDesc: percDesc ?? this.percDesc,
    );
  }

  factory DiscountsGroups.clearFrom(DiscountsGroups discounts) {
    return DiscountsGroups(idEmpresa: discounts.idEmpresa, grupoDescParc: discounts.grupoDescParc, grupoDescProd: discounts.grupoDescProd, grupoDescRep: discounts.grupoDescRep, percDesc: discounts.percDesc);
  }

  Map<String, dynamic> toMap() {
    return {
      'idEmpresa': idEmpresa,
      'grupoDescParc': grupoDescParc,
      'grupoDescProd': grupoDescProd,
      'grupoDescRep': grupoDescRep,
      'percDesc': percDesc,
    };
  }

  factory DiscountsGroups.fromMap(Map<String, dynamic> map) {
    return DiscountsGroups(
      idEmpresa: map['idEmpresa'],
      grupoDescParc: map['grupoDescParc'],
      grupoDescProd: map['grupoDescProd'],
      grupoDescRep: map['grupoDescRep'],
      percDesc: map['percDesc'],
    );
  }

  String toJson() => json.encode(toMap());

  factory DiscountsGroups.fromJson(String source) => DiscountsGroups.fromMap(json.decode(source));

  @override
  String toString() {
    return 'DiscountsGroups(idEmpresa: $idEmpresa, grupoDescParc: $grupoDescParc, grupoDescProd: $grupoDescProd, grupoDescRep: $grupoDescRep, percDesc: $percDesc)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DiscountsGroups && other.idEmpresa == idEmpresa && other.grupoDescParc == grupoDescParc && other.grupoDescProd == grupoDescProd && other.grupoDescRep == grupoDescRep && other.percDesc == percDesc;
  }

  @override
  int get hashCode {
    return idEmpresa.hashCode ^ grupoDescParc.hashCode ^ grupoDescProd.hashCode ^ grupoDescRep.hashCode ^ percDesc.hashCode;
  }
}
