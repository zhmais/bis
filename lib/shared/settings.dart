import 'package:bis/shared/models/app_settings.dart';

class Settings {
  static final Settings instance = Settings._internal();

  factory Settings() {
    return instance;
  }

  Settings._internal();

  // VARS
  String? _host;
  String get host => _host ?? '';

  String? _port;
  String get port => _port ?? '';

  bool? _loggedIn;
  bool get loggedIn => _loggedIn ?? false;

  String? _token;
  String get token => _token ?? '';

  int? _representativeId;
  int? get representativeId => _representativeId;

  String? _representativeName;
  String? get representativeName => _representativeName;

  double? _orderMinimunValue;
  double get orderMinimunValue => _orderMinimunValue ?? 0.0;
  bool get hasOrderMinimunValue => orderMinimunValue > 0.0;

  bool? _orderNoteRequired;
  bool get orderNoteRequired => _orderNoteRequired ?? false;

  bool? _rejectOutOfStockSale;
  bool get rejectOutOfStockSale => _rejectOutOfStockSale ?? false;

  String? _orderShareOption;
  String get orderShareOption => _orderShareOption ?? '';

  int? _quantityDecimals;
  int get quantityDecimals => _quantityDecimals ?? 0;

  int? _currencyDecimals;
  int get currencyDecimals => _currencyDecimals ?? 2;

  bool? _isSingleCompany;
  bool get isSingleCompany => _isSingleCompany ?? false;

  String? _paymentTermDiscountType;
  String get paymentTermDiscountType => _paymentTermDiscountType ?? 'C';

  int? _defaultPriceListCode;
  int get defaultPriceListCode => _defaultPriceListCode ?? 0;

  String? _grupoDescRep;
  String get grupoDescRep => _grupoDescRep ?? '';

  void init(AppSettings settings) => replaceWithAppSettings(settings);

  void replaceWithAppSettings(AppSettings settings) {
    _host = settings.host;
    _port = settings.port;
    _loggedIn = settings.loggedIn;
    _token = settings.token;
    _representativeId = settings.representativeId;
    _representativeName = settings.representativeName;
    _orderMinimunValue = settings.orderMinimunValue;
    _orderNoteRequired = settings.orderNoteRequired;
    _rejectOutOfStockSale = settings.rejectOutOfStockSale;
    _orderShareOption = settings.orderShareOption;
    _quantityDecimals = settings.quantityDecimals;
    _isSingleCompany = settings.isSingleCompany;
    _paymentTermDiscountType = settings.paymentTermDiscountType;
    _defaultPriceListCode = settings.defaultPriceListCode;
    _grupoDescRep = settings.grupoDescRep;
  }

  void updateWith({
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
    _host = host ?? _host;
    _port = port ?? _port;
    _loggedIn = loggedIn ?? _loggedIn;
    _token = token ?? _token;
    _representativeId = representativeId ?? _representativeId;
    _representativeName = representativeName ?? _representativeName;
    _orderMinimunValue = orderMinimunValue ?? _orderMinimunValue;
    _orderNoteRequired = orderNoteRequired ?? _orderNoteRequired;
    _rejectOutOfStockSale = rejectOutOfStockSale = _rejectOutOfStockSale;
    _orderShareOption = orderShareOption ?? _orderShareOption;
    _quantityDecimals = quantityDecimals ?? _quantityDecimals;
    _isSingleCompany = isSingleCompany ?? _isSingleCompany;
    _paymentTermDiscountType = paymentTermDiscountType ?? _paymentTermDiscountType;
    _defaultPriceListCode = defaultPriceListCode ?? _defaultPriceListCode;
    _grupoDescRep = grupoDescRep ?? _grupoDescRep;
  }
}
