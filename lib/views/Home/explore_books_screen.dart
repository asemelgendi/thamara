import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thamra/controllers/explore_book_controller.dart';
import 'package:thamra/services/local_storage_service.dart';
import 'package:thamra/utils/app_colors.dart';
import 'package:thamra/utils/app_images.dart';
import 'package:thamra/views/book_details_screen.dart';
import 'package:thamra/widgets/custom_widgets/book_show_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_chips_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_shimmer_widget.dart';
import 'package:thamra/widgets/custom_widgets/custom_text_field.dart';

class ExploreBooksScreen extends StatefulWidget {
  const ExploreBooksScreen({super.key});

  @override
  State<ExploreBooksScreen> createState() => _ExploreBooksScreenState();
}

class _ExploreBooksScreenState extends State<ExploreBooksScreen>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _filterIconKey = GlobalKey();
  ExploreBookController? _controller;
  final TextEditingController _searchController = TextEditingController();

  // Keep alive to prevent unnecessary rebuilds when switching tabs
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeController();
    _setupScrollController();
  }

  /// Safely initialize controller
  void _initializeController() {
    try {
      _controller = Get.isRegistered<ExploreBookController>()
          ? Get.find<ExploreBookController>()
          : Get.put(ExploreBookController());
    } catch (e) {
       // Fallback: create new controller
      _controller = Get.put(ExploreBookController(), permanent: true);
    }
  }

  /// Setup scroll controller with error handling
  void _setupScrollController() {
    if (_controller == null) return;

    _scrollController.addListener(() {
      try {
        // Check if we're near the bottom with safe bounds checking
        final position = _scrollController.position;
        if (position.pixels >= position.maxScrollExtent - 200 &&
            !_controller!.isLoading &&
            _controller!.hasMoreData) {
          _controller!.fetchBooks();
        }
      } catch (e) {

      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Safe refresh with error handling
  Future<void> _handleRefresh() async {
    try {
      if (_controller != null) {
        // Use the new controller method that handles refresh properly
        await _controller!.handlePullToRefresh();
      }
    } catch (e) {
       // Show user-friendly message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء تحديث البيانات'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// Safe navigation to book details
  void _navigateToBookDetails(dynamic book,BuildContext context) {
    try {
      if (book != null) {
 Navigator.push(context, MaterialPageRoute(builder: (context) => BookDetailsScreen( booksModel: book,)));
       }
    } catch (e) {
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء فتح تفاصيل الكتاب'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// Safe category filtering
  void _handleCategoryFilter(int? categoryId, String categoryName) {
    try {
      _searchController.text = categoryName;

      _controller?.filterByCategory(categoryId);
    } catch (e) {
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    // Safety check for controller
    if (_controller == null) {
      return Scaffold(
        backgroundColor: AppColors.screenBackgroundColor,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 23.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 50.h),
                    _buildHeader(),
                    SizedBox(height: 8.h),
                    InkWell(
                        onTap: (){
                          LocalStorageService.clearUserAndTokenFromPrefs();
                        },
                        child: _buildSubtitle()),
                    SizedBox(height: 8.h),
                    _buildSearchField(_controller, _searchController),
                    SizedBox(height: 16.h),
                    _buildCategoriesSection(),
                    SizedBox(height: 16.h),
                    _buildHotReadsTitle(),
                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            ),
            _buildBooksGrid(),
          ],
        ),
      ),
    );
  }

  /// Build categories section with safe error handling
  Widget _buildCategoriesSection() {
    return Obx(() {
      try {
        if (_controller?.isCategoryLoading == true) {
          return ShimmerWidget.rectangular(
            width: double.infinity,
            height: 160.h,
            verMargin: 6.0.h,
          );
        } else {
          final categories = _controller?.categories ?? [];
          return CustomChipsWidget(
            title: "الفئات",
            genres: categories,
            onGenreTap: _handleCategoryFilter,
          );
        }
      } catch (e) {
         return SizedBox(height: 60.h);
      }
    });
  }

  /// Build hot reads title
  Widget _buildHotReadsTitle() {
    return Text(
      'hot_reads_text'.tr,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.headingGreen,
      ),
    );
  }

  /// Build books grid with comprehensive error handling
  Widget _buildBooksGrid() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 23.h),
        child: Obx(() {
          try {
            // Handle loading state
            if (_controller?.isLoading == true && _controller?.books.isEmpty == true) {
              return _buildLoadingGrid();
            }

            // Handle error state
            if (_controller?.error.isNotEmpty == true && _controller?.books.isEmpty == true) {
              return _buildErrorState();
            }

            // Handle empty state - only show when we should
            if (_controller?.shouldShowEmptyState == true) {
              return _buildEmptyState();
            }

            // Handle books grid
            return _buildSuccessGrid();
          } catch (e) {
             return _buildErrorState();
          }
        }),
      ),
    );
  }

  /// Build loading grid placeholder
  Widget _buildLoadingGrid() {
    return GridView.builder(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 6, // Show 6 shimmer placeholders
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12.w,
        crossAxisSpacing: 12.w,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (context, index) {
        return ShimmerWidget.rectangular(
          width: double.infinity,
          height: double.infinity,
          verMargin: 0,
        );
      },
    );
  }

  /// Build error state with retry option
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.r,
              color: AppColors.primaryColor.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              'حدث خطأ أثناء تحميل البيانات',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.blackColorText,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: () => _handleRefresh(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'إعادة المحاولة',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    final searchQuery = _controller?.searchQuery ?? '';
    final isSearching = searchQuery.isNotEmpty;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSearching ? Icons.search_off : Icons.book_outlined,
              size: 64.r,
              color: AppColors.primaryColor.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              isSearching
                  ? 'لم يتم العثور على كتب تطابق بحثك'
                  : 'لم يتم العثور على كتب',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.blackColorText,
              ),
              textAlign: TextAlign.center,
            ),
            if (isSearching) ...[
              SizedBox(height: 8.h),
              Text(
                'جرب استخدام كلمات مختلفة أو تحقق من الإملاء',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.blackColorText.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Build successful books grid
  Widget _buildSuccessGrid() {
    final books = _controller?.books ?? [];
    final hasMoreData = _controller?.hasMoreData ?? false;
    final isLoadingMore = _controller?.isLoading ?? false;

    return Column(
      children: [
        GridView.builder(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: books.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12.w,
            crossAxisSpacing: 12.w,
            childAspectRatio: 0.6,
          ),
          itemBuilder: (context, index) {
            try {
              final book = books[index];
              return BookShowWidget(
                book: book,
                onTap: () => _navigateToBookDetails(book,context),
                showName: true,
              );
            } catch (e) {
               return _buildErrorBookItem();
            }
          },
        ),

        // Loading indicator for pagination
        if (hasMoreData && isLoadingMore) ...[
          SizedBox(height: 16.h),
          const Center(
            child: CircularProgressIndicator(),
          ),
          SizedBox(height: 16.h),
        ],

        // Search results info
        if (_controller?.searchQuery.isNotEmpty == true) ...[
          SizedBox(height: 16.h),

        ],
      ],
    );
  }

  /// Build error book item placeholder
  Widget _buildErrorBookItem() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.error_outline,
          color: AppColors.primaryColor.withOpacity(0.5),
          size: 32.r,
        ),
      ),
    );
  }

  /// Build search results information

}

