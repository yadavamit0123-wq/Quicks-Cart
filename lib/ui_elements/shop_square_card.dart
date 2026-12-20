
import 'package:active_ecommerce_cms_demo_app/custom/aiz_image.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/screens/seller_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ShopSquareCard extends StatefulWidget {
  final int? id;
  final String? image;
  final String shopSlug;
  final String? name;
  final double? stars;

  const ShopSquareCard({
    super.key,
    this.id,
    this.image,
    this.name,
    this.stars,
    required this.shopSlug,
  });

  @override
  State<ShopSquareCard> createState() => _ShopSquareCardState();
}

class _ShopSquareCardState extends State<ShopSquareCard> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SellerDetails(slug: widget.shopSlug),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: AspectRatio(
              aspectRatio: 1,
              child: AIZImage.radiusImage(widget.image ?? '',10,placeholderSize: 180.w)
            ),
          ),
          SizedBox(height: 6.h),
          _buildName(),
          SizedBox(height: 3.h),
          _buildRating(),
          SizedBox(height: 5.h),
          _buildVisitStoreButton(),
        ],
      ),
    );
  }

  Widget _buildName() {
    return SizedBox(
      width: double.infinity,
      child: Text(
        widget.name ?? 'No name',
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        style: TextStyle(
          color: MyTheme.dark_font_grey,
          fontSize: 11.sp,
          height: 1.15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildRating() {
    return SizedBox(
      height: 13.h,
      child: RatingBar(
        ignoreGestures: true,
        initialRating: widget.stars ?? 0.0,
        maxRating: 5,
        direction: Axis.horizontal,
        itemSize: 13.r,
        itemCount: 5,
        ratingWidget: RatingWidget(
          full: Icon(Icons.star, color: Colors.amber, size: 13.r),
          half: Icon(Icons.star_half, color: Colors.amber, size: 13.r),
          empty: Icon(
            Icons.star,
            color: const Color.fromRGBO(224, 224, 225, 1),
            size: 13.r,
          ),
        ),
        onRatingUpdate: (newValue) {},
      ),
    );
  }

  Widget _buildVisitStoreButton() {
    return Container(
      height: 22.h,
      constraints: BoxConstraints(minWidth: 88.w, maxWidth: 110.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.amber, width: 1.w),
        color: MyTheme.amber,
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Text(
        "Visit Store",
        style: TextStyle(
          fontSize: 9.sp,
          color: Colors.amber.shade700,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}