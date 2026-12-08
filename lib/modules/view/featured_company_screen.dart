import 'package:business_fortune/models/featured_company.dart';
import 'package:business_fortune/modules/controller/home_controller.dart';
import 'package:business_fortune/modules/view/featured_company_detail.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FeaturedCompaniesScreen extends StatefulWidget {
  const FeaturedCompaniesScreen({super.key});

  @override
  State<FeaturedCompaniesScreen> createState() =>
      _FeaturedCompaniesScreenState();
}

class _FeaturedCompaniesScreenState extends State<FeaturedCompaniesScreen> {
  final HomeController controller = Get.find<HomeController>();

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    if (controller.featuredCompanies.isEmpty) {
      controller.getFeaturedCompanies(page: 1);
    }

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 200 &&
        !controller.isFeaturedCompaniesLoading.value &&
        controller.featuredCompanyCurrentPage <
            controller.featuredCompanyTotalPages) {
      controller.getFeaturedCompanies(
        page: controller.featuredCompanyCurrentPage + 1,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.arrow_back_ios),
          color: Colors.white,
        ),
        backgroundColor: AppTheme.primaryColor,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Padding(
          padding: EdgeInsetsGeometry.fromLTRB(0, 0, 20, 0),
          child: Center(
            child: Text(
              'Featured Company',
              style: TextStyle(
                fontSize: 25,
                fontFamily: "Nunito",
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        final companies = controller.featuredCompanies;
        final isLoading = controller.isFeaturedCompaniesLoading.value;
        final error = controller.featuredCompaniesError.value;

        if (isLoading && companies.isEmpty) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }

        if (error.isNotEmpty && companies.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(error, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => controller.getFeaturedCompanies(page: 1),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (companies.isEmpty) {
          return const Center(child: Text('No featured companies found.'));
        }
        return RefreshIndicator(
          onRefresh: () => controller.getFeaturedCompanies(page: 1),
          child: ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: companies.length + (isLoading ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index >= companies.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              final company = companies[index];
              return _buildCompanyCard(company);
            },
          ),
        );
      }),
    );
  }

  Widget _buildCompanyCard(FeaturedCompany company) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Get.to(MagazineProfileScreen(profileId: company.id));
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: company.image.isNotEmpty
                    ? Image.network(
                        company.image,
                        width: 160,
                        height: 120,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => _companyPlaceholder(),
                      )
                    : _companyPlaceholder(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito",
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202124),
                      ),
                    ),
                    if (company.issue.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        company.issue,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          fontFamily: "Nunito",
                          color: Color(0xFF666666),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View company',
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w600,
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward, size: 15, color: Colors.blue),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _companyPlaceholder() {
    return Container(
      width: 76,
      height: 76,
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: const Icon(Icons.business, size: 34, color: Colors.grey),
    );
  }
}
