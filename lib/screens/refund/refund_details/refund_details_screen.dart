
import 'dart:io';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_details/refund_details_model.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_details/refund_details_provider.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_details/refund_redaitls_shimmer_effect.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../custom/useful_elements.dart';
import '../../../l10n/app_localizations.dart';
import '../../../my_theme.dart';

class RefundDetailsScreen extends StatefulWidget {
  final int refundId;

  const RefundDetailsScreen({super.key, required this.refundId});

  @override
  State<RefundDetailsScreen> createState() => _RefundDetailsScreenState();
}

class _RefundDetailsScreenState extends State<RefundDetailsScreen> {
  static const _primaryBlue = MyTheme.accent_color;
  static final _bgColor = MyTheme.mainColor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RefundDetailsProvider>().fetchRefundDetails(widget.refundId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _buildAppBar(),
      body: Consumer<RefundDetailsProvider>(
        builder: (context, provider, _) {
          if (provider.state == RefundDetailsState.loading) {
            return const RefundDetailsShimmer();
          }

          if (provider.state == RefundDetailsState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48.sp,
                    color: Colors.redAccent,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    provider.errorMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () =>
                        provider.fetchRefundDetails(widget.refundId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryBlue,
                    ),
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }

          if (provider.refundDetails == null) return const SizedBox.shrink();

          final data = provider.refundDetails!.data;
          final bool isThirdPartySeller = data.seller.name != data.admin.name;
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: MyTheme.accent_color,
                  backgroundColor: Colors.white,
                  onRefresh: () => context
                      .read<RefundDetailsProvider>()
                      .fetchRefundDetails(widget.refundId),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProductCard(data: data),
                        SizedBox(height: 12.h),
                        _CustomerBubble(data: data),
                        Divider(),

                        if (data.sellerId != 0 && isThirdPartySeller) ...[
                          SizedBox(height: 12.h),
                          _SellerBubble(data: data),
                          Divider(),
                        ],
                        SizedBox(height: 12.h),

                        _AdminBubble(data: data),


                        if (data.disputeReason != null &&
                            data.disputeReason!.isNotEmpty) ...[
                          Divider(),
                          SizedBox(height: 12.h),
                          _CustomerDisputeBubble(data: data),
                          Divider(),
                          _DisputeAdminBubble(data: data),
                        ],

                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              ),

              Builder(
                builder: (context) {
                  final bool hasDisputed =
                      data.disputeReason != null &&
                      data.disputeReason!.isNotEmpty;

                  if (hasDisputed && data.disputeAdminApproval != 1) {
                    return _DisputeStatusNote(data: data);
                  } else if (data.order.disputeEligible) {
                    return _DisputeFooter(
                      data: data,
                      primaryBlue: _primaryBlue,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          );
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: MyTheme.mainColor,
      scrolledUnderElevation: 0.0,
      centerTitle: false,
      leading: Builder(
        builder: (context) => IconButton(
          icon: UsefulElements.backButton(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title: Text(
        AppLocalizations.of(context)!.refund_request_view_ucf,
        style: TextStyle(
          fontSize: 16,
          color: MyTheme.dark_font_grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevation: 0.0,
      titleSpacing: 0,
    );
  }
}

// ─── Product Card ─────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final RefundDetailsData data;
  static const _primaryBlue = MyTheme.accent_color;

  const _ProductCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final product = data.orderDetail.product;

    return Container(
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
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CachedNetworkImage(
              imageUrl: product.thumbnailUrl,
              width: 80.w,
              height: 80.w,
              fit: BoxFit.cover,

              placeholder: (context, url) => Container(
                width: 80.w,
                height: 80.w,
                color: Colors.grey[100],
                child: Center(
                  child: SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),

              errorWidget: (context, url, error) => Container(
                width: 80.w,
                height: 80.w,
                color: Colors.grey[100],
                child: Icon(
                  Icons.image_not_supported,
                  color: Colors.grey[400],
                  size: 28.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${data.refundAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: _primaryBlue,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            border: Border.all(color: _primaryBlue.withValues(alpha: 0.35)),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            data.preferredPaymentChannel.toLowerCase(),
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: _primaryBlue,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  '#${data.refundCode}',
                  style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerBubble extends StatelessWidget {
  final RefundDetailsData data;

  const _CustomerBubble({required this.data});

  @override
  Widget build(BuildContext context) {
    final user = data.user;
    final firstName = user.name.split(' ').first;
    final initials = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U';
    final time = _formatTime(data.createdAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            user.avatar.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: user.avatar,

              imageBuilder: (context, imageProvider) => CircleAvatar(
                radius: 18.r,
                backgroundColor: MyTheme.accent_color,
                backgroundImage: imageProvider,
              ),

              placeholder: (context, url) => CircleAvatar(
                radius: 18.r,
                backgroundColor: MyTheme.accent_color,
                child: SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),

              errorWidget: (context, url, error) => CircleAvatar(
                radius: 18.r,
                backgroundColor: MyTheme.accent_color,
                child: Text(
                  initials,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )

                : CircleAvatar(
              radius: 18.r,
              backgroundColor: MyTheme.accent_color,
              child: Text(
                initials,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              firstName,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          constraints: BoxConstraints(maxWidth: 0.76.sw),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
          decoration: BoxDecoration(
            color: MyTheme.accent_color,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(4.r),
              topRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(18.r),
              bottomRight: Radius.circular(18.r),
            ),
          ),
          child: Text(
            data.reason,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
              height: 1.45,
            ),
          ),
        ),
        SizedBox(height: 10.h),
        if (data.images.isNotEmpty)

          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: data.images.map((url) {
              return GestureDetector(
                onTap: () => _openImageViewer(context, url),
                child: Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: Colors.black,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,

                      placeholder: (context, url) => Container(
                        color: Colors.grey[800],
                        child: Center(
                          child: SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                      ),

                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[800],
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.grey[400],
                          size: 22.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        SizedBox(height: 6.h),
        Text(
          time,
          style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
        ),
      ],
    );
  }

  void _openImageViewer(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _SellerBubble extends StatelessWidget {
  final RefundDetailsData data;

  const _SellerBubble({required this.data});

  @override
  Widget build(BuildContext context) {
    final seller = data.seller;
    final time = _formatTime(data.sellerRefundApprovalDatetime);
    final bool sellerHasResponded =
        data.sellerApproval == 1 || data.sellerApproval == 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            seller.avatar.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: seller.avatar,

              imageBuilder: (context, imageProvider) => CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.grey[300],
                backgroundImage: imageProvider,
              ),

              placeholder: (context, url) => CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.grey[300],
                child: SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(
                    color: Colors.grey,
                    strokeWidth: 2,
                  ),
                ),
              ),

              errorWidget: (context, url, error) => CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.grey[300],
                child: Icon(Icons.person, size: 18.sp, color: Colors.grey[600]),
              ),
            )

                : CircleAvatar(
              radius: 18.r,
              backgroundColor: Colors.grey[300],
              child: Icon(Icons.person, size: 18.sp, color: Colors.grey[600]),
            ),
            SizedBox(width: 8.w),
            Text(
              seller.name,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),

        if (!sellerHasResponded)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time, size: 14.sp, color: Colors.grey[500]),
                SizedBox(width: 6.w),
                Text(
                  'Waiting for seller response...',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
                ),
              ],
            ),
          ),

        if (sellerHasResponded) ...[
          if (data.rejectReason != null && data.rejectReason!.isNotEmpty)
            _LeftBubble(text: data.rejectReason!),
          SizedBox(height: 8.h),
          _StatusBadge(
            label: data.sellerApprovalLabel,
            isRejected: data.sellerApproval == 2,
            isApproved: data.sellerApproval == 1,
          ),
          SizedBox(height: 4.h),
          Text(
            time,
            style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
          ),
        ],
      ],
    );
  }
}

class _AdminBubble extends StatelessWidget {
  final RefundDetailsData data;

  const _AdminBubble({required this.data});

  @override
  Widget build(BuildContext context) {
    final admin = data.admin;
    final time = _formatTime(data.refundApprovalDatetime);
    final bool adminHasResponded =
        data.adminApproval == 1 || data.adminApproval == 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            admin.avatar.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: admin.avatar,

              imageBuilder: (context, imageProvider) => CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.black87,
                backgroundImage: imageProvider,
              ),

              placeholder: (context, url) => CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.black87,
                child: SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(
                    color: Colors.white54,
                    strokeWidth: 2,
                  ),
                ),
              ),

              errorWidget: (context, url, error) => CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.black87,
                child: Icon(Icons.shield, size: 16.sp, color: Colors.white),
              ),
            )

                : CircleAvatar(
              radius: 18.r,
              backgroundColor: Colors.black87,
              child: Icon(Icons.shield, size: 16.sp, color: Colors.white),
            ),
            SizedBox(width: 8.w),
            Text(
              admin.name,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),

        if (!adminHasResponded)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time, size: 14.sp, color: Colors.grey[500]),
                SizedBox(width: 6.w),
                Text(
                  AppLocalizations.of(context)!.pending_ucf,
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
                ),
              ],
            ),
          ),

