class RefundDetailsModel {
  final bool success;
  final String message;
  final RefundDetailsData data;

  RefundDetailsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory RefundDetailsModel.fromJson(Map<String, dynamic> json) {
    return RefundDetailsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: RefundDetailsData.fromJson(json['data']),
    );
  }
}

class RefundDetailsData {
  final int id;
  final String refundCode;
  final int userId;
  final int orderId;
  final int orderDetailId;
  final int sellerId;
  final int sellerApproval;
  final int adminApproval;
  final double refundAmount;
  final String reason;
  final String? disputeReason;
  final String? disputeRefundStatus;
  //final String? disputeImages;
  final List<String> disputeImages;
  final String? adminDisputeRejectReason;
  final String? disputeRefundCreatedAt;
  final String? refundApprovalDatetime;
  final String? disputeRefundApprovalDatetime;
  final String? sellerRefundApprovalDatetime;
  final String? disputePhoto;
  final int disputeAdminApproval;
  final List<String> images;
  final int adminSeen;
  final int refundStatus;
  final String? rejectReason;
  final String preferredPaymentChannel;
  final int? paymentInformationId;
  final String? transactionId;
  final String? photo;
  final String? adminRejectReason;
  final String createdAt;
  final String updatedAt;
  final RefundOrder order;
  final RefundSeller seller;
  final RefundUser user;
  final RefundOrderDetail orderDetail;
  final RefundAdmin admin;

  RefundDetailsData({
    required this.id,
    required this.refundCode,
    required this.userId,
    required this.orderId,
    required this.orderDetailId,
    required this.sellerId,
    required this.sellerApproval,
    required this.adminApproval,
    required this.refundAmount,
    required this.reason,
    this.disputeReason,
    this.disputeRefundStatus,
    required this.disputeImages,
    this.adminDisputeRejectReason,
    this.disputeRefundCreatedAt,
    this.refundApprovalDatetime,
    this.disputeRefundApprovalDatetime,
    this.sellerRefundApprovalDatetime,
    this.disputePhoto,
    required this.disputeAdminApproval,
    required this.images,
    required this.adminSeen,
    required this.refundStatus,
    this.rejectReason,
    required this.preferredPaymentChannel,
    this.paymentInformationId,
    this.transactionId,
    this.photo,
    this.adminRejectReason,
    required this.createdAt,
    required this.updatedAt,
    required this.order,
    required this.seller,
    required this.user,
    required this.orderDetail,
    required this.admin,
  });


  factory RefundDetailsData.fromJson(Map<String, dynamic> json) {
    return RefundDetailsData(
      id: json['id'] ?? 0,
      refundCode: json['refund_code']?.toString() ?? '',
      userId: json['user_id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      orderDetailId: json['order_detail_id'] ?? 0,
      sellerId: json['seller_id'] ?? 0,
      sellerApproval: json['seller_approval'] ?? 0,
      adminApproval: json['admin_approval'] ?? 0,
      refundAmount: (json['refund_amount'] ?? 0).toDouble(),
      reason: json['reason']?.toString() ?? '',
      disputeReason: json['dispute_reason']?.toString(),
      disputeRefundStatus: json['dispute_refund_status']?.toString(),
      disputeImages: json['dispute_images'] != null && json['dispute_images'] is List
          ? List<String>.from(json['dispute_images'].map((x) => x.toString()))
          : [],
      adminDisputeRejectReason: json['admin_dispute_reject_reason']?.toString(),
      disputeRefundCreatedAt: json['dispute_refund_created_at']?.toString(),
      refundApprovalDatetime: json['refund_approval_datatime']?.toString(),
      disputeRefundApprovalDatetime: json['dispute_refund_approval_datatime']?.toString(),
      sellerRefundApprovalDatetime: json['seller_refund_approval_datatime']?.toString(),
      disputePhoto: json['dispute_photo']?.toString(),
      disputeAdminApproval: json['dispute_admin_approval'] ?? 0,

      images: json['images'] != null ? List<String>.from(json['images'].map((x) => x.toString())) : [],
      adminSeen: json['admin_seen'] ?? 0,
      refundStatus: json['refund_status'] ?? 0,

      rejectReason: json['reject_reason']?.toString(),
      preferredPaymentChannel: json['preferred_payment_channel']?.toString() ?? '',
      paymentInformationId: json['payment_information_id'] != null ? int.tryParse(json['payment_information_id'].toString()) : null,
      transactionId: json['transaction_id']?.toString(),
      photo: json['photo']?.toString(),
      adminRejectReason: json['admin_reject_reason']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',

      order: RefundOrder.fromJson(json['order'] ?? {}),
      seller: RefundSeller.fromJson(json['seller'] ?? {}),
      user: RefundUser.fromJson(json['user'] ?? {}),
      orderDetail: RefundOrderDetail.fromJson(json['order_detail'] ?? {}),
      admin: RefundAdmin.fromJson(json['admin'] ?? {}),
    );
  }
  /// 0 = Pending, 1 = Approved, 2 = Rejected
  String get sellerApprovalLabel {
    switch (sellerApproval) {
      case 1:
        return 'Approved';
      case 2:
        return 'Rejected';
      default:
        return 'Pending';
    }
  }

  /// 0 = Pending, 1 = Approved, 2 = Rejected
  String get adminApprovalLabel {
    switch (adminApproval) {
      case 1:
        return 'Approved';
      case 2:
        return 'Rejected';
      default:
        return 'Pending';
    }
  }
}

class RefundOrder {
  final String deliveredDate;
  final bool disputeEligible;