/// Build header with safe text styling
Widget _buildHeader() {
  return Align(
    alignment: Alignment.center,
    child: Text(
      "استكشاف",
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 28.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.headingGreen,
      ),
    ),
  );
}

/// Build subtitle with safe text styling
Widget _buildSubtitle() {
  return Align(
    alignment: Alignment.center,
    child: Text(
      "ابحث عن الكتب الصوتية والملخصات وفقًا لاهتماماتك في القراءة",
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.blackColorText,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// Build search field with error handling
Widget _buildSearchField(ExploreBookController? _controller, TextEditingController searchController) {
  return CustomTextField(
    controller: searchController,
    hintText: 'type_text'.tr,
    onChanged: (query) {
      try {
        _controller?.onSearchQueryChanged(query);
      } catch (e) {
      }
    },
    prefixIcon: Image.asset(
      AppImages.searchIcon,
      color: AppColors.primaryColor,
      height: 20.r,
      width: 20.r,
    ),
    suffixIcon: ValueListenableBuilder<TextEditingValue>(
      valueListenable: searchController,
      builder: (context, value, child) {
        return value.text.isNotEmpty
            ? GestureDetector(
                onTap: () {
                  searchController.clear();
                  _controller?.clearFilter();
                  _controller?.onSearchQueryChanged('');
                  FocusScope.of(context).unfocus();
                },
                child: Icon(Icons.clear, color: AppColors.primaryColor, size: 20.r),
              )
            : SizedBox.shrink();
      },
    ),
  );
}