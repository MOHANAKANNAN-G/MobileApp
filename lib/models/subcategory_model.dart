class SubcategoryModel {
  final bool success;
  final String category;
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final List<NewsModel> data;

  SubcategoryModel({
    required this.success,
    required this.category,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.data,
  });

  factory SubcategoryModel.fromJson(Map<String, dynamic> json) {
    return SubcategoryModel(
      success: json['success'] == true,
      category: json['category']?.toString() ?? '',
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['total_pages'] ?? 1,
      data: (json['data'] as List? ?? [])
          .map((item) => NewsModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}

class NewsModel {
  final String id;
  final String headline;
  final String image;
  final String url;
  final String date;
  final String category;
  final String author;

  NewsModel({
    required this.id,
    required this.headline,
    required this.image,
    required this.url,
    required this.date,
    required this.category,
    required this.author,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: json['id'] ?? "",
      headline: _decodeHtml(json['headline']?.toString() ?? ''),
      image: json['image']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
    );
  }

  static String _decodeHtml(String value) {
    return value
        .replaceAll('&rsquo;', '’')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}
