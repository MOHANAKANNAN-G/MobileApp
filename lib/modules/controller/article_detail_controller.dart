import 'package:business_fortune/models/article_details_model.dart';
import 'package:business_fortune/service/article_detail_service.dart';
import 'package:get/get.dart';

class ArticleController extends GetxController {
  final ArticleService _service = ArticleService();

  final Rxn<ArticleModel> article = Rxn<ArticleModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchArticle(String id) async {
    isLoading.value = true;
    errorMessage.value = '';
    article.value = null;
    try {
      article.value = await _service.fetchArticleById(id: id, edition: "usa");
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}
