import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/widget_for_product_details/product_gallery_viewer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../helpers/shimmer_helper.dart';
import '../../../../my_theme.dart';
import 'product_media.dart';

class ProductMediaSlider extends StatefulWidget {
  final List<ProductMedia> mediaList;
  final CarouselSliderController carouselController;
  final String price;
  final VoidCallback onPurchase;

  const ProductMediaSlider({
    super.key,
    required this.mediaList,
    required this.carouselController,
    required this.price,
    required this.onPurchase,
  });

  @override
  State<ProductMediaSlider> createState() => _ProductMediaSliderState();
}

class _ProductMediaSliderState extends State<ProductMediaSlider> {
  int _currentImage = 0;
  bool _isGalleryExpanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.mediaList.isEmpty) {
      return ShimmerHelper().buildBasicShimmer(height: 355.0.h);
    } else {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
            height: constraints.maxHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CarouselSlider(
                    carouselController: widget.carouselController,
                    options: CarouselOptions(
                      height: constraints.maxHeight,
                      viewportFraction: 1,
                      initialPage: 0,
                      enableInfiniteScroll: widget.mediaList.length > 1,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 5),
                      autoPlayAnimationDuration: const Duration(
                        milliseconds: 1000,
                      ),
                      autoPlayCurve: Curves.easeInExpo,
                      enlargeCenterPage: false,
                      scrollDirection: Axis.horizontal,
                      onPageChanged: (index, reason) {
                        setState(() {
                          _currentImage = index;
                        });
                      },
                    ),
                    items: widget.mediaList.map((mediaItem) {
                      return Builder(
                        builder: (BuildContext context) {
                          if (mediaItem.type == 'image') {
                            return InkWell(
                              onTap: () {
                                openProductGallery(
                                  context,
                                  _currentImage,
                                  widget.price,
                                  widget.onPurchase,
                                );
                              },
                              child: SizedBox(
                                height: double.infinity,
                                width: double.infinity,
                                child: CachedNetworkImage(
                                  imageUrl: mediaItem.url,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Image.asset(
                                    'assets/placeholder.png',
                                    fit: BoxFit.cover,
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                            );
                          } else {
                            return GestureDetector(
                              onTap: () {
                                if (mediaItem.type == 'hosted_video') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VideoScreen(videoUrl: mediaItem.url),
                                    ),
                                  );
                                } else if (mediaItem.type == 'youtube_video') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => YoutubePlayerScreen(
                                        youtubeUrl: mediaItem.url,
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: _buildThumbnail(mediaItem),
                            );
                          }
                        },
                      );
                    }).toList(),
                  ),
                ),

                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 0.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            widget.mediaList.length,
                            (index) => Container(
                              width: 8.0.w,
                              height: 8.0.h,
                              margin: EdgeInsets.symmetric(horizontal: 4.0.w),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _currentImage == index
                                    ? MyTheme.white
                                    : Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isGalleryExpanded = !_isGalleryExpanded;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10.r),
                                topRight: Radius.circular(10.r),
                              ),
                            ),
                            child: Icon(
                              _isGalleryExpanded
                                  ? Icons.keyboard_arrow_down_rounded
                                  : Icons.keyboard_arrow_up_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 25.h,
                  left: 0,
                  right: 0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    height: _isGalleryExpanded ? 65.h : 0,
                    width: double.infinity,
                    child: _isGalleryExpanded
                        ? ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemCount: widget.mediaList.length,
                            separatorBuilder: (context, index) =>
                                SizedBox(width: 10.w),
                            itemBuilder: (context, index) {
                              final media = widget.mediaList[index];
                              final isSelected = _currentImage == index;

                              return InkWell(
                                onTap: () {
                                  widget.carouselController.jumpToPage(index);
                                },
                                child: Container(
                                  width: 60.h,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: isSelected
                                          ? MyTheme.accent_color
                                          : Colors.transparent,
                                      width: isSelected ? 2 : 0,
                                    ),
                                    borderRadius: BorderRadius.circular(6.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4.r),
                                    child: media.type == 'image'
                                        ? CachedNetworkImage(
                                            imageUrl: media.url,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) =>
                                                Image.asset(
                                                  'assets/placeholder.png',
                                                  fit: BoxFit.cover,
                                                ),
                                          )
                                        : _buildThumbnail(media, isGrid: true),
                                  ),
                                ),
                              );
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
  }

  Widget _buildThumbnail(ProductMedia mediaItem, {bool isGrid = false}) {
    return Container(
      color: MyTheme.light_grey,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (mediaItem.thumbnail != null && mediaItem.thumbnail!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: mediaItem.thumbnail!,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Image.asset('assets/placeholder.png', fit: BoxFit.cover),
              errorWidget: (context, url, error) =>
                  Container(color: MyTheme.light_grey),
            )
          else
            Container(color: MyTheme.light_grey),

          Center(
            child: Builder(
              builder: (context) {
                if (mediaItem.isShort) {
                  return Image.asset(
                    'assets/shorts_logo.png',
                    height: isGrid ? 20.h : 50.h,
                    width: isGrid ? 20.w : 50.w,
                  );
                } else if (mediaItem.type == 'youtube_video') {
                  return Image.asset(
                    'assets/youtube_logo.png',
                    height: isGrid ? 20.h : 50.h,
                    width: isGrid ? 20.w : 50.w,
                  );
                } else {
                  return Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white.withValues(alpha: 0.85),
                    size: isGrid ? 24.sp : 60.0.sp,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void openProductGallery(
    BuildContext context,
    int initialIndex,
    price,
    onPurchase,
  ) {
    final images = widget.mediaList
        .where((e) => e.type == 'image')
        .map((e) => e.url)
        .toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ProductGalleryViewer(
          onPurchase: onPurchase,
          price: price,
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}
