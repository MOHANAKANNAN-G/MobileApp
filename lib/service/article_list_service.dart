import 'dart:convert';

import 'package:business_fortune/models/recent_news_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NewsService {
  static const String baseUrl = 'https://bizfortune.com/api/';

  final http.Client _client;

  NewsService({http.Client? client}) : _client = client ?? http.Client();

  Future<NewsApiResponse> fetchNews({
    int page = 1,
    int limit = 10,
    required String newsCategory,
    required String edition,
  }) async {
    late Uri uri;

    if (newsCategory.toLowerCase() == 'latest') {
      uri = Uri.parse(
        '$baseUrl/latest-news',
      ).replace(queryParameters: {'edition': edition, 'page': page.toString()});
    } else if (newsCategory.toLowerCase() == 'sponsored') {
      uri = Uri.parse(
        '$baseUrl/sponsored-news',
      ).replace(queryParameters: {'edition': edition, 'page': page.toString()});
    } else {
      uri = Uri.parse('$baseUrl/all-news').replace(
        queryParameters: {
          'type': newsCategory,
          'edition': edition,
          'page': page.toString(),
          // 'limit': limit.toString(),
        },
      );
    }

    try {
      debugPrint('News API URL: $uri');

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 30));

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;

        final result = NewsApiResponse.fromJson(jsonData);

        if (result.success) {
          return result;
        }

        throw Exception('Failed to fetch news');
      }

      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    } catch (e, stackTrace) {
      debugPrint('Fetch News Error: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  void dispose() {
    _client.close();
  }
}
