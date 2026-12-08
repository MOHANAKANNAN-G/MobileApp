import 'package:business_fortune/models/subcategory_model.dart';
import 'package:business_fortune/service/subcategory_service.dart';
import 'package:get/get.dart';

class SubcategoryController extends GetxController {
  SubcategoryController({required this.slug});

  final String slug;
  final SubcategoryService _service = SubcategoryService();

  final RxList<NewsModel> newsList = <NewsModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;

  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNews();
  }

  Future<void> fetchNews({int page = 1}) async {
    if (isLoading.value || isLoadingMore.value) return;

    if (page == 1) {
      isLoading.value = true;
      errorMessage.value = '';
    } else {
      if (page > totalPages.value) return;
      isLoadingMore.value = true;
    }

    try {
      final result = await _service.fetchCategoryNews(slug: slug, pages: page);

      if (page == 1) {
        newsList.assignAll(result.data);
      } else {
        final existingIds = newsList.map((news) => news.id).toSet();

        newsList.addAll(
          result.data.where((news) => !existingIds.contains(news.id)),
        );
      }

      currentPage.value = result.page;
      totalPages.value = result.totalPages;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> refreshNews() async {
    await fetchNews(page: 1);
  }

  Future<void> loadMore() async {
    if (currentPage.value < totalPages.value) {
      await fetchNews(page: currentPage.value + 1);
    }
  }

  String get title {
    if (slug.isEmpty) return 'News';

    return slug
        .split('-')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}
