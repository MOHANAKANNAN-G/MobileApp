import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/author_model.dart';

class AuthorService {
  static const String baseUrl = 'https://bizfortune.com/api/author-profile';

  Future<AuthorModel> fetchAuthor({
    required String slug,
    int page = 1,
    int perPage = 10,
  }) async {
    final uri = Uri.parse(baseUrl)
        .replace(queryParameters: {'author': slug, 'page': page.toString()});

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is! Map<String, dynamic> || decoded['status'] != 'success') {
        throw Exception('Invalid API response');
      }

      return AuthorModel.fromJson(decoded);
    }

    throw Exception('API request failed: ${response.statusCode}');
  }
}
