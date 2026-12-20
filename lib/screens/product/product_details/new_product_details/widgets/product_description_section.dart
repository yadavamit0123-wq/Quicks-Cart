import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../custom/lang_text.dart';
import '../../../../../helpers/shimmer_helper.dart';
import '../provider/product_details_provider.dart';

class ProductDescriptionSection extends StatefulWidget {
  final ProductDetailsProvider provider;

  const ProductDescriptionSection({super.key, required this.provider});

  @override
  State<ProductDescriptionSection> createState() =>
      _ProductDescriptionSectionState();
}

class _ProductDescriptionSectionState
    extends State<ProductDescriptionSection> {
  bool isExpanded = false;

  String _processHtml(String html) {
    String cleaned = html
        .replaceAll(RegExp(r'width="[^"]*"'), '')
        .replaceAll(RegExp(r'height="[^"]*"'), '')
        .replaceAll(
          RegExp(r'style="[^"]*width:[^"]*"', caseSensitive: false),
          'style="max-width: 100%; height: auto;"',
        );

    // Clean up empty paragraphs, line breaks (<br>), and non-breaking spaces that create huge white gaps
    cleaned = cleaned
        .replaceAll(
          RegExp(r'<p>\s*(<br\s*/?>|&nbsp;|\s)*\s*</p>', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<p>\s*</p>', caseSensitive: false), '');

    return cleaned;
  }

  @override
  Widget build(BuildContext context) {
    String? rawDescription = widget.provider.productDetails?.description;

    if (rawDescription == null || rawDescription.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: ShimmerHelper().buildBasicShimmer(height: 60.h),
      );
    }

    final description = _processHtml(rawDescription);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                alignment: Alignment.topCenter,
                child: Container(
                  constraints: isExpanded
                      ? const BoxConstraints()
                      : BoxConstraints(maxHeight: 180.h),
                  clipBehavior: Clip.hardEdge,
                  decoration: const BoxDecoration(),
                  child: Html(
                    data: description,
                    extensions: [
                      TagExtension(
                        tagsToExtend: {"img"},
                        builder: (extensionContext) {
                          final src = extensionContext.attributes['src'];
                          if (src == null || src.trim().isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            child: CachedNetworkImage(
                              imageUrl: src.trim(),
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                              placeholder: (context, url) =>
                                  const SizedBox.shrink(),
                              errorWidget: (context, url, error) =>
                                  const SizedBox.shrink(),
                            ),
                          );
                        },
                      ),
                    ],
                    style: {
                      "body": Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(14.sp),
                        color: const Color(0xff1E293B),
                      ),
                      "img": Style(
                        width: Width(100, Unit.percent),
                        height: Height.auto(),
                        margin: Margins.zero,
                      ),
                      "h5": Style(
                        fontSize: FontSize(18.sp),
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        margin: Margins.only(bottom: 6.h),
                      ),
                      "p": Style(
                        margin: Margins.only(bottom: 4.h),
                        padding: HtmlPaddings.zero,
                        color: const Color(0xff1E293B),
                      ),
                      "ul": Style(
                        padding: HtmlPaddings.only(left: 20.w),
                        margin: Margins.only(bottom: 6.h),
                      ),
                      "ol": Style(
                        padding: HtmlPaddings.only(left: 20.w),
                        margin: Margins.only(bottom: 6.h),
                      ),
                      "li": Style(
                        margin: Margins.only(bottom: 2.h),
                      ),
                    },
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
                  child: Text(
                    !isExpanded
                        ? LangText(context).local.view_more
                        : LangText(context).local.less,
                    style: TextStyle(
                      color: const Color(0xff0077B6),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
