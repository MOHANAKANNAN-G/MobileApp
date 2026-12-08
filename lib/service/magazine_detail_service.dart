import 'dart:convert';

import 'package:business_fortune/models/magazine_detail_controller.dart';
import 'package:http/http.dart' as http;

class MagazineService {
  Future<MagazineDetails> getMagazineDetails({
    String profileId = '2021',
  }) async {
    final uri = Uri.https('bizfortune.com', '/api/magazine-profile-details', {
      'profile_id': profileId,
    });

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode}');
    }

    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    final result = MagazineDetailsResponse.fromJson(json);

    if (!result.status || result.data == null) {
      throw Exception('Unable to load magazine details');
    }

    return result.data!;
  }
}