  RefundOrder({required this.deliveredDate, required this.disputeEligible});

  factory RefundOrder.fromJson(Map<String, dynamic> json) {
    return RefundOrder(
      deliveredDate: json['delivered_date'] ?? '',
      disputeEligible: json['dispute_eligible'] ?? false,
    );
  }
}

class RefundSeller {
  final int id;
  final String name;
  final String avatar;

  RefundSeller({required this.id, required this.name, required this.avatar});

  factory RefundSeller.fromJson(Map<String, dynamic> json) {
    return RefundSeller(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? '',
    );
  }
}

class RefundUser {
  final int id;
  final String name;
  final String avatar;

  RefundUser({required this.id, required this.name, required this.avatar});

  factory RefundUser.fromJson(Map<String, dynamic> json) {
    return RefundUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? '',
    );
  }
}

class RefundOrderDetail {
  final int refundDays;
  final int disputeRefundDays;
  final RefundProduct product;

  RefundOrderDetail({
    required this.refundDays,
    required this.disputeRefundDays,
    required this.product,
  });

  factory RefundOrderDetail.fromJson(Map<String, dynamic> json) {
    return RefundOrderDetail(
      refundDays: json['refund_days'] ?? 0,
      disputeRefundDays: json['dispute_refund_days'] ?? 0,
      product: RefundProduct.fromJson(json['product'] ?? {}),
    );
  }
}

class RefundProduct {
  final int id;
  final String name;
  final double price;
  final String thumbnailUrl;

  RefundProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.thumbnailUrl,
  });

  factory RefundProduct.fromJson(Map<String, dynamic> json) {
    return RefundProduct(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      thumbnailUrl: json['thumbnail_url'] ?? '',
    );
  }
}

class RefundAdmin {
  final String name;
  final String avatar;

  RefundAdmin({required this.name, required this.avatar});

  factory RefundAdmin.fromJson(Map<String, dynamic> json) {
    return RefundAdmin(
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? '',
    );
  }
}

// class DisputReason {
//   final int id;
//   final String reason;
//   DisputReason({required this.id, required this.reason});
//   factory DisputReason.fromJson(Map<String, dynamic> j) =>
//       DisputReason(id: j['id'], reason: j['reason']);
// }
class DisputReason {
  final int id;
  final String reason;
  DisputReason({required this.id, required this.reason});
  factory DisputReason.fromJson(Map<String, dynamic> j) =>
      DisputReason(id: j['id'], reason: j['reason']);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is DisputReason && other.id == id;

  @override
  int get hashCode => id.hashCode;
}