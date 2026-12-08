class AuthorModel {
  final String name;
  final String slug;
  final String designation;
  final String about;
  final int page;
  final int perPage;
  final int totalArticles;
  final bool hasMore;
  final List<ArticleModel> articles;

  AuthorModel({
    required this.name,
    required this.slug,
    required this.designation,
    required this.about,
    required this.page,
    required this.perPage,
    required this.totalArticles,
    required this.hasMore,
    required this.articles,
  });

  factory AuthorModel.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>? ?? {};

    return AuthorModel(
      name: author['name']?.toString() ?? '',
      slug: author['slug']?.toString() ?? '',
      designation: author['designation']?.toString() ?? '',
      about: author['about']?.toString() ?? '',
      page: (json['page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 10,
      totalArticles: (json['total_articles'] as num?)?.toInt() ?? 0,
      hasMore: json['has_more'] == true,
      articles: (json['articles'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                ArticleModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }
}

class ArticleModel {
  final String id;
  final String headline;
  final String author;
  final String image;
  final String url;
  final String date;
  final String category;

  ArticleModel({
    required this.id,
    required this.headline,
    required this.author,
    required this.image,
    required this.url,
    required this.date,
    required this.category,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id']?.toString() ?? '',
      headline: json['headline']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
    );
  }
}
