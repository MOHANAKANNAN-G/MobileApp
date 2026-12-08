import 'package:business_fortune/service/article_list_service.dart';
import 'package:business_fortune/models/recent_news_model.dart';
import 'package:get/get.dart';

class NewsController extends GetxController {
  final String category;
  final NewsService service;

  NewsController({required this.category, NewsService? service})
    : service = service ?? NewsService();

  final RxList<RecentNews> articles = <RecentNews>[].obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxString searchQuery = ''.obs;

  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxInt pageLimit = 10.obs;
  final RxInt totalArticles = 0.obs;

  List<RecentNews> get filteredArticles {
    final query = searchQuery.value.trim().toLowerCase();

    if (query.isEmpty) {
      return articles.toList();
    }

    return articles.where((article) {
      return article.headline.toLowerCase().contains(query) ||
          article.content.toLowerCase().contains(query) ||
          article.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchNews();
  }

  Future<void> fetchNews({int page = 1}) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await service.fetchNews(
        page: page,
        limit: pageLimit.value,
        newsCategory: category,
        edition: 'usa',
      );

      if (!result.success) {
        throw Exception('Unable to load articles');
      }

      articles.assignAll(result.data);

      currentPage.value = result.page;
      pageLimit.value = result.limit;
      totalArticles.value = result.total;
      totalPages.value = result.totalPages < 1 ? 1 : result.totalPages;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void search(String value) {
    searchQuery.value = value;
  }

  Future<void> nextPage() async {
    if (!isLoading.value && currentPage.value < totalPages.value) {
      await fetchNews(page: currentPage.value + 1);
    }
  }

  Future<void> previousPage() async {
    if (!isLoading.value && currentPage.value > 1) {
      await fetchNews(page: currentPage.value - 1);
    }
  }

  Future<void> goToPage(int page) async {
    if (!isLoading.value &&
        page >= 1 &&
        page <= totalPages.value &&
        page != currentPage.value) {
      await fetchNews(page: page);
    }
  }

  Future<void> refreshNews() async {
    await fetchNews(page: 1);
  }

  @override
  void onClose() {
    service.dispose();
    super.onClose();
  }
}
