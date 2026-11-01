import 'dart:convert';

import 'package:http/http.dart' as http;

extension StatusCheck on http.Response {
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

abstract class ServiceClass<T> {
  static const String apiBaseUrl = 'https://ummahapi.com';

  static const String apiKey = 'umh_5b25c3bb62071f4d0a2740c3a9e6c419a3abe216';

  String get apiUrl;

  T parse(dynamic data);

  String get url => '$apiBaseUrl/$apiUrl';

  Future<T> fetch({String endPoint = ''}) async {
    final uri = Uri.parse(endPoint.isEmpty ? url : '$url/$endPoint');

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        if (apiKey.isNotEmpty) 'X-API-Key': apiKey,
      },
    );

    if (!response.isSuccess) {
      throw Exception('Server error: ${response.statusCode}');
    }

    final body =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception('API ne success nahi diya');
    }

    return parse(body['data']);
  }
}
