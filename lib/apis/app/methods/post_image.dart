import 'dart:io';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class PostImage {
  static Future<PostImageResponse> execute(BuildContext context, AppApi api, String idCustomer, String fileName, String filePath) async {
    final url = '${api.host}${api.port}/bis_painel/api/imagem';
    final uri = Uri.parse(url);

    //Abre o arquivo
    File file = File(filePath);

    final request = http.MultipartRequest('POST', uri)
      ..headers['token'] = api.token
      ..fields['idcliente'] = idCustomer
      ..fields['filename'] = fileName;

    final picture = await http.MultipartFile.fromPath('file', filePath, contentType: MediaType('image', 'jpeg'));
    request.files.add(picture);

    try {
      final response = await FutureProgressDialogWidget.show(context, request.send().timeout(api.timeout));

      //Deleta arquivo caso envio seja concluído com sucesso!
      if (response.statusCode == 200) {
        file.delete();
      }

      if (![200, 400].contains(response.statusCode)) {
        return PostImageResponse(statusCode: response.statusCode, status: false, message: 'A requisição falhou');
      }

      return PostImageResponse.parse(response.statusCode, await response.stream.bytesToString());
    } catch (e) {
      return PostImageResponse(statusCode: 0, status: false, message: 'A requisição falhou', details: e.toString());
    }
  }
}

class PostImageResponse {
  final int statusCode;
  final bool status;
  final String? message;
  final String? details;
  PostImageResponse({
    required this.statusCode,
    this.status = false,
    this.message,
    this.details,
  });

  factory PostImageResponse.parse(int statusCode, dynamic body) {
    return PostImageResponse(
      statusCode: statusCode,
      status: body['status'] as bool? ?? false,
      message: body['message'] as String?,
      details: body['details'] as String?,
    );
  }
}
