import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../data_model/review_response.dart';
import '../../../../../helpers/shimmer_helper.dart';
import '../../../../../my_theme.dart';
import '../../../../../repositories/review_repositories.dart';
import '../../../product_reviews.dart';
import '../provider/product_details_provider.dart';

class ProductReviewsSection extends StatefulWidget {
  final ProductDetailsProvider provider;
  const ProductReviewsSection({super.key, required this.provider});

  @override
  State<ProductReviewsSection> createState() => _ProductReviewsSectionState();
}

class _ProductReviewsSectionState extends State<ProductReviewsSection> {
  int selectedStarFilter = 0;
  String selectedSortBy = "Newest";
  bool isSortByImage = false;
  List<Review> _reviewsList = [];
  bool _isFetching = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderUpdated);
    if (widget.provider.productDetails != null && !_isInitialized) {
      _fetchReviews();
    }
  }

  @override
  void didUpdateWidget(covariant ProductReviewsSection oldWidget) {
    if (oldWidget.provider != widget.provider) {
      oldWidget.provider.removeListener(_onProviderUpdated);
      widget.provider.addListener(_onProviderUpdated);
      _isInitialized = false;
      if (widget.provider.productDetails != null) {
        _fetchReviews();
      }
    }
    super.didUpdateWidget(oldWidget);
  }

  void _onProviderUpdated() {
    if (widget.provider.productDetails == null) {
      _isInitialized = false;
    } else if (!_isInitialized) {
      _fetchReviews();
    }
  }

  Future<void> _fetchReviews() async {
    setState(() {
      _isFetching = true;
      _isInitialized = true;
    });

    var response = await ReviewRepository().getReviewResponse(
      widget.provider.productDetails!.id,
      page: 1,
      rating: selectedStarFilter > 0 ? selectedStarFilter : null,
      sortBy: selectedSortBy.toLowerCase(),
      hasImages: isSortByImage,
    );

    if (!mounted) return;

    if (response != null &&
        response is ReviewResponse &&
        response.data != null) {
      setState(() {
        _reviewsList = response.data ?? [];
        _isFetching = false;
      });
    } else {
      setState(() {
        _isFetching = false;
      });
    }
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.provider.productDetails == null) {
      return Padding(
        padding: EdgeInsets.all(16.r),
        child: ShimmerHelper().buildBasicShimmer(height: 150.0.h),
      );
    }

    return Container(
      color: Colors.white,
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // title
          Text("Reviews & Ratings", style: MyTheme.headingTextGrey()),
          SizedBox(height: 12.h),

          // Rating Score
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.provider.productDetails!.rating?.toStringAsFixed(1) ??
                    "0.0",
                style: TextStyle(
                  fontSize: 42.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff0F172A),
                ),
              ),
              SizedBox(width: 16.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBar(
                    itemSize: 14.0.sp,
                    ignoreGestures: true,
                    initialRating:
                        double.tryParse(
                          widget.provider.productDetails!.rating.toString(),
                        ) ??
                        0.0,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    ratingWidget: RatingWidget(
                      full: const Icon(Icons.star, color: Colors.amber),
                      half: const Icon(Icons.star_half, color: Colors.amber),
                      empty: const Icon(Icons.star, color: Color(0xffE2E8F0)),
                    ),
                    onRatingUpdate: (_) {},
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "Total Review ${widget.provider.productDetails!.ratingCount ?? 0}",
                    style: MyTheme.smallTextGrey(),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Rate this Product Button
          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ProductReviews(id: widget.provider.productDetails!.id),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xffCBD5E1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              minimumSize: Size(double.infinity, 44.h),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Rate this Product", style: MyTheme.mediumTextGrey()),
                SizedBox(width: 6.w),
                const Icon(
                  Icons.arrow_forward,
                  size: 14,
                  color: Color(0xff0F172A),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),

          // Filter by Star Rating
          Text("Filter by Star Rating", style: MyTheme.mediumTextGrey()),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            alignment: WrapAlignment.start,
            children: List.generate(5, (index) {
              int starValue = 5 - index;
              bool isSelected = selectedStarFilter == starValue;
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductReviews(
                        id: widget.provider.productDetails!.id,
                        initialStarFilter: starValue,
                        initialSortBy: selectedSortBy,
                        initialSortByImage: isSortByImage,
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(6.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xff0F172A) : Colors.white,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xff0F172A)
                          : const Color(0xffCBD5E1),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        size: 12.sp,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xff0F172A),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "$starValue",
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xff0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 16.h),

          // Sort by Image
          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductReviews(
                    id: widget.provider.productDetails!.id,
                    initialSortByImage: !isSortByImage,
                    initialStarFilter: selectedStarFilter == 0
                        ? 5
                        : selectedStarFilter,
                    initialSortBy: selectedSortBy,
                  ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: isSortByImage
                    ? MyTheme.accent_color
                    : const Color(0xffCBD5E1),
              ),
              backgroundColor: isSortByImage
                  ? MyTheme.accent_color.withValues(alpha: 0.05)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.r),
              ),
              minimumSize: Size(110.w, 36.h),
            ),
            child: Text("Sort by Image", style: MyTheme.mediumTextGrey()),
          ),
          SizedBox(height: 12.h),

          // Sort by dropdown
          Text(
            "Sort by",
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xff64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: const Color(0xffCBD5E1)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                dropdownColor: Colors.white,
                value: selectedSortBy,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xff64748B),
                ),

                items: ["Newest", "Oldest", "Highest", "Lowest"].map((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value, style: MyTheme.mediumTextGrey()),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductReviews(
                          id: widget.provider.productDetails!.id,
                          initialSortBy: newValue,
                          initialStarFilter: selectedStarFilter == 0
                              ? 5
                              : selectedStarFilter,
                          initialSortByImage: isSortByImage,
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ),

          SizedBox(height: 16.h),
          const Divider(color: Color(0xffE2E8F0)),

          if (_isFetching)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: const Center(
                child: CircularProgressIndicator(color: MyTheme.accent_color),
              ),
            )
          else if (_reviewsList.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Center(
                child: Text(
                  "No reviews found for this product.",
                  style: MyTheme.mediumTextGrey(),
                ),
              ),
            )
          else
            ..._reviewsList.take(2).map((review) {
              return Column(
                children: [
                  _buildUserReviewItem(
                    name: review.userName ?? "Unknown",
                    date: review.time ?? "",
                    rating: review.rating ?? 0.0,
                    reviewText: review.comment ?? "",
                    hasUserImage:
                        review.avatar != null && review.avatar!.isNotEmpty,
                    userImageUrl: review.avatar,
                    productImage:
                        (review.images != null && review.images!.isNotEmpty)
                        ? review.images!.first.path
                        : null,
                  ),
                  const Divider(color: Color(0xffE2E8F0)),
                ],
              );
            }),

          // See More
          if (!_isFetching && _reviewsList.isNotEmpty)
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProductReviews(id: widget.provider.productDetails!.id),
                  ),
                );
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "See More",
                      style: MyTheme.mediumTextGrey().copyWith(
                        color: MyTheme.accent_color,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 16.sp,
                      color: MyTheme.accent_color,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUserReviewItem({
    required String name,
    required String date,
    required double rating,
    required String reviewText,
    required bool hasUserImage,
    String? userImageUrl,
    String? productImage,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: const Color(0xffE2E8F0),
                backgroundImage: hasUserImage && userImageUrl != null
                    ? NetworkImage(userImageUrl)
                    : null,
                child: !hasUserImage
                    ? const Icon(Icons.person, color: Color(0xff94A3B8))
                    : null,
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: MyTheme.mediumTextGrey().copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(date, style: MyTheme.smallTextGrey()),
                ],
              ),
            ],
          ),
          SizedBox(height: 8.h),
          RatingBar(
            itemSize: 12.0.sp,
            ignoreGestures: true,
            initialRating: rating,
            direction: Axis.horizontal,
            itemCount: 5,
            ratingWidget: RatingWidget(
              full: const Icon(Icons.star, color: Colors.amber),
              half: const Icon(Icons.star_half, color: Colors.amber),
              empty: const Icon(Icons.star, color: Color(0xffE2E8F0)),
            ),
            onRatingUpdate: (_) {},
          ),
          SizedBox(height: 8.h),
          Text(
            reviewText,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xff334155),
              height: 1.4,
            ),
          ),

          if (productImage != null) ...[
            SizedBox(height: 10.h),
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: const Color(0xffE2E8F0)),
              ),
              padding: EdgeInsets.all(4.r),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: Image.network(
                  productImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
