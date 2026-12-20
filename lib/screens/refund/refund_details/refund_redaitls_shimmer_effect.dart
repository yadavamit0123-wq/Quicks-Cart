import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

// ─── Shimmer Base Widgets ─────────────────────────────────────────────────────

class _SBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _SBox({
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
    );
  }
}

class _SCircle extends StatelessWidget {
  final double size;

  const _SCircle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}

// ─── Skeleton Layout ──────────────────────────────────────────────────────────

class _RefundDetailsSkeleton extends StatelessWidget {
  const _RefundDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8.h),

          // ── Product Card ──────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SBox(width: 80.w, height: 80.w, borderRadius: 8),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SBox(width: double.infinity, height: 13.h),
                                SizedBox(height: 6.h),
                                _SBox(width: 110.w, height: 13.h),
                              ],
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _SBox(width: 68.w, height: 18.h, borderRadius: 4),
                              SizedBox(height: 6.h),
                              _SBox(width: 54.w, height: 26.h, borderRadius: 6),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      _SBox(width: 95.w, height: 11.h, borderRadius: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),

          // ── Customer Bubble ───────────────────────────────────────────────
          Row(
            children: [
              _SCircle(size: 36.r),
              SizedBox(width: 8.w),
              _SBox(width: 60.w, height: 13.h, borderRadius: 4),
            ],
          ),
          SizedBox(height: 10.h),
          _SBox(width: 0.72.sw, height: 60.h, borderRadius: 14),
          SizedBox(height: 10.h),
          Row(
            children: List.generate(
              3,
                  (i) => Padding(
                padding: EdgeInsets.only(right: 6.w),
                child: _SBox(width: 72.w, height: 72.w, borderRadius: 12),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          _SBox(width: 48.w, height: 10.h, borderRadius: 4),
          SizedBox(height: 16.h),

          const Divider(height: 1),
          SizedBox(height: 16.h),

          // ── Seller Bubble ─────────────────────────────────────────────────
          Row(
            children: [
              _SCircle(size: 36.r),
              SizedBox(width: 8.w),
              _SBox(width: 100.w, height: 13.h, borderRadius: 4),
            ],
          ),
          SizedBox(height: 10.h),
          _SBox(width: 96.w, height: 28.h, borderRadius: 20),
          SizedBox(height: 6.h),
          _SBox(width: 48.w, height: 10.h, borderRadius: 4),
          SizedBox(height: 16.h),

          const Divider(height: 1),
          SizedBox(height: 16.h),



          Row(
            children: [
              _SCircle(size: 36.r),
              SizedBox(width: 8.w),
              _SBox(width: 60.w, height: 13.h, borderRadius: 4),
            ],
          ),
          SizedBox(height: 10.h),
          _SBox(width: 0.72.sw, height: 60.h, borderRadius: 14),
          SizedBox(height: 10.h),
          Row(
            children: List.generate(
              3,
                  (i) => Padding(
                padding: EdgeInsets.only(right: 6.w),
                child: _SBox(width: 72.w, height: 72.w, borderRadius: 12),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          _SBox(width: 48.w, height: 10.h, borderRadius: 4),
          SizedBox(height: 16.h),

          const Divider(height: 1),
          SizedBox(height: 16.h),

          SizedBox(height: 6.h),
          _SBox(width: 48.w, height: 10.h, borderRadius: 4),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }
}



class RefundDetailsShimmer extends StatelessWidget {
  const RefundDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFEAEAEA),
      highlightColor: const Color(0xFFF5F5F5),
      period: const Duration(milliseconds: 1200),
      child: const _RefundDetailsSkeleton(),
    );
  }
}