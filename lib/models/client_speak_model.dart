class ClientSpeakModel {
  final bool success;
  final int page;
  final int limit;
  final int totalCount;
  final int totalPages;
  final List<ClientSpeak> data;

  ClientSpeakModel({
    required this.success,
    required this.page,
    required this.limit,
    required this.totalCount,
    required this.totalPages,
    required this.data,
  });

  factory ClientSpeakModel.fromJson(Map<String, dynamic> json) {
    return ClientSpeakModel(
      success: json['success'] ?? false,
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      totalCount: json['total_count'] ?? 0,
      totalPages: json['total_pages'] ?? 0,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => ClientSpeak.fromJson(item))
          .toList(),
    );
  }
}

class ClientSpeak {
  final String id;
  final String name;
  final String designation;
  final String company;
  final String comment;
  final String issueName;
  final String image;

  ClientSpeak({
    required this.id,
    required this.name,
    required this.designation,
    required this.company,
    required this.comment,
    required this.issueName,
    required this.image,
  });

  factory ClientSpeak.fromJson(Map<String, dynamic> json) {
    return ClientSpeak(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      designation: json['designation'] ?? '',
      company: json['company'] ?? '',
      comment: json['comment'] ?? '',
      issueName: json['issue_name'] ?? '',
      image: json['image'] ?? '',
    );
  }
}
