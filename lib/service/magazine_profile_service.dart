import 'dart:convert';

import 'package:business_fortune/models/featured_company_detail_model.dart';
import 'package:http/http.dart' as http;

class MagazineProfileService {
  static const String _baseUrl =
      'https://bizfortune.com/api/featured-company-details?';

  Future<MagazineProfile> fetchProfile(String companyId) async {
    final uri = Uri.parse(_baseUrl)
        .replace(queryParameters: {'company_id': companyId});
    final response = await http.get(uri).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode}');
    }

    final Map<String, dynamic> json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    if (json['status'] != true || json['data'] == null) {
      throw Exception('Failed to fetch magazine profile');
    }

    return MagazineProfile.fromJson(json['data'] as Map<String, dynamic>);
  }
}
