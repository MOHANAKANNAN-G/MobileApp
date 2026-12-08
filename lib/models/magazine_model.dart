class MagazineResponse {
  final bool success;
  final Pagination pagination;
  final List<YearData> data;

  MagazineResponse({
    required this.success,
    required this.pagination,
    required this.data,
  });

  factory MagazineResponse.fromJson(Map<String, dynamic> json) {
    return MagazineResponse(
      success: json['success'] ?? false,
      pagination: Pagination.fromJson(json['pagination']),
      data: (json['data'] as List).map((e) => YearData.fromJson(e)).toList(),
    );
  }
}

class Pagination {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  Pagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      total: json['total'] ?? 0,
      totalPages: json['total_pages'] ?? 0,
    );
  }
}

class YearData {
  final String year;
  final List<Edition> editions;

  YearData({required this.year, required this.editions});

  factory YearData.fromJson(Map<String, dynamic> json) {
    return YearData(
      year: json['year'] ?? '',
      editions: (json['editions'] as List)
          .map((e) => Edition.fromJson(e))
          .toList(),
    );
  }
}

class Edition {
  final String edition;
  final List<Magazine> magazines;

  Edition({required this.edition, required this.magazines});

  factory Edition.fromJson(Map<String, dynamic> json) {
    return Edition(
      edition: json['edition'] ?? '',
      magazines: (json['magazines'] as List)
          .map((e) => Magazine.fromJson(e))
          .toList(),
    );
  }
}

class Magazine {
  final String magazineId;
  final String title;
  final String month;
  final String year;
  final String type;
  final String image;
  final String url;

  Magazine({
    required this.magazineId,
    required this.title,
    required this.month,
    required this.year,
    required this.type,
    required this.image,
    required this.url,
  });

  factory Magazine.fromJson(Map<String, dynamic> json) {
    return Magazine(
      magazineId: json['magazine_id'] ?? '',
      title: json['title'] ?? '',
      month: json['month'] ?? '',
      year: json['year'] ?? '',
      type: json['type'] ?? '',
      image: json['image'] ?? '',
      url: json['url'] ?? '',
    );
  }
}
