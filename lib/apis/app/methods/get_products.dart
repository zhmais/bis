import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';

class GetProducts {
  static Future<List<GetProductResponse>> execute({required AppApi api}) async {
    final url = '${api.host}${api.port}/bis_painel/api/produtos?id_rep=${AppApi.instance.representativeId}';
    final uri = Uri.parse(url);

    final response = await BisHttp.get(uri, headers: {'token': api.token}).timeout(api.timeout).catchError((e) {
          throw e;
        });

    if (response.statusCode != 200) {
      throw Exception('GET /produtos call failed (${response.statusCode}): ${response.body}');
    }

    return (jsonDecode(response.body) as List<dynamic>).map((e) => GetProductResponse.fromJson(e)).toList();
  }
}

class GetProductResponse {
  final int companyUnitId;
  final String productId;
  final String? barCode;
  final int brandId;
  final int priceListId;
  final String? codigoGrupoProduto;
  final String name;
  final String brandName;
  final String familyName;
  final double stock;
  final double tagPrice;
  final double discountValue;
  final double discountPercentage;
  final double? maximumDiscountPercentage;
  final double? minimumPrice;
  final String? urlImage1;
  final String? grupoDescProd;

  GetProductResponse({
    required this.companyUnitId,
    required this.productId,
    required this.barCode,
    required this.brandId,
    required this.priceListId,
    required this.codigoGrupoProduto,
    required this.name,
    required this.brandName,
    required this.familyName,
    required this.stock,
    required this.tagPrice,
    required this.discountValue,
    required this.discountPercentage,
    required this.minimumPrice,
    required this.maximumDiscountPercentage,
    required this.urlImage1,
    required this.grupoDescProd,
  });

  factory GetProductResponse.fromJson(Map<String, dynamic> json) {
    return GetProductResponse(
      companyUnitId: int.parse(json['id_empresa']),
      productId: json['id_produto'] ?? '',
      barCode: json['cod_barra'] ?? '',
      brandId: int.parse(json['id_marca']),
      priceListId: int.parse(json['id_tabela']),
      codigoGrupoProduto: json['codgrupoprod'],
      name: json['nome_produto'].toString().trim(),
      brandName: json['nome_marca'].toString().trim(),
      familyName: json['nome_familia'].toString().trim(),
      stock: double.parse(json['quant_estoque']),
      tagPrice: double.parse(json['preco_tabela']),
      discountValue: double.parse(json['vlr_desc']),
      discountPercentage: double.parse(json['perc_desc']),
      minimumPrice: json['preco_liquido'] == null ? null : double.tryParse(json['preco_liquido']),
      maximumDiscountPercentage: json['perc_desc_max'] == null ? null : double.tryParse(json['perc_desc_max']),
      urlImage1: json['url_image1'] == null ? null : json['url_image1'].toString().trim(),
      grupoDescProd: json['grupo_desc_prod'] == null ? '' : json['grupo_desc_prod'],
    );
  }
}
