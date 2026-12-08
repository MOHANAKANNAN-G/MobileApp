import 'dart:convert';

import 'package:business_fortune/models/category_response_model.dart';
import 'package:business_fortune/models/client_speak_model.dart';
import 'package:business_fortune/models/featured_company.dart';
import 'package:business_fortune/models/magazine_model.dart';
import 'package:business_fortune/models/recent_news_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomeService {
  static const String baseUrl = 'https://bizfortune.com/api/';
  Future<List<MainCategory>> getCategories() async {
    final Uri url = Uri.parse('$baseUrl/category');
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        if (json['success'] != true) {
          throw Exception(
            json['message']?.toString() ?? 'Unable to load categories',
          );
        }
        final List<dynamic> data = json['data'] as List<dynamic>? ?? [];
        return data
            .whereType<Map<String, dynamic>>()
            .map((item) => MainCategory.fromJson(item))
            .toList();
      }
      throw Exception('Server returned ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  Future<NewsApiResponse> fetchArticles() async {
    final response = await http.get(
      Uri.parse("$baseUrl/latest-news?edition=usa&page=1"),
    );
    if (response.statusCode == 200) {
      return NewsApiResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to load articles (Status: ${response.statusCode})',
      );
    }
  }

  Future<NewsApiResponse> fetchSponsoredNews() async {
    final response = await http.get(
      Uri.parse("$baseUrl/sponsored-news?edition=usa&page=1"),
    );
    if (response.statusCode == 200) {
      return NewsApiResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to load articles (Status: ${response.statusCode})',
      );
    }
  }

  Future<MagazineResponse> fetchMagazines({
    String? year,
    String? edition,
    String? type,
    String? month,
  }) async {
    final queryParameters = <String, String>{};

    if (year != null && year.isNotEmpty) {
      queryParameters['year'] = year;
    }

    if (edition != null && edition.isNotEmpty) {
      queryParameters['edition'] = edition;
    }

    if (type != null && type.isNotEmpty) {
      queryParameters['type'] = type.toLowerCase();
    }

    if (month != null && month.isNotEmpty) {
      queryParameters['month'] = month.toLowerCase();
    }

    final uri = Uri.parse('$baseUrl/latest-magazine')
        .replace(queryParameters: queryParameters);

    debugPrint('Magazine API: $uri');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return MagazineResponse.fromJson(jsonDecode(response.body));
    }

    throw Exception('Failed to load magazines: ${response.statusCode}');
  }

  Future<NewsApiResponse> fetchBaseApi(String news) async {
    final response = await http.get(
      Uri.parse("$baseUrl/all-news?type=$news&edition=usa&page=1"),
    );
    if (response.statusCode == 200) {
      return NewsApiResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to load articles (Status: ${response.statusCode})',
      );
    }
  }

  Future<FeaturedCompanyResponse> fetchFeaturedCompanies({int page = 1}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/featured-companies?page=$page'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);

      return FeaturedCompanyResponse.fromJson(jsonData);
    } else {
      throw Exception('Failed to load featured companies');
    }
  }

  Future<ClientSpeakModel> getClientSpeak({
    int page = 1,
    int limit = 10,
  }) async {
    final uri = Uri.parse('$baseUrl/client-speak?page=$page&limit=$limit');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);

      return ClientSpeakModel.fromJson(jsonData);
    } else {
      throw Exception('Failed to load testimonials: ${response.statusCode}');
    }
  }
}
