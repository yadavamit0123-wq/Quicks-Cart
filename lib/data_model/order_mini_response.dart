

import 'dart:convert';

OrderMiniResponse orderMiniResponseFromJson(String str) =>
    OrderMiniResponse.fromJson(json.decode(str));

String orderMiniResponseToJson(OrderMiniResponse data) =>
    json.encode(data.toJson());

class OrderMiniResponse {
  OrderMiniResponse({
    this.orders,
    this.links,
    this.meta,
    this.success,
    this.status,
  });

  List<Order>? orders;
  OrderMiniResponseLinks? links;
  Meta? meta;
  bool? success;
  int? status;

  factory OrderMiniResponse.fromJson(Map<String, dynamic> json) =>
      OrderMiniResponse(
        orders: json["data"] == null
            ? []
            : List<Order>.from(
          json["data"].map((x) => Order.fromJson(x)),
        ),
        links: OrderMiniResponseLinks.fromJson(json["links"]),
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        success: json["success"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(orders!.map((x) => x.toJson())),
    "links": links!.toJson(),
    "meta": meta?.toJson(),
    "success": success,
    "status": status,
  };
}

class Order {
  Order({
    this.id,
    this.code,
    this.userId,
    this.paymentType,
    this.paymentStatus,
    this.paymentStatusString,
    this.deliveryStatus,
    this.deliveryStatusString,
    this.grandTotal,
    this.date,
    this.shopName,
    this.shopLogo,
    this.links,
    this.items,
  });

  int? id;
  String? code;
  int? userId;
  String? paymentType;
  String? paymentStatus;
  String? paymentStatusString;
  String? deliveryStatus;
  String? deliveryStatusString;
  String? grandTotal;
  String? date;
  String? shopName;
  String? shopLogo;
  OrderLinks? links;
  List<OrderItem>? items;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json["id"],
    code: json["code"],
    userId: json["user_id"],
    paymentType: json["payment_type"],
    paymentStatus: json["payment_status"],
    paymentStatusString: json["payment_status_string"],
    deliveryStatus: json["delivery_status"],
    deliveryStatusString: json["delivery_status_string"],
    grandTotal: json["grand_total"],
    date: json["date"],

    shopName: json["shop_name"] ?? json["shope_name"],
    shopLogo: json["shop_logo"],
    links: json["links"] == null ? null : OrderLinks.fromJson(json["links"]),
    items: json["items"] == null
        ? []
        : List<OrderItem>.from(
        json["items"].map((x) => OrderItem.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "code": code,
    "user_id": userId,
    "payment_type": paymentType,
    "payment_status": paymentStatus,
    "payment_status_string": paymentStatusString,
    "delivery_status": deliveryStatus,
    "delivery_status_string": deliveryStatusString,
    "grand_total": grandTotal,
    "date": date,
    "shop_name": shopName,
    "shop_logo": shopLogo,
    "links": links?.toJson(),
    "items": items == null
        ? []
        : List<dynamic>.from(items!.map((x) => x.toJson())),
  };
}

class OrderItem {
  OrderItem({
    this.productId,
    this.productName,
    this.productThumbnailImage,
    this.price,
    this.qty,
    this.isReviewed,
    this.attributes,


  });

  int? productId;
  String? productName;
  String? productThumbnailImage;
  String? price;
  int? qty;
  int? isReviewed;
  List<String>? attributes;


  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json["product_id"],
    productName: json["product_name"],
    productThumbnailImage: json["product_thumbnail_image"],
    price: json["price"],
    qty: json["qty"],
    isReviewed: json["is_reviewed"],
    attributes: json["attributes"] == null
        ? []
        : json["attributes"] is List
        ? List<String>.from(
      json["attributes"].map((x) => x.toString()),
    )
        : [json["attributes"].toString()],
  );

  Map<String, dynamic> toJson() => {
    "product_id": productId,
    "product_name": productName,
    "product_thumbnail_image": productThumbnailImage,
    "price": price,
    "qty": qty,
    "is_reviewed": isReviewed,
    "attributes": attributes == null
        ? []
        : List<dynamic>.from(attributes!.map((x) => x)),
  };
}

class OrderLinks {
  OrderLinks({this.details});
  String? details;
  factory OrderLinks.fromJson(Map<String, dynamic> json) =>
      OrderLinks(details: json["details"]);
  Map<String, dynamic> toJson() => {"details": details};
}

class OrderMiniResponseLinks {
  OrderMiniResponseLinks({this.first, this.last, this.prev, this.next});
  dynamic first;
  dynamic last;
  dynamic prev;
  dynamic next;
  factory OrderMiniResponseLinks.fromJson(Map<String, dynamic> json) =>
      OrderMiniResponseLinks(
        first: json["first"],
        last: json["last"],
        prev: json["prev"],
        next: json["next"],
      );
  Map<String, dynamic> toJson() => {
    "first": first,
    "last": last,
    "prev": prev,
    "next": next,
  };
}

class Meta {
  Meta({this.currentPage, this.from, this.lastPage, this.path, this.perPage, this.to, this.total});
  int? currentPage;
  int? from;
  int? lastPage;
  String? path;
  int? perPage;
  int? to;
  int? total;
  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
    currentPage: json["current_page"],
    from: json["from"],
    lastPage: json["last_page"],
    path: json["path"],
    perPage: json["per_page"],
    to: json["to"],
    total: json["total"],
  );
  Map<String, dynamic> toJson() => {
    "current_page": currentPage,
    "from": from,
    "last_page": lastPage,
    "path": path,
    "per_page": perPage,
    "to": to,
    "total": total,
  };
}