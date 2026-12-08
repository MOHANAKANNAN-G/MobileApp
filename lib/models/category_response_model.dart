class MainCategory {
  final String mainCategory;
  final List<SubCategory> subcategories;

  MainCategory({required this.mainCategory, required this.subcategories});

  factory MainCategory.fromJson(Map<String, dynamic> json) {
    return MainCategory(
      mainCategory: json['main_category']?.toString() ?? '',
      subcategories: (json['subcategories'] as List<dynamic>? ?? [])
          .map((item) => SubCategory.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'main_category': mainCategory,
      'subcategories': subcategories.map((item) => item.toJson()).toList(),
    };
  }
}

class SubCategory {
  final String name;
  final String slug;

  SubCategory({required this.name, required this.slug});

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'slug': slug};
  }
}
