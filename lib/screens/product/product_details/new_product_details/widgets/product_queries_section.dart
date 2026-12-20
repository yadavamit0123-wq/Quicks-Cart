import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../helpers/shimmer_helper.dart';
import '../../../../../helpers/shared_value_helper.dart';
import '../../../../../my_theme.dart';
import '../provider/product_details_provider.dart';
import '../product_queries_screen.dart';

class ProductQueriesSection extends StatelessWidget {
  final ProductDetailsProvider provider;
  const ProductQueriesSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.productDetails == null) {
      return Padding(
        padding: EdgeInsets.all(16.r),
        child: ShimmerHelper().buildBasicShimmer(height: 150.0.h),
      );
    }

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Product Queries",
            style: MyTheme.headingTextGrey(),
          ),
          SizedBox(height: 12.h),
          if (is_logged_in.$ == false)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: const Color(0xffF8FAFC),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xffE2E8F0)),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => GoRouter.of(context).push("/users/login"),
                    child: Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: MyTheme.accent_color,
                        fontWeight: FontWeight.bold,

                      ),
                    ),
                  ),
                  Text(
                    " Or ",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xff64748B),
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        GoRouter.of(context).push("/users/registration"),
                    child: Text(
                      "Register",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: MyTheme.accent_color,
                        fontWeight: FontWeight.bold,

                      ),
                    ),
                  ),
                  Text(
                    " to submit your questions to seller",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xff64748B),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            TextField(
              controller: provider.queryController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Write your question here . . .",
                hintStyle: MyTheme.smallTextGrey(),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xffE2E8F0)),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: MyTheme.accent_color),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                contentPadding: EdgeInsets.all(12.r),
              ),
            ),
            SizedBox(height: 10.h),
            ElevatedButton(
              onPressed: () => provider.submitProductQuery(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffF97316),
                minimumSize: Size(double.infinity, 40.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              child: Text(
                "Submit",
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          SizedBox(height: 20.h),
          Text(
            "Other Questions",
            style: MyTheme.headingTextGrey(),
          ),
          SizedBox(height: 12.h),
          if (!provider.productQueriesInit)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: ShimmerHelper().buildBasicShimmer(height: 100.h),
            )
          else if (provider.productQueries.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                "No questions asked yet.",
                style: MyTheme.smallTextGrey(),
              ),
            )
          else ...[
            Column(
              children: provider.productQueries.take(2).map((query) {
                return _buildQueryItem(
                  query.question ?? "",
                  query.askedAt ?? "",
                  query.answer ?? "Seller did not respond yet",
                );
              }).toList(),
            ),
            if (provider.productQueries.length > 2)
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child:GestureDetector(
    onTap: (){         Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductQueriesScreen(
          slug: provider.slug,
        ),
      ),
    );},

                  child:  Padding(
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
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildQueryItem(String question, String user, String answer) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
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
      ),
    );
  }
}
