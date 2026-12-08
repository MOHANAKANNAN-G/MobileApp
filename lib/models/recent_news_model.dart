class NewsApiResponse {
  final bool success;
  final String edition;
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final List<RecentNews> data;

  NewsApiResponse({
    required this.success,
    required this.edition,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.data,
  });

  factory NewsApiResponse.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    List<RecentNews> articlesList = list
        .map((i) => RecentNews.fromJson(i))
        .toList();

    return NewsApiResponse(
      success: json['success'] ?? false,
      edition: json['edition'] ?? '',
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['total_pages'] ?? 0,
      data: articlesList,
    );
  }
}

class RecentNews {
  final String id;
  final String headline;
  final String content;
  final String image;
  final String date;
  final String category;
  RecentNews({
    required this.id,
    required this.headline,
    required this.content,
    required this.image,
    required this.date,
    required this.category,
  });

  factory RecentNews.fromJson(Map<String, dynamic> json) {
    return RecentNews(
      id: json['id'] ?? '',
      headline: json['headline'] ?? '',
      content: json['content'] ?? '',
      image: json['image'] ?? '',
      date: json['date'] ?? '',
      category: json['category'] ?? '',
    );
  }
}
