import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/product_repository.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/product_queries_response.dart';

class ProductQueriesScreen extends StatefulWidget {
  final String slug;
  const ProductQueriesScreen({super.key, required this.slug});

  @override
  State<ProductQueriesScreen> createState() => _ProductQueriesScreenState();
}

class _ProductQueriesScreenState extends State<ProductQueriesScreen> {
  final ScrollController _scrollController = ScrollController();
  int _page = 1;
  List<ProductQuery> _queriesList = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasNextPage = true;

  @override
  void initState() {
    super.initState();
    _fetchInitialQueries();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasNextPage) {
        _fetchNextQueries();
      }
    }
  }

  Future<void> _fetchInitialQueries() async {
    setState(() {
      _isLoading = true;
    });
    var response = await ProductRepository()
        .getProductQueries(slug: widget.slug, page: _page);
    if (response.success == true && response.data != null) {
      _queriesList = response.data!;
      _hasNextPage =
          response.pagination?.currentPage != response.pagination?.lastPage;
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchNextQueries() async {
    setState(() {
      _isLoadingMore = true;
    });
    _page++;
    var response = await ProductRepository()
        .getProductQueries(slug: widget.slug, page: _page);
    if (response.success == true && response.data != null) {
      _queriesList.addAll(response.data!);
      _hasNextPage =
          response.pagination?.currentPage != response.pagination?.lastPage;
    }
    if (mounted) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyTheme.bgColour,
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: MyTheme.dark_font_grey),
        title: Text(
          "Product Queries",
          style: TextStyle(
            color: MyTheme.dark_font_grey,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? Padding(
              padding: EdgeInsets.all(16.r),
              child: ShimmerHelper().buildBasicShimmer(height: 150.0.h),
            )
          : _queriesList.isEmpty
              ? Center(
                  child: Text(
                    "No questions asked yet.",
                    style: MyTheme.smallTextGrey(),
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16.r),
                  itemCount: _queriesList.length + (_isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _queriesList.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.0),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    var query = _queriesList[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: const Color(0xffE2E8F0)),
                      ),
                      child: _buildQueryItem(
                        query.question ?? "",
                        query.askedAt ?? "",
                        query.answer ?? "Seller did not respond yet",
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildQueryItem(String question, String user, String answer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(4.r),
              decoration: BoxDecoration(
                color: const Color(0xff0F172A),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                "Q",
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question,
                    style: MyTheme.smallTextGrey(),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    user,
                    style: MyTheme.smallTextGrey().copyWith(
                      color: Colors.grey.shade400,
                      fontSize: 10.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(4.r),
              decoration: BoxDecoration(
                color: const Color(0xff3B82F6),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                "A",
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                answer,
                style: MyTheme.smallTextGrey(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
