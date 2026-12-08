import 'dart:convert';

import 'package:business_fortune/models/subcategory_model.dart';
import 'package:http/http.dart' as http;

class SubcategoryService {
  static const String baseUrl = 'https://your-domain.com/api';

  Future<SubcategoryModel> fetchCategoryNews({
    required String slug,
    int pages = 1,
  }) async {
    final uri = Uri.parse(
      'https://bizfortune.com/api/category-news',
    ).replace(queryParameters: {'category': slug, 'pages': pages.toString()});

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Failed to load category news: ${response.statusCode}');
    }

    final Map<String, dynamic> json = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    final result = SubcategoryModel.fromJson(json);

    if (!result.success) {
      throw Exception('Unable to fetch category news');
    }

    return result;
  }
}
