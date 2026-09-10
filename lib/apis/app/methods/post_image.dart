import 'dart:convert';
import 'package:universal_io/io.dart';
import 'dart:typed_data';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PostImage {
  static Future<PostImageResponse> execute(BuildContext context, AppApi api, String idKey, String type, String fileName, String filePath) async {
    final url = '${api.host}${api.port}/bis_painel/api/imagem';
    final uri = Uri.parse(url);

    //Abre o arquivo
    File file = File(filePath);

    Uint8List img01Bytes = await file.readAsBytes();
    String md5bytes = md5.convert(img01Bytes).toString();

    var headers = {'token': api.token};

    var request = http.MultipartRequest('POST', uri);

    request.fields.addAll(
      {
        'id_chave': idKey,
        'tipo': type,
        'filename': fileName,
        'md5': md5bytes,
      },
    );

    request.files.add(
      await http.MultipartFile.fromPath('file', filePath),
    );

    request.headers.addAll(headers);

    try {
      http.StreamedResponse response = await FutureProgressDialogWidget.show(context, request.send().timeout(api.timeout));

      //Deleta arquivo caso envio seja concluído com sucesso!
      if (response.statusCode == 200) {
        file.delete();
        return PostImageResponse.parse(response.statusCode, jsonDecode(await response.stream.bytesToString()));
      } else if (response.statusCode == 400) {
        return PostImageResponse.parse(response.statusCode, jsonDecode(await response.stream.bytesToString()));
      } else {
        return PostImageResponse(statusCode: response.statusCode, status: false, message: 'A requisição falhou');
      }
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
