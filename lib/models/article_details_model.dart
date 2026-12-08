class ArticleResponse {
  final bool success;
  final String message;
  final ArticleModel? data;

  ArticleResponse({required this.success, required this.message, this.data});

  factory ArticleResponse.fromJson(Map<String, dynamic> json) {
    return ArticleResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? ArticleModel.fromJson(json['data']) : null,
    );
  }
}

class ArticleModel {
  final String id;
  final String headline;
  final String title;
  final String image;
  final String date;
  final String author;
  final String category;
  final String htmlContent;
  final String url;

  ArticleModel({
    required this.id,
    required this.headline,
    required this.title,
    required this.image,
    required this.date,
    required this.author,
    required this.category,
    required this.htmlContent,
    required this.url,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id']?.toString() ?? '',
      headline: json['headline'] ?? '',
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      date: json['date'] ?? '',
      author: json['author'] ?? '',
      category: json['category'] ?? '',
      htmlContent: json['content'] ?? '',
      url: json['url'] ?? '',
    );
  }
}
