class FeaturedCompany {
  final String id;
  final String name;
  final String issue;
  final String image;
  final String url;

  FeaturedCompany({
    required this.id,
    required this.name,
    required this.issue,
    required this.image,
    required this.url,
  });

  factory FeaturedCompany.fromJson(Map<String, dynamic> json) {
    return FeaturedCompany(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      issue: json['issue']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
    );
  }
}

class FeaturedCompanyResponse {
  final String status;
  final int total;
  final int page;
  final int perPage;
  final int totalPages;
  final List<FeaturedCompany> data;

  FeaturedCompanyResponse({
    required this.status,
    required this.total,
    required this.page,
    required this.perPage,
    required this.totalPages,
    required this.data,
  });

  factory FeaturedCompanyResponse.fromJson(Map<String, dynamic> json) {
    return FeaturedCompanyResponse(
      status: json['status']?.toString() ?? '',
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      perPage: json['per_page'] ?? 15,
      totalPages: json['total_pages'] ?? 1,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => FeaturedCompany.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
