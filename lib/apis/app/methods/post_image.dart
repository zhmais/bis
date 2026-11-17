import 'dart:convert';
import 'package:universal_io/io.dart';
import 'dart:typed_data';
import 'package:bis/apis/app/app_api.dart';
import 'package:flutter/foundation.dart';
import 'package:bis/shared/widgets/future_progress_dialog/future_progress_dialog_widget.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';

class PostImage {
  static Future<PostImageResponse> execute(BuildContext context, AppApi api, String idKey, String type, String fileName, String filePath) async {
    await BisHttp.ensureSettingsLoaded();
    final url = '${api.host}${api.port}/bis_painel/api/imagem';
    final uri = BisHttp.withProxyTarget(Uri.parse(url));

    final Uint8List img01Bytes = kIsWeb ? (await BisHttp.get(Uri.parse(filePath))).bodyBytes : await File(filePath).readAsBytes();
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
      http.MultipartFile.fromBytes('file', img01Bytes, filename: fileName),
    );

    request.headers.addAll(headers);
    request.headers.addAll(BisHttp.proxyHeaders());

    try {
      http.StreamedResponse response = await FutureProgressDialogWidget.show(
        context,
        BisHttp.client.send(request).timeout(api.timeout),
      );

      //Deleta arquivo caso envio seja concluído com sucesso!
      if (response.statusCode == 200) {
        if (!kIsWeb) File(filePath).delete();
        return PostImageResponse.parse(response.statusCode, jsonDecode(await response.stream.bytesToString()));
      } else if (response.statusCode == 400) {
        return PostImageResponse.parse(response.statusCode, jsonDecode(await response.stream.bytesToString()));
      } else {
        return PostImageResponse(
          statusCode: response.statusCode,
          status: false,
          message: UserFacingError.fromStatusCode(response.statusCode) ?? UserFacingError.imageSendFailed,
        );
      }
    } catch (e) {
      return PostImageResponse(
        statusCode: 0,
        status: false,
        message: UserFacingError.message(e, fallback: UserFacingError.imageSendFailed),
      );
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
    final success = body['status'] as bool? ?? false;
    return PostImageResponse(
      statusCode: statusCode,
      status: success,
      message: UserFacingError.sanitize(
        body['message']?.toString(),
        fallback: success ? null : UserFacingError.imageSendFailed,
      ),
      details: UserFacingError.sanitize(body['details']?.toString()),
    );
  }
}
