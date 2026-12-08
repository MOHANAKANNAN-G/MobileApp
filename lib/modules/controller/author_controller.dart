import 'package:business_fortune/models/author_model.dart';
import 'package:business_fortune/service/author_service.dart';
import 'package:get/get.dart';

class AuthorController extends GetxController {
  final AuthorService _service = AuthorService();
  String _slug = '';

  final author = Rxn<AuthorModel>();
  final articles = <ArticleModel>[].obs;

  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final errorMessage = ''.obs;

  int currentPage = 1;
  final int perPage = 10;

  Future<void> fetchAuthor(bool refresh, String slug) async {
    if (isLoading.value || isLoadingMore.value) return;
    _slug = slug;

    if (refresh) {
      currentPage = 1;
      hasMore.value = true;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _service.fetchAuthor(
        slug: slug,
        page: currentPage,
        perPage: perPage,
      );

      author.value = result;

      if (refresh || currentPage == 1) {
        articles.assignAll(result.articles);
      } else {
        final existingIds = articles.map((e) => e.id).toSet();

        articles.addAll(
          result.articles.where((item) => !existingIds.contains(item.id)),
        );
      }

      hasMore.value = result.hasMore;
      currentPage = result.page + 1;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) {
      return;
    }

    isLoadingMore.value = true;
    errorMessage.value = '';

    try {
      final result = await _service.fetchAuthor(
        slug: _slug,
        page: currentPage,
        perPage: perPage,
      );

      final existingIds = articles.map((e) => e.id).toSet();

      articles.addAll(
        result.articles.where((item) => !existingIds.contains(item.id)),
      );

      hasMore.value = result.hasMore;
      currentPage = result.page + 1;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoadingMore.value = false;
    }
  }
}
