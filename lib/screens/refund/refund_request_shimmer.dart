import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

// ─── Base Widgets ─────────────────────────────────────────────────────────────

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

// ─── Skeleton ─────────────────────────────────────────────────────────────────

class _RefundRequestSkeleton extends StatelessWidget {
  const _RefundRequestSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Product Card ────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.all(12.w),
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
                      _SBox(width: 64.w, height: 64.w, borderRadius: 8),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SBox(width: double.infinity, height: 13.h),
                            SizedBox(height: 6.h),
                            _SBox(width: 160.w, height: 13.h),
                            SizedBox(height: 10.h),
                            _SBox(width: 90.w, height: 12.h, borderRadius: 4),
                            SizedBox(height: 6.h),
                            _SBox(width: 130.w, height: 11.h, borderRadius: 4),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // ── Refund Reason label ─────────────────────────────────────
                _SBox(width: 110.w, height: 14.h, borderRadius: 4),
                SizedBox(height: 10.h),

                // ── Dropdown ────────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SBox(width: 120.w, height: 13.h, borderRadius: 4),
                      _SBox(width: 16.w, height: 16.h, borderRadius: 3),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // ── Image label + counter ───────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SBox(width: 120.w, height: 13.h, borderRadius: 4),
                    _SBox(width: 30.w, height: 13.h, borderRadius: 4),
                  ],
                ),
                SizedBox(height: 10.h),

                // ── Image grid (1 upload box + 2 empty slots) ───────────────
                Row(
                  children: [
                    // Upload button
                    Container(
                      width: 72.w,
                      height: 72.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _SBox(width: 22.w, height: 22.w, borderRadius: 4),
                          SizedBox(height: 4.h),
                          _SBox(width: 38.w, height: 9.h, borderRadius: 3),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    _SBox(width: 72.w, height: 72.w, borderRadius: 8),
                    SizedBox(width: 8.w),
                    _SBox(width: 72.w, height: 72.w, borderRadius: 8),
                  ],
                ),
                SizedBox(height: 20.h),

                // ── Preferred Channel label ─────────────────────────────────
                _SBox(width: 130.w, height: 14.h, borderRadius: 4),
                SizedBox(height: 10.h),

                // ── Channel toggle (Wallet / Offline) ───────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: Column(
                          children: [
                            _SBox(width: 28.w, height: 22.h, borderRadius: 4),
                            SizedBox(height: 8.h),
                            _SBox(width: 50.w, height: 12.h, borderRadius: 4),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: Column(
                          children: [
                            _SBox(width: 28.w, height: 22.h, borderRadius: 4),
                            SizedBox(height: 8.h),
                            _SBox(width: 50.w, height: 12.h, borderRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // ── Payment Information label ───────────────────────────────
                _SBox(width: 150.w, height: 14.h, borderRadius: 4),
                SizedBox(height: 10.h),

                // ── Payment card 1 (selected / bordered) ───────────────────
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      _SCircle(size: 36.r),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SBox(width: 60.w, height: 12.h, borderRadius: 4),
                            SizedBox(height: 5.h),
                            _SBox(width: 110.w, height: 11.h, borderRadius: 4),
                          ],
                        ),
                      ),
                      _SBox(width: 48.w, height: 12.h, borderRadius: 4),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),

                // ── Payment card 2 ──────────────────────────────────────────
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: Row(
                    children: [
                      _SCircle(size: 36.r),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SBox(width: 60.w, height: 12.h, borderRadius: 4),
                            SizedBox(height: 5.h),
                            _SBox(width: 90.w, height: 11.h, borderRadius: 4),
                          ],
                        ),
                      ),
                      _SBox(width: 48.w, height: 12.h, borderRadius: 4),
                    ],
                  ),
                ),

                SizedBox(height: 32.h),
              ],
            ),
          ),
        ),

        // ── Bottom Send Button ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: _SBox(
            width: double.infinity,
            height: 50.h,
            borderRadius: 12,
          ),
        ),

      ],
    );
  }
}


class RefundRequestShimmer extends StatelessWidget {
  const RefundRequestShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFEAEAEA),
      highlightColor: const Color(0xFFF5F5F5),
      period: const Duration(milliseconds: 1200),
      child: const _RefundRequestSkeleton(),
    );
  }
}