        if (adminHasResponded) ...[
          if (data.adminRejectReason != null &&
              data.adminRejectReason!.isNotEmpty)
            _LeftBubble(text: data.adminRejectReason!),
          SizedBox(height: 8.h),

          if (data.adminApproval == 1)
            _TransactionInfo(data: data)
          else
            _StatusBadge(
              label: data.adminApprovalLabel,
              isRejected: data.adminApproval == 2,
              isApproved: false,
            ),

          SizedBox(height: 4.h),
          Text(
            time,
            style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
          ),
        ],
      ],
    );
  }
}

// ─── Transaction Info ─────────────────────────────────────────────────────────

class _TransactionInfo extends StatelessWidget {
  final RefundDetailsData data;

  const _TransactionInfo({required this.data});

  @override
  Widget build(BuildContext context) {
    final bool hasTxnId =
        data.transactionId != null && data.transactionId!.isNotEmpty;
    final bool hasPhoto = data.photo != null && data.photo!.isNotEmpty;

    return Container(
      constraints: BoxConstraints(maxWidth: 0.75.sw),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBF7),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF81C784).withValues(alpha:  0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle,
                color: const Color(0xFF43A047),
                size: 16.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.approved_ucf,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),

          if (hasTxnId) ...[
            SizedBox(height: 8.h),
            RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 13.sp, color: Colors.black87),
                children: [
                   TextSpan(
                    text: AppLocalizations.of(context)!.transaction_id_ucf,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: data.transactionId!),
                ],
              ),
            ),
          ],

          if (hasPhoto) ...[
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: () => _openViewer(context, data.photo!),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: CachedNetworkImage(
                  imageUrl: data.photo!,
                  height: 100.h,
                  width: 140.w,
                  fit: BoxFit.cover,

                  placeholder: (context, url) => Container(
                    height: 100.h,
                    width: 140.w,
                    color: Colors.grey[200],
                    child: Center(
                      child: SizedBox(
                        width: 24.w,
                        height: 24.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),

                  errorWidget: (context, url, error) => Container(
                    height: 100.h,
                    width: 140.w,
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey[400],
                      size: 28.sp,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openViewer(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(10.w),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
// ─── Left Bubble ──────────────────────────────────────────────────────────────

class _LeftBubble extends StatelessWidget {
  final String text;

  const _LeftBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: 0.72.sw),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(4.r),
          topRight: Radius.circular(18.r),
          bottomLeft: Radius.circular(18.r),
          bottomRight: Radius.circular(18.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 14.sp, color: Colors.black87, height: 1.4),
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String label;
  final bool isRejected;
  final bool isApproved;

  const _StatusBadge({
    required this.label,
    required this.isRejected,
    required this.isApproved,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final IconData icon;

    if (isRejected) {
      bg = const Color(0xFFFFEBEB);
      fg = const Color(0xFFE53935);
      icon = Icons.cancel_outlined;
    } else if (isApproved) {
      bg = const Color(0xFFE8F5E9);
      fg = const Color(0xFF43A047);
      icon = Icons.check_circle_outline;
    } else {
      bg = const Color(0xFFE3F2FD);
      fg = const Color(0xFF1E88E5);
      icon = Icons.hourglass_empty;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: fg),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Dispute Footer ───────────────────────────────────────────────────────────

class _DisputeFooter extends StatelessWidget {
  final RefundDetailsData data;
  final Color primaryBlue;

  const _DisputeFooter({required this.data, required this.primaryBlue});

  Future<void> _showDisputeDialog(
    BuildContext context,
    RefundDetailsProvider provider,
  ) async {
    if (provider.disputeReasons.isEmpty) {
      await provider.fetchDisputeReasons();
    }

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => _DisputeBottomSheet(
        provider: provider,
        data: data,
        primaryBlue: primaryBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RefundDetailsProvider>(
      builder: (context, provider, _) {
        return Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 15.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: Checkbox(
                      value: provider.agreeToPolicy,
                      onChanged: (_) => provider.toggleAgreeToPolicy(),
                      activeColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      side: BorderSide(color: Colors.grey[400]!),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.i_agree_to_the_refund_policy_and_acknowledge_that_this_is_my_final_refund_request_for_this_product_ucf,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              SizedBox(
                width: double.infinity,
                height: 42.h,
                child: ElevatedButton(
                  onPressed: provider.agreeToPolicy
                      ? () => _showDisputeDialog(context, provider)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    elevation: 0,
                  ),
                  child: provider.disputeState == DisputeState.loading
                      ? SizedBox(
                          width: 22.w,
                          height: 22.w,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.flash_on_rounded,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              AppLocalizations.of(context)!.dispute_now_ucf,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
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

// ─── Dispute Bottom Sheet ─────────────────────────────────────────────────────

class _DisputeBottomSheet extends StatefulWidget {
  final RefundDetailsProvider provider;
  final RefundDetailsData data;
  final Color primaryBlue;

  const _DisputeBottomSheet({
    required this.provider,
    required this.data,
    required this.primaryBlue,
  });

  @override
  State<_DisputeBottomSheet> createState() => _DisputeBottomSheetState();
}

class _DisputeBottomSheetState extends State<_DisputeBottomSheet> {
  final _reasonController = TextEditingController();
  DisputReason? _selectedReason;
  List<XFile> _images = [];

  static const int _maxImages = 6;

  bool get _isOthers =>
      _selectedReason != null &&
      _selectedReason!.reason.toLowerCase().contains('other');

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (_images.length >= _maxImages) return;
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(
      imageQuality: 100,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (picked.isEmpty) return;

    setState(() {
      final remaining = _maxImages - _images.length;
      _images = [..._images, ...picked.take(remaining)];
    });

    // --- Total Size
    double totalSizeInMB = 0;
    for (final xFile in _images) {
      int bytes = await xFile.length();
      totalSizeInMB += (bytes / (1024 * 1024));
    }

    if (kDebugMode) {
      print('Total Dispute Images: ${_images.length}');
      print('Total Dispute File Size: ${totalSizeInMB.toStringAsFixed(2)} MB');
    }
    // -------------------------------------
  }

  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }

  Future<void> _submit() async {
    if (_selectedReason == null) return;
    if (_isOthers && _reasonController.text.trim().isEmpty) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final provider = widget.provider;
    final refundId = widget.data.id;
    final reasonId = _selectedReason!.id;
    final otherReason = _isOthers ? _reasonController.text.trim() : null;
    final images = List<XFile>.from(_images);

    Navigator.pop(context);

    final success = await provider.sendDispute(
      refundId: refundId,
      reasonId: reasonId,
      otherReason: otherReason,
      images: images,
    );

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Dispute submitted successfully!'
              : 'Failed to submit dispute.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 20.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Handle bar
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // ── Title
            Text(
              AppLocalizations.of(context)!.send_dispute_refund_request_ucf,
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4.h),

            Divider(),
            SizedBox(height: 16.h),


                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.images_ucf,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: MyTheme.dark_font_grey,
                      ),
                    ),
                    Text(
                      '  (${AppLocalizations.of(context)!.max_6_files_ucf})',
                      style: TextStyle(fontSize: 11, color: MyTheme.font_grey),
                    ),
                  ],
                ),



            SizedBox(height: 10.h),
            _ImagePickerGrid(
              images: _images,
              maxImages: _maxImages,
              onAdd: _pickImages,
              onRemove: _removeImage,
            ),
            SizedBox(height: 18.h),

            // ── Dropdown label
            Text(
              AppLocalizations.of(context)!.dispute_refund_reason_ucf,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),

            // ── Dropdown
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: widget.primaryBlue, width: 1.5),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<DisputReason>(
                  value: _selectedReason,
                  isExpanded: true,
                  hint: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: Text(
                     AppLocalizations.of(context)!.select_a_reason_ucf,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                  icon: Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.grey[500],
                    ),
                  ),
                  borderRadius: BorderRadius.circular(10.r),

                  items: [
                    ...widget.provider.disputeReasons,
                    DisputReason(id: 0, reason: 'Others'),
                  ].map((r) {
                    return DropdownMenuItem<DisputReason>(
                      value: r,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: Text(
                          r.reason,
                          style: TextStyle(fontSize: 13.sp),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() {
                    _selectedReason = val;
                    _reasonController.clear();
                    debugPrint('Selected reason: ${val?.reason}');
                  }),
                ),
              ),
            ),
            SizedBox(height: 14.h),

            if (_isOthers) ...[
              TextField(
                controller: _reasonController,
                maxLines: 4,
                maxLength: 120,
                onChanged: (_) =>
                    setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Write your reason...',
                  hintStyle: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey[400],
                  ),
                  counterText: '(${AppLocalizations.of(context)!.max_120_character_ucf})',
                  counterStyle: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey[400],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: widget.primaryBlue),
                  ),
                  contentPadding: EdgeInsets.all(14.w),
                ),
              ),
              SizedBox(height: 14.h),
            ],

            // ── Submit button
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed:
                    _selectedReason != null &&
                        (!_isOthers || _reasonController.text.trim().isNotEmpty)
                    ? _submit
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryBlue,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  AppLocalizations.of(context)!.send_request_ucf,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

// ─── Image Picker Grid ────────────────────────────────────────────────────────

class _ImagePickerGrid extends StatelessWidget {
  final List<XFile> images;
  final int maxImages;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  const _ImagePickerGrid({
    required this.images,
    required this.maxImages,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: [
        // ── Selected images with remove button
        ...images.asMap().entries.map((e) {
          return SizedBox(
            width: 80.w,
            height: 80.w,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.file(
                    File(e.value.path),
                    width: 80.w,
                    height: 80.w,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: -6,
                  right: -6,
                  child: GestureDetector(
                    onTap: () => onRemove(e.key),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      padding: EdgeInsets.all(3.w),
                      child: Icon(
                        Icons.close,
                        size: 12.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

        // ── Add button (only if under limit)
        if (images.length < maxImages)
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!, width: 1.5),
                borderRadius: BorderRadius.circular(10.r),
                color: Colors.grey[50],
              ),
              child: Icon(Icons.add, size: 28.sp, color: Colors.grey[400]),
            ),
          ),
      ],
    );
  }
}

// ─── Helper ───────────────────────────────────────────────────────────────────

String _formatTime(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  try {
    final dt = DateTime.parse(raw).toLocal();
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $ampm';
  } catch (_) {
    return raw;
  }
}
// ─── Dispute Status Note ──────────────────────────────────────────────────────

class _DisputeStatusNote extends StatelessWidget {
  final RefundDetailsData data;

  const _DisputeStatusNote({required this.data});

  @override
  Widget build(BuildContext context) {
    // 0 = Pending, 1 = Approved, 2 = Rejected
    final bool isPending = data.disputeAdminApproval == 0;
    final bool isApproved = data.disputeAdminApproval == 1;

    final Color bgColor = isPending
        ? const Color(0xFFFFF8E1)
        : (isApproved
              ? const Color(0xFFE8F5E9)
              : const Color(0xFFFFEBEB));
    final Color iconColor = isPending
        ? Colors.orange
        : (isApproved ? Colors.green : Colors.red);
    final IconData icon = isPending
        ? Icons.pending_actions
        : (isApproved ? Icons.check_circle_outline : Icons.cancel_outlined);
    final String title = isPending
        ? 'Dispute Requested'
        : (isApproved ? 'Dispute Approved' : 'Dispute Rejected');
    final String message = isPending
        ? 'Your dispute request has been submitted. Please wait, the admin will review it soon.'
        : (isApproved
              ? 'Your dispute request has been approved by the admin.'
              : 'Your dispute request has been rejected by the admin.');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Customer Dispute Bubble (Right) ──────────────────────────────────────────

class _CustomerDisputeBubble extends StatelessWidget {
  final RefundDetailsData data;

  const _CustomerDisputeBubble({required this.data});

  @override
  Widget build(BuildContext context) {
    final user = data.user;
    final firstName = user.name.split(' ').first;
    final initials = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U';
    final time = _formatTime(data.disputeRefundCreatedAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: MyTheme.accent_color,
              backgroundImage: user.avatar.isNotEmpty
                  ? NetworkImage(user.avatar)
                  : null,
              onBackgroundImageError: user.avatar.isNotEmpty
                  ? (_, __) {}
                  : null,
              child: user.avatar.isEmpty
                  ? Text(
                      initials,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 8.w),
            Text(
              firstName,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          constraints: BoxConstraints(maxWidth: 0.76.sw),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
          decoration: BoxDecoration(
            color: MyTheme.accent_color,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(4.r),
              topRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(18.r),
              bottomRight: Radius.circular(18.r),
            ),
          ),
          child: Text(
            data.disputeReason ?? '',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
              height: 1.45,
            ),
          ),
        ),
        SizedBox(height: 10.h),
        if (data.disputeImages.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: data.disputeImages.take(4).map((url) {
              return GestureDetector(
                onTap: () => _openViewer(context, url),
                child: Container(
                  margin: EdgeInsets.only(right: 6.w),
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: Colors.black,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[800],
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.grey[400],
                          size: 22.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        SizedBox(height: 6.h),
        Text(
          time,
          style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
        ),
      ],
    );
  }

  void _openViewer(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
// ─── Dispute Admin Bubble ─────────────────────────────────────────────────────

class _DisputeAdminBubble extends StatelessWidget {
  final RefundDetailsData data;

  const _DisputeAdminBubble({required this.data});

  @override
  Widget build(BuildContext context) {
    final admin = data.admin;
    final time = _formatTime(data.disputeRefundApprovalDatetime);
    final bool isApproved = data.disputeAdminApproval == 1;
    final bool isRejected = data.disputeAdminApproval == 2;

    if (!isApproved && !isRejected) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: Colors.black87,
              backgroundImage: admin.avatar.isNotEmpty
                  ? NetworkImage(admin.avatar)
                  : null,
              onBackgroundImageError: admin.avatar.isNotEmpty
                  ? (_, __) {}
                  : null,
              child: admin.avatar.isEmpty
                  ? Icon(Icons.shield, size: 16.sp, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 8.w),
            Text(
              admin.name,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),

        if (isApproved) ...[
          _DisputeTransactionInfo(data: data),
        ] else if (isRejected) ...[
          if (data.adminDisputeRejectReason != null &&
              data.adminDisputeRejectReason!.isNotEmpty)
            _LeftBubble(text: data.adminDisputeRejectReason!),
          SizedBox(height: 8.h),
          _StatusBadge(
            label: 'Dispute Rejected',
            isRejected: true,
            isApproved: false,
          ),
        ],

        SizedBox(height: 4.h),
        Text(
          time,
          style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
        ),
      ],
    );
  }
}

// ─── Dispute Transaction Info ─────────────────────────────────────────────────

class _DisputeTransactionInfo extends StatelessWidget {
  final RefundDetailsData data;

  const _DisputeTransactionInfo({required this.data});

  @override
  Widget build(BuildContext context) {
    final bool hasTxnId =
        data.transactionId != null && data.transactionId!.isNotEmpty;
    final bool hasPhoto =
        data.disputePhoto != null && data.disputePhoto!.isNotEmpty;

    return Container(
      constraints: BoxConstraints(maxWidth: 0.75.sw),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBF7),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF81C784).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle,
                color: const Color(0xFF43A047),
                size: 16.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Dispute Approved',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),

          if (hasTxnId) ...[
            SizedBox(height: 8.h),
            RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 13.sp, color: Colors.black87),
                children: [
                  const TextSpan(
                    text: 'Transaction ID: ',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: data.transactionId!),
                ],
              ),
            ),
          ],

          // Show dispute_photo (not photo)
          if (hasPhoto) ...[
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: () => _openViewer(context, data.disputePhoto!),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  data.disputePhoto!,
                  height: 100.h,
                  width: 140.w,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 100.h,
                    width: 140.w,
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey[400],
                      size: 28.sp,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openViewer(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(10.w),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
