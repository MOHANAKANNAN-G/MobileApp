import 'package:business_fortune/common/shimmer.dart';
import 'package:business_fortune/models/category_response_model.dart';
import 'package:business_fortune/modules/controller/home_controller.dart';
import 'package:business_fortune/modules/view/client_speak.dart';
import 'package:business_fortune/modules/view/magazine_view.dart';
import 'package:business_fortune/modules/view/profile_view.dart';
import 'package:business_fortune/modules/view/subcategory_screen.dart';
import 'package:business_fortune/modules/view/top_news_swiper.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:business_fortune/widgets/home_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final HomeController controller;
  bool _showBottomBar = true;
  double _lastOffset = 0;
  bool _isAnimatingBar = false;
  int selectedCategoryIndex = 0;
  int selectedBottomIndex = 0;

  @override
  void initState() {
    super.initState();
    controller = Get.put(HomeController());
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final currentOffset = _scrollController.offset;
    if (currentOffset <= 5) {
      _setBottomBar(true);
      _lastOffset = currentOffset;
      return;
    }

    final difference = currentOffset - _lastOffset;

    if (difference > 6) {
      _setBottomBar(false);
    }

    if (difference < -6) {
      _setBottomBar(true);
    }

    _lastOffset = currentOffset;
  }

  void _setBottomBar(bool show) {
    if (_showBottomBar == show || _isAnimatingBar) return;
    _isAnimatingBar = true;
    if (mounted) {
      setState(() {
        _showBottomBar = show;
      });
    }

    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) {
        _isAnimatingBar = false;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: Stack(
        children: [
          Positioned.fill(child: _buildCurrentPage()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: _buildBottomNavigation(),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (selectedBottomIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return ClientSpeakScreen(scrollController: _scrollController);
      case 2:
        return _buildQuickBriefPage();
      case 3:
        return MagazineScreen(scrollController: _scrollController);
      case 4:
        return ProfileScreen(scrollController: _scrollController);
      default:
        return _buildHomePage();
    }
  }

  Widget _buildHomePage() {
    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(child: buildHeader()),
        SliverToBoxAdapter(child: buildCategories()),
        SliverToBoxAdapter(child: buildStories(controller)),
        SliverToBoxAdapter(child: sponsoredNews(controller)),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 400,
            child: SwipeNewsPage(isFromTopNews: true),
          ),
        ),
        SliverToBoxAdapter(child: featuredNews(controller)),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 400,
            child: SwipeNewsPage(isFromTopNews: false),
          ),
        ),
        SliverToBoxAdapter(child: highLightedNews(controller)),
        SliverToBoxAdapter(child: technologyNews(controller)),
        SliverToBoxAdapter(child: buildMagazines(controller)),
        SliverToBoxAdapter(child: featuredCompaniesList(controller)),
        SliverToBoxAdapter(child: recommendednews(controller)),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  Widget _buildQuickBriefPage() {
    return _buildBasicPage(
      icon: Icons.bolt_rounded,
      title: 'Quick Brief',
      subtitle: 'Your quick business and market briefing.',
      color: AppTheme.primaryColor,
      children: [
        _buildSimpleCard(
          icon: Icons.show_chart_rounded,
          title: 'Market Pulse',
          subtitle: 'Get a quick overview of the market.',
          color: const Color(0xFF168A55),
        ),
        const SizedBox(height: 12),
        _buildSimpleCard(
          icon: Icons.newspaper_rounded,
          title: 'Latest News',
          subtitle: 'Catch up with important news in seconds.',
          color: AppTheme.primaryColor,
        ),
        const SizedBox(height: 12),
        _buildSimpleCard(
          icon: Icons.headphones_rounded,
          title: 'Daily Briefing',
          subtitle: 'Listen to your daily business briefing.',
          color: const Color(0xFF6842D9),
        ),
        const SizedBox(height: 12),
        _buildSimpleCard(
          icon: Icons.bookmark_rounded,
          title: 'Saved Stories',
          subtitle: 'Continue reading what matters to you.',
          color: Colors.amber,
        ),
      ],
    );
  }

  Widget _buildBasicPage({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required List<Widget> children,
  }) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'BUSINESS FORTUNE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontFamily: "Nunito",
                color: Color(0xFF999999),
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Container(
                  height: 54,
                  width: 54,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(icon, color: color, size: 27),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 28,
                          fontFamily: "Nunito",
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: "Nunito",
                          color: Color(0xFF888888),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8E8E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .025),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito",
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: "Nunito",
                      color: Color(0xFF999999),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFFAAAAAA),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return IgnorePointer(
      ignoring: !_showBottomBar,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        offset: _showBottomBar ? Offset.zero : const Offset(0, 1.2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          opacity: _showBottomBar ? 1 : 0,
          child: _bottomBarContent(),
        ),
      ),
    );
  }

  Widget _bottomBarContent() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8E8E8), width: .8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .10),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _bottomItem(icon: Icons.home_rounded, label: 'Home', index: 0),

              _bottomItem(
                icon: Icons.local_fire_department_rounded,
                label: 'Clients',
                index: 1,
              ),

              _bottomCenterButton(),

              _bottomItem(
                icon: Icons.menu_book_rounded,
                label: 'Magazine',
                index: 3,
              ),

              _bottomItem(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                index: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final bool selected = selectedBottomIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          selectedBottomIndex = index;
          _showBottomBar = true;
          _lastOffset = 0;
        });

        if (_scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      },
      child: SizedBox(
        width: 55,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 30,
              width: 42,
              decoration: BoxDecoration(
                color: selected
                    ? AppTheme.primaryColor.withValues(alpha: .10)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 21,
                color: selected
                    ? AppTheme.primaryColor
                    : const Color(0xFF999999),
              ),
            ),

            const SizedBox(height: 2),

            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontFamily: "Nunito",
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? AppTheme.primaryColor
                    : const Color(0xFF999999),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomCenterButton() {
    final bool selected = selectedBottomIndex == 2;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          selectedBottomIndex = 2;
          _showBottomBar = true;
        });
        _openQuickActions();
      },
      child: Transform.translate(
        offset: const Offset(0, -5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 47,
          width: 47,
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primaryColor
                : AppTheme.primaryColor.withValues(alpha: .90),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(alpha: .30),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 25),
        ),
      ),
    );
  }

  Widget buildCategories() {
    return Obx(() {
      if (controller.isCategoriesLoading.value) {
        return categoryShimmer();
      }

      if (controller.categoryError.value.isNotEmpty) {
        return SizedBox(
          height: 70,
          child: Center(
            child: GestureDetector(
              onTap: controller.getCategories,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, size: 17, color: Colors.red),
                  SizedBox(width: 6),
                  Text(
                    'Unable to load categories • Retry',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final List<MainCategory> categories = controller.categories
          .where((category) => category.mainCategory.trim().isNotEmpty)
          .toList();

      if (categories.isEmpty) {
        return const SizedBox(
          height: 70,
          child: Center(
            child: Text(
              'No categories available',
              style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
            ),
          ),
        );
      }

      if (selectedCategoryIndex >= categories.length) {
        selectedCategoryIndex = 0;
      }

      return SizedBox(
        height: 70,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: categories.length,
          separatorBuilder: (_, _) {
            return const SizedBox(width: 24);
          },
          itemBuilder: (context, index) {
            final MainCategory category = categories[index];
            final String categoryName = category.mainCategory.trim();
            final bool selected = index == selectedCategoryIndex;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  selectedCategoryIndex = index;
                });
                _showCategorySubCategories(context, category);
              },
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatCategoryName(categoryName),
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: "Nunito",
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected
                            ? AppTheme.primaryColor
                            : const Color(0xFF777777),
                      ),
                    ),
                    const SizedBox(height: 7),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: 3,
                      width: selected ? 28 : 0,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  void _showCategorySubCategories(BuildContext context, MainCategory category) {
    final List<SubCategory> subcategories = category.subcategories
        .where(
          (item) => item.name.trim().isNotEmpty && item.slug.trim().isNotEmpty,
        )
        .toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        bool isTagView = false;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * .75,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              decoration: const BoxDecoration(
                color: Color(0xFFF8F8F6),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          Icons.category_rounded,
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CATEGORY',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                fontFamily: 'Nunito',
                                color: Color(0xFF999999),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _formatCategoryName(category.mainCategory),
                              style: const TextStyle(
                                fontSize: 19,
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          setState(() {
                            isTagView = !isTagView;
                          });
                        },
                        child: Container(
                          height: 36,
                          width: 36,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isTagView
                                ? Icons.view_list_rounded
                                : Icons.grid_view_rounded,
                            size: 19,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  if (subcategories.isEmpty)
                    _emptySubCategoryView()
                  else
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: isTagView
                            ? _buildTagView(sheetContext, subcategories)
                            : ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: subcategories.length,
                                separatorBuilder: (_, _) {
                                  return const SizedBox(height: 10);
                                },
                                itemBuilder: (context, index) {
                                  final SubCategory subcategory =
                                      subcategories[index];
                                  return _subCategoryItem(
                                    context: sheetContext,
                                    subcategory: subcategory,
                                  );
                                },
                              ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _subCategoryItem({
    required BuildContext context,
    required SubCategory subcategory,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.pop(context);
        Get.to(SubcategoryScreen(slug: subcategory.slug));
        debugPrint('Selected Subcategory: ${subcategory.name}');
        debugPrint('Selected Slug: ${subcategory.slug}');

        _showSelectedSubCategory(subcategory);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE8E8E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .02),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                color: AppTheme.primaryColor,
                size: 19,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                _formatCategoryName(subcategory.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),

            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFFAAAAAA),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagView(BuildContext context, List<SubCategory> subcategories) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: subcategories.map((subcategory) {
        return GestureDetector(
          onTap: () {
            Get.to(SubcategoryScreen(slug: subcategory.slug));
            _showSelectedSubCategory(subcategory);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE8E8E8)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              _formatCategoryName(subcategory.name),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFamily: "Nunito",
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showSelectedSubCategory(SubCategory subcategory) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        backgroundColor: const Color(0xFF222222),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Selected ${_formatCategoryName(subcategory.name)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptySubCategoryView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: const Column(
        children: [
          Icon(Icons.category_outlined, size: 40, color: Color(0xFFBBBBBB)),
          SizedBox(height: 12),
          Text(
            'No subcategories available',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF777777),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCategoryName(String value) {
    return value
        .replaceAll('-', ' ')
        .replaceAll('_', ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) {
          if (word.length == 1) {
            return word.toUpperCase();
          }
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8E8E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .025),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 21),
            ),

            const SizedBox(height: 13),

            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: "Nunito",
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10,
                fontFamily: "Nunito",
                color: Color(0xFF999999),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openQuickActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          decoration: const BoxDecoration(
            color: Color(0xFFF8F8F6),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.bolt_outlined,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QUICK BRIEF',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            fontFamily: "Nunito",
                            color: Color(0xFF999999),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'What do you want to Explore?',
                          style: TextStyle(
                            fontSize: 17,
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(sheetContext);
                    },
                    child: Container(
                      height: 34,
                      width: 34,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _quickAction(
                      icon: Icons.local_fire_department_rounded,
                      title: 'Trending',
                      subtitle: 'Hot stories',
                      color: const Color(0xFFE53935),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        setState(() {
                          selectedBottomIndex = 1;
                          _showBottomBar = true;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _quickAction(
                      icon: Icons.show_chart_rounded,
                      title: 'Markets',
                      subtitle: 'Live pulse',
                      color: const Color(0xFF168A55),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Markets selected')),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _quickAction(
                      icon: Icons.bolt_rounded,
                      title: 'Breakinsdertyuhg',
                      subtitle: 'Latest news',
                      color: AppTheme.primaryColor,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Breaking news selected'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _quickAction(
                      icon: Icons.headphones_rounded,
                      title: 'Listen',
                      subtitle: 'Daily briefing',
                      color: const Color(0xFF6842D9),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Daily briefing selected'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Saved Stories selected')),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE8E8E8)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.bookmark_rounded,
                          color: Colors.amber,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saved Stories',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: "Nunito",
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Continue reading what Matters',
                              style: TextStyle(
                                fontSize: 11,
                                fontFamily: "Nunito",
                                color: Color(0xFF999999),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Color(0xFF999999),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
