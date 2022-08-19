import 'dart:convert';

class AppSettings {
  final String? id;
  final String? host;
  final String? port;
  final bool? loggedIn;
  final String? token;
  final int? representativeId;
  final String? representativeName;
  final double? orderMinimunValue;
  final bool? orderNoteRequired;
  final bool? rejectOutOfStockSale;
  final String? orderShareOption;
  final int? quantityDecimals;
  final bool? isSingleCompany;
  final String? paymentTermDiscountType;
  final int? defaultPriceListCode;
  final String? grupoDescRep;

  AppSettings({
    this.id,
    this.host,
    this.port,
    this.loggedIn,
    this.token,
    this.representativeId,
    this.representativeName,
    this.orderMinimunValue,
    this.orderNoteRequired,
    this.rejectOutOfStockSale,
    this.orderShareOption,
    this.quantityDecimals,
    this.isSingleCompany,
    this.paymentTermDiscountType,
    this.defaultPriceListCode,
    this.grupoDescRep,
  });

  AppSettings copyWith({
    String? id,
    String? host,
    String? port,
    bool? loggedIn,
    String? token,
    int? representativeId,
    String? representativeName,
    double? orderMinimunValue,
    bool? orderNoteRequired,
    bool? rejectOutOfStockSale,
    String? orderShareOption,
    int? quantityDecimals,
    bool? isSingleCompany,
    String? paymentTermDiscountType,
    int? defaultPriceListCode,
    String? grupoDescRep,
  }) {
    return AppSettings(
      id: id ?? this.id,
      host: host ?? this.host,
      port: port ?? this.port,
      loggedIn: loggedIn ?? this.loggedIn,
      token: token ?? this.token,
      representativeId: representativeId ?? this.representativeId,
      representativeName: representativeName ?? this.representativeName,
      orderMinimunValue: orderMinimunValue ?? this.orderMinimunValue,
      orderNoteRequired: orderNoteRequired ?? this.orderNoteRequired,
      rejectOutOfStockSale: rejectOutOfStockSale ?? this.rejectOutOfStockSale,
      orderShareOption: orderShareOption ?? this.orderShareOption,
      quantityDecimals: quantityDecimals ?? this.quantityDecimals,
      isSingleCompany: isSingleCompany ?? this.isSingleCompany,
      paymentTermDiscountType: paymentTermDiscountType ?? this.paymentTermDiscountType,
      defaultPriceListCode: defaultPriceListCode ?? this.defaultPriceListCode,
      grupoDescRep: grupoDescRep ?? this.grupoDescRep,
    );
  }

  factory AppSettings.clearFrom(AppSettings appSettings) {
    return AppSettings(id: appSettings.id, host: appSettings.host, port: appSettings.port, loggedIn: false);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'host': host,
      'port': port,
      'loggedIn': loggedIn ?? false ? 1 : 0,
      'token': token,
      'representativeId': representativeId,
      'representativeName': representativeName,
      'orderMinimunValue': orderMinimunValue,
      'orderNoteRequired': orderNoteRequired ?? false ? 1 : 0,
      'rejectOutOfStockSale': rejectOutOfStockSale ?? false ? 1 : 0,
      'orderShareOption': orderShareOption,
      'quantityDecimals': quantityDecimals,
      'isSingleCompany': isSingleCompany ?? false ? 1 : 0,
      'paymentTermDiscountType': paymentTermDiscountType,
      'defaultPriceListCode': defaultPriceListCode,
      'grupoDescRep': grupoDescRep,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      id: map['id'],
      host: map['host'],
      port: map['port'],
      loggedIn: map['loggedIn'] == 1,
      token: map['token'],
      representativeId: map['representativeId'],
      representativeName: map['representativeName'],
      orderMinimunValue: map['orderMinimunValue'],
      orderNoteRequired: map['orderNoteRequired'] == 1,
      rejectOutOfStockSale: map['rejectOutOfStockSale'] == 1,
      orderShareOption: map['orderShareOption'],
      quantityDecimals: map['quantityDecimals'],
      isSingleCompany: map['isSingleCompany'] == 1,
      paymentTermDiscountType: map['paymentTermDiscountType'],
      defaultPriceListCode: map['defaultPriceListCode'],
      grupoDescRep: map['grupoDescRep'],
    );
  }

  String toJson() => json.encode(toMap());

  factory AppSettings.fromJson(String source) => AppSettings.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AppSettings(id: $id, host: $host, port: $port, loggedIn: $loggedIn, token: $token, representativeId: $representativeId, representativeName: $representativeName, orderMinimunValue: $orderMinimunValue, orderNoteRequired: $orderNoteRequired, rejectOutOfStockSale: $rejectOutOfStockSale, orderShareOption: $orderShareOption, quantityDecimals: $quantityDecimals, isSingleCompany: $isSingleCompany, paymentTermDiscountType: $paymentTermDiscountType, defaultPriceListCode: $defaultPriceListCode, grupoDescRep: $grupoDescRep)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AppSettings && other.id == id && other.host == host && other.port == port && other.loggedIn == loggedIn && other.token == token && other.representativeId == representativeId && other.representativeName == representativeName && other.orderMinimunValue == orderMinimunValue && other.orderNoteRequired == orderNoteRequired && other.rejectOutOfStockSale == rejectOutOfStockSale && other.orderShareOption == orderShareOption && other.quantityDecimals == quantityDecimals && other.isSingleCompany == isSingleCompany && other.paymentTermDiscountType == paymentTermDiscountType && other.defaultPriceListCode == defaultPriceListCode && other.grupoDescRep == grupoDescRep;
  }

  @override
  int get hashCode {
    return id.hashCode ^ host.hashCode ^ port.hashCode ^ loggedIn.hashCode ^ token.hashCode ^ representativeId.hashCode ^ representativeName.hashCode ^ orderMinimunValue.hashCode ^ orderNoteRequired.hashCode ^ rejectOutOfStockSale.hashCode ^ orderShareOption.hashCode ^ quantityDecimals.hashCode ^ isSingleCompany.hashCode ^ paymentTermDiscountType.hashCode ^ defaultPriceListCode.hashCode ^ grupoDescRep.hashCode;
  }
}
