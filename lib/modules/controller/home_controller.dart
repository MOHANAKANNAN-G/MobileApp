import 'package:business_fortune/models/category_response_model.dart';
import 'package:business_fortune/models/client_speak_model.dart';
import 'package:business_fortune/models/featured_company.dart';
import 'package:business_fortune/models/magazine_model.dart';
import 'package:business_fortune/models/recent_news_model.dart';
import 'package:business_fortune/service/home_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class HomeController extends GetxController {
  final ScrollController scrollController = ScrollController();
  final isBottomBarVisible = true.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  double _lastScrollOffset = 0;
  final HomeService homeService = HomeService();
  final RxList<MainCategory> categories = <MainCategory>[].obs;
  final RxBool isCategoriesLoading = false.obs;
  final RxBool isRecentNewsLoading = false.obs;
  final RxBool isSponsoredNewsLoading = false.obs;
  final RxBool isLatestMagazineLoading = false.obs;
  final RxBool isBaseApiLoading = false.obs;
  final RxString baseError = ''.obs;
  final RxString sponsoredError = ''.obs;
  final RxString magazineError = ''.obs;
  final RxString categoryError = ''.obs;
  final RxList<RecentNews> recentNews = <RecentNews>[].obs;
  final RxList<RecentNews> sponsoredNews = <RecentNews>[].obs;
  final RxList<RecentNews> topNews = <RecentNews>[].obs;
  final RxList<RecentNews> technologyNews = <RecentNews>[].obs;
  final RxList<RecentNews> recommendedNews = <RecentNews>[].obs;
  final RxList<RecentNews> businessNews = <RecentNews>[].obs;
  final RxList<RecentNews> featuredNews = <RecentNews>[].obs;
  final RxList<RecentNews> highlightedNews = <RecentNews>[].obs;
  final RxList<Magazine> magazineNews = <Magazine>[].obs;
  int currentPage = 1;
  int totalPages = 1;
  final featuredCompanies = <FeaturedCompany>[].obs;
  final isFeaturedCompaniesLoading = false.obs;
  final featuredCompaniesError = ''.obs;
  final clientSpeak = <ClientSpeak>[].obs;
  int featuredCompanyCurrentPage = 1;
  int featuredCompanyTotalPages = 1;
  String selectedYear = '2026';
  String selectedType = 'Yearly';
  String selectedMonth = 'All Months';
  final String apiEdition = 'us';
  final List<String> years = ['2026', '2025', '2024', '2023'];
  final List<String> types = ['Monthly', 'Yearly'];
  final List<String> months = [
    'All Months',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  @override
  void onInit() {
    super.onInit();
    getCategories();
    getLatestnews();
    getSponsoredNews();
    getBaseApi();
    getLatestMagazine();
    getFeaturedCompanies();
    getTestimonials();

    scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final currentOffset = scrollController.offset;

    if (currentOffset <= 10) {
      isBottomBarVisible.value = true;
      _lastScrollOffset = currentOffset;
      return;
    }

    if (currentOffset > _lastScrollOffset) {
      isBottomBarVisible.value = false;
    }

    if (currentOffset < _lastScrollOffset) {
      isBottomBarVisible.value = true;
    }

    _lastScrollOffset = currentOffset;
  }

  @override
  void onClose() {
    scrollController.removeListener(_handleScroll);
    scrollController.dispose();
    super.onClose();
  }

  Future<void> getCategories() async {
    try {
      isCategoriesLoading.value = true;
      categoryError.value = '';
      final List<MainCategory> result = await homeService.getCategories();
      categories.assignAll(result);
    } catch (e) {
      categoryError.value = e.toString();

      print('Category API Error: $e');
    } finally {
      isCategoriesLoading.value = false;
    }
  }

  Future<void> getLatestnews() async {
    try {
      isRecentNewsLoading.value = true;
      categoryError.value = '';
      final NewsApiResponse result = await homeService.fetchArticles();
      recentNews.assignAll(result.data);
      currentPage = result.page;
      totalPages = result.totalPages;
      debugPrint(">>>>>>$result");
    } catch (e) {
      categoryError.value = e.toString();
      categories.clear();
      debugPrint('Category API Error: $e');
    } finally {
      isRecentNewsLoading.value = false;
    }
  }

  Future<void> getSponsoredNews() async {
    try {
      isSponsoredNewsLoading.value = true;
      sponsoredError.value = '';
      final NewsApiResponse result = await homeService.fetchSponsoredNews();
      sponsoredNews.assignAll(result.data);
      currentPage = result.page;
      totalPages = result.totalPages;
      debugPrint(">>>>>>$result");
      debugPrint("$currentPage");
    } catch (e) {
      sponsoredError.value = e.toString();
      sponsoredNews.clear();
      debugPrint('Category API Error: $e');
    } finally {
      isSponsoredNewsLoading.value = false;
    }
  }

  Future<void> getTestimonials({bool loadMore = false}) async {
    if (isLoading.value) return;

    if (loadMore) {
      if (currentPage >= totalPages) return;
      currentPage++;
    } else {
      currentPage = 1;
    }

    try {
      isLoading.value = true;

      final response = await homeService.getClientSpeak(
        page: currentPage,
        limit: 10,
      );

      if (response.success == true) {
        totalPages = response.totalPages;

        if (loadMore) {
          clientSpeak.addAll(response.data);
        } else {
          clientSpeak.assignAll(response.data);
        }
      } else {
        Get.snackbar('Error', 'Failed to load testimonials');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getLatestMagazine({
    String? year,
    String? edition,
    String? type,
    String? month,
  }) async {
    try {
      isLatestMagazineLoading.value = true;
      magazineError.value = '';

      final MagazineResponse result = await homeService.fetchMagazines(
        year: year,
        edition: edition,
        type: type,
        month: month,
      );

      if (result.data.isNotEmpty) {
        final magazines = result.data
            .expand((yearData) => yearData.editions)
            .expand((editionData) => editionData.magazines)
            .toList();

        magazineNews.assignAll(magazines);
      } else {
        magazineNews.clear();
      }

      debugPrint('Magazines loaded: ${magazineNews.length}');
    } catch (e) {
      magazineError.value = e.toString();
      magazineNews.clear();

      debugPrint('Magazine API Error: $e');
    } finally {
      isLatestMagazineLoading.value = false;
    }
  }

  Future<void> getBaseApi() async {
    try {
      isBaseApiLoading.value = true;
      baseError.value = '';

      final results = await Future.wait([
        homeService.fetchBaseApi("top"),
        homeService.fetchBaseApi("recom"),
        homeService.fetchBaseApi("business"),
        homeService.fetchBaseApi("featured"),
        homeService.fetchBaseApi("highlighted"),
        homeService.fetchBaseApi("technology"),
      ]);

      final topNewsResponse = results[0];
      final recommendNewsResponse = results[1];
      final businessNewsResponse = results[2];
      final featuredNewsResponse = results[3];
      final highlightedNewsResponse = results[4];
      final technologyNewsResponse = results[5];

      topNews.assignAll(topNewsResponse.data);
      recommendedNews.assignAll(recommendNewsResponse.data);
      businessNews.assignAll(businessNewsResponse.data);
      featuredNews.assignAll(featuredNewsResponse.data);
      highlightedNews.assignAll(highlightedNewsResponse.data);
      technologyNews.assignAll(technologyNewsResponse.data);

      currentPage = topNewsResponse.page;
      totalPages = topNewsResponse.totalPages;
    } catch (e) {
      baseError.value = e.toString();
      topNews.clear();
      recommendedNews.clear();
      businessNews.clear();
      featuredNews.clear();
      highlightedNews.clear();
      technologyNews.clear();

      debugPrint('Base API Error: $e');
    } finally {
      isBaseApiLoading.value = false;
    }
  }

  Future<void> getFeaturedCompanies({int page = 1}) async {
    try {
      isFeaturedCompaniesLoading.value = true;
      featuredCompaniesError.value = '';

      final response = await homeService.fetchFeaturedCompanies(page: page);

      if (page == 1) {
        featuredCompanies.assignAll(response.data);
      } else {
        featuredCompanies.addAll(response.data);
      }

      featuredCompanyCurrentPage = response.page;
      featuredCompanyTotalPages = response.totalPages;
    } catch (e) {
      featuredCompaniesError.value = e.toString();

      if (page == 1) {
        featuredCompanies.clear();
      }

      debugPrint('Featured Companies API Error: $e');
    } finally {
      isFeaturedCompaniesLoading.value = false;
    }
  }
}
