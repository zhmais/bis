import 'dart:convert';
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/bis_http.dart';
import 'package:bis/shared/utils/user_facing_error.dart';

class Recovery {
  static Future<RecoveryResponse> execute(AppApi api, String user) async {
    final url = '${api.host}${api.port}/bis_painel/api/recovery';
    final uri = Uri.parse(url);

    final header = {
      'Content-Type': 'application/json',
    };

    final data = {
      'id_rep': user,
    };

    try {
      final response = await BisHttp.post(uri, headers: header, body: jsonEncode(data)).timeout(api.timeout);

      //Deleta arquivo caso envio seja concluído com sucesso!
      if (response.statusCode == 200) {
        dynamic data = jsonDecode(response.body);
        return RecoveryResponse.fromJson(response.statusCode, data);
      } else if (response.statusCode == 400) {
        dynamic data = jsonDecode(response.body);
        return RecoveryResponse.fromJson(response.statusCode, data);
      } else {
        dynamic data = jsonDecode(response.body);
        return RecoveryResponse.fromJson(response.statusCode, data);
      }
    } catch (e) {
      return RecoveryResponse(
        statusCode: 500,
        success: false,
        message: UserFacingError.message(e, fallback: UserFacingError.recoveryFailed),
      );
    }
  }
}

class RecoveryResponse {
  final int statusCode;
  final bool success;
  final String message;
  RecoveryResponse({
    required this.statusCode,
    required this.success,
    required this.message,
  });

  factory RecoveryResponse.fromJson(int statusCode, dynamic json) {
    final raw = (json['message'] ?? json['mensagem'] ?? '').toString();
    return RecoveryResponse(
      statusCode: statusCode,
      success: json['success'] == true,
      message: UserFacingError.sanitize(raw, fallback: UserFacingError.recoveryFailed)!,
    );
  }
}
