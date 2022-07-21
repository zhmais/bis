import 'dart:convert';

class Customer {
  final int? id;
  final int? customerId;
  final int representativeId;
  final int cityId;
  final int? groupId;
  final int? regionId;
  final String socialName;
  final String fantasyName;
  final String? document;
  final String? estateRegistration;
  final String? phone;
  final String? email;
  final String cityName;
  final String uf;
  final String? zipCode;
  final String address;
  final String? addressNumber;
  final String? addressComplement;
  final String neighborhood;
  final String? note;
  final int? priceListCode;
  final bool synced;
  final int? quantTitlesAlert;
  final int? quantTitlesDelay;
  Customer({
    this.id,
    this.customerId,
    required this.representativeId,
    required this.cityId,
    this.groupId,
    this.regionId,
    required this.socialName,
    required this.fantasyName,
    required this.document,
    this.estateRegistration,
    this.phone,
    this.email,
    required this.cityName,
    required this.uf,
    required this.zipCode,
    required this.address,
    required this.addressNumber,
    required this.addressComplement,
    required this.neighborhood,
    required this.note,
    required this.priceListCode,
    required this.synced,
    this.quantTitlesAlert,
    this.quantTitlesDelay,
  });

  Customer copyWith({
    int? id,
    int? customerId,
    int? representativeId,
    int? cityId,
    int? groupId,
    int? regionId,
    String? socialName,
    String? fantasyName,
    String? document,
    String? estateRegistration,
    String? phone,
    String? email,
    String? cityName,
    String? uf,
    String? zipCode,
    String? address,
    String? addressNumber,
    String? addressComplement,
    String? neighborhood,
    String? note,
    int? pticeListId,
    bool? synced,
    int? quantTitlesAlert,
    int? quantTitlesDelay,
  }) {
    return Customer(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      representativeId: representativeId ?? this.representativeId,
      cityId: cityId ?? this.cityId,
      groupId: groupId ?? this.groupId,
      regionId: regionId ?? this.regionId,
      socialName: socialName ?? this.socialName,
      fantasyName: fantasyName ?? this.fantasyName,
      document: document ?? this.document,
      estateRegistration: estateRegistration ?? this.estateRegistration,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      cityName: cityName ?? this.cityName,
      uf: uf ?? this.uf,
      zipCode: zipCode ?? this.zipCode,
      address: address ?? this.address,
      addressNumber: addressNumber ?? this.addressNumber,
      addressComplement: addressComplement ?? this.addressComplement,
      neighborhood: neighborhood ?? this.neighborhood,
      note: note ?? this.note,
      priceListCode: priceListCode ?? this.priceListCode,
      synced: synced ?? this.synced,
      quantTitlesAlert: quantTitlesAlert ?? this.quantTitlesAlert,
      quantTitlesDelay: quantTitlesDelay ?? this.quantTitlesDelay,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'representativeId': representativeId,
      'cityId': cityId,
      'groupId': groupId,
      'regionId': regionId,
      'socialName': socialName,
      'fantasyName': fantasyName,
      'document': document,
      'estateRegistration': estateRegistration,
      'phone': phone,
      'email': email,
      'cityName': cityName,
      'uf': uf,
      'zipCode': zipCode,
      'address': address,
      'addressNumber': addressNumber,
      'addressComplement': addressComplement,
      'neighborhood': neighborhood,
      'note': note,
      'priceListCode': priceListCode,
      'synced': synced ? 1 : 0,
      'quantTitlesAlert': quantTitlesAlert,
      'quantTitlesDelay': quantTitlesDelay,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      customerId: map['customerId'],
      representativeId: map['representativeId'],
      cityId: map['cityId'],
      groupId: map['groupId'],
      regionId: map['regionId'] == 0 ? null : map['regionId'],
      socialName: map['socialName'],
      fantasyName: map['fantasyName'],
      document: map['document'],
      estateRegistration: map['estateRegistration'],
      phone: map['phone'],
      email: map['email'],
      cityName: map['cityName'],
      uf: map['uf'],
      zipCode: map['zipCode'],
      address: map['address'],
      addressNumber: map['addressNumber'],
      addressComplement: map['addressComplement'],
      neighborhood: map['neighborhood'],
      note: map['note'],
      priceListCode: map['priceListCode'],
      synced: map['synced'] == 1,
      quantTitlesAlert: map['quantTitlesAlert'],
      quantTitlesDelay: map['quantTitlesDelay'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Customer.fromJson(String source) => Customer.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Customer(id: $id, customerId: $customerId, representativeId: $representativeId, cityId: $cityId, groupId: $groupId, regionId: $regionId, socialName: $socialName, fantasyName: $fantasyName, document: $document, estateRegistration: $estateRegistration, phone: $phone, email: $email, cityName: $cityName, uf: $uf, zipCode: $zipCode, address: $address, addressNumber: $addressNumber, addressComplement: $addressComplement, neighborhood: $neighborhood, note: $note, priceListCode: $priceListCode, synced: $synced, quantTitlesAlert: $quantTitlesAlert, quantTitlesDelay: $quantTitlesDelay)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Customer && other.id == id && other.customerId == customerId && other.representativeId == representativeId && other.cityId == cityId && other.groupId == groupId && other.regionId == regionId && other.socialName == socialName && other.fantasyName == fantasyName && other.document == document && other.estateRegistration == estateRegistration && other.phone == phone && other.email == email && other.cityName == cityName && other.uf == uf && other.zipCode == zipCode && other.address == address && other.addressNumber == addressNumber && other.addressComplement == addressComplement && other.neighborhood == neighborhood && other.note == note && other.priceListCode == priceListCode && other.synced == synced && other.quantTitlesAlert == quantTitlesAlert && other.quantTitlesDelay == quantTitlesDelay;
  }

  @override
  int get hashCode {
    return id.hashCode ^ customerId.hashCode ^ representativeId.hashCode ^ cityId.hashCode ^ groupId.hashCode ^ regionId.hashCode ^ socialName.hashCode ^ fantasyName.hashCode ^ document.hashCode ^ estateRegistration.hashCode ^ phone.hashCode ^ email.hashCode ^ cityName.hashCode ^ uf.hashCode ^ zipCode.hashCode ^ address.hashCode ^ addressNumber.hashCode ^ addressComplement.hashCode ^ neighborhood.hashCode ^ note.hashCode ^ priceListCode.hashCode ^ synced.hashCode ^ quantTitlesAlert.hashCode ^ quantTitlesDelay.hashCode;
  }
}
