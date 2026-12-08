import 'dart:convert';

import 'package:business_fortune/models/article_details_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ArticleService {
  static const String baseUrl = 'https://bizfortune.com/api/news-details';

  Future<ArticleModel> fetchArticleById({
    required String id,
    required String edition,
  }) async {
    final uri = Uri.parse(baseUrl)
        .replace(queryParameters: {'id': id, 'new_edition': edition});

    try {
      debugPrint('========== FETCH ARTICLE ==========');
      debugPrint('Request URL: $uri');
      debugPrint('Article ID: $id');
      debugPrint('Edition: $edition');

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 30));

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;

        final result = ArticleResponse.fromJson(jsonData);

        debugPrint('API Success: ${result.success}');
        debugPrint('API Message: ${result.message}');

        if (result.success && result.data != null) {
          debugPrint('Article fetched successfully');
          return result.data!;
        }

        final message = result.message.isNotEmpty
            ? result.message
            : 'Article not found';

        debugPrint('API Error: $message');
        throw Exception(message);
      }

      debugPrint('HTTP Error: ${response.statusCode}');
      debugPrint('Error Response: ${response.body}');

      throw Exception('Failed to load article. Status: ${response.statusCode}');
    } on FormatException catch (e, stackTrace) {
      debugPrint('JSON Parse Error: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    } on Exception catch (e, stackTrace) {
      debugPrint('Request Exception: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('Unexpected Error: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    } finally {
      debugPrint('========== END FETCH ARTICLE ==========');
    }
  }
}
