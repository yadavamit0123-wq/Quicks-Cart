import 'dart:convert';

ProductQueriesResponse productQueriesResponseFromJson(String str) =>
    ProductQueriesResponse.fromJson(json.decode(str));

String productQueriesResponseToJson(ProductQueriesResponse data) =>
    json.encode(data.toJson());

class ProductQueriesResponse {
  bool? success;
  List<ProductQuery>? data;
  int? totalQueries;
  Pagination? pagination;

  ProductQueriesResponse({
    this.success,
    this.data,
    this.totalQueries,
    this.pagination,
  });

  factory ProductQueriesResponse.fromJson(Map<String, dynamic> json) =>
      ProductQueriesResponse(
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<ProductQuery>.from(
                json["data"].map((x) => ProductQuery.fromJson(x)),
              ),
        totalQueries: json["total_queries"],
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total_queries": totalQueries,
        "pagination": pagination?.toJson(),
      };
}

class ProductQuery {
  String? question;
  String? answer;
  String? askedAt;
  String? answeredAt;

  ProductQuery({
    this.question,
    this.answer,
    this.askedAt,
    this.answeredAt,
  });

  factory ProductQuery.fromJson(Map<String, dynamic> json) => ProductQuery(
        question: json["question"],
        answer: json["answer"],
        askedAt: json["asked_at"],
        answeredAt: json["answered_at"],
      );

  Map<String, dynamic> toJson() => {
        "question": question,
        "answer": answer,
        "asked_at": askedAt,
        "answered_at": answeredAt,
      };
}

class Pagination {
  int? currentPage;
  int? perPage;
  int? total;
  int? lastPage;

  Pagination({
    this.currentPage,
    this.perPage,
    this.total,
    this.lastPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        currentPage: json["current_page"],
        perPage: json["per_page"],
        total: json["total"],
        lastPage: json["last_page"],
      );

  Map<String, dynamic> toJson() => {
        "current_page": currentPage,
        "per_page": perPage,
        "total": total,
        "last_page": lastPage,
      };
}

ProductQueryStoreResponse productQueryStoreResponseFromJson(String str) =>
    ProductQueryStoreResponse.fromJson(json.decode(str));

class ProductQueryStoreResponse {
  bool? success;
  String? message;
  Map<String, dynamic>? data;

  ProductQueryStoreResponse({
    this.success,
    this.message,
    this.data,
  });

  factory ProductQueryStoreResponse.fromJson(Map<String, dynamic> json) =>
      ProductQueryStoreResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"],
      );
}
