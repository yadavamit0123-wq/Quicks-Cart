class WholesaleProductModel {
  final bool result;
  final ProductData products;

  WholesaleProductModel({required this.result, required this.products});

  factory WholesaleProductModel.fromJson(Map<String, dynamic> json) {
    return WholesaleProductModel(
      result: json['result'] ?? false,
      products: json['products'] != null
          ? ProductData.fromJson(json['products'])
          : ProductData(data: []),
    );
  }
}

class ProductData {
  final List<Product> data;

  ProductData({required this.data});

  factory ProductData.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    List<Product> productList = list.map((i) => Product.fromJson(i)).toList();

    return ProductData(data: productList);
  }

  bool get isEmpty => data.isEmpty;
}

class Product {
  final int id;
  final String slug;
  final String name;
  final List<String> photos;
  final String thumbnailImage;
  final double basePrice;
  final double baseDiscountedPrice;
  final String discountPercentage;
  final bool todaysDeal;
  final bool featured;
  final String unit;
  final double discount;
  final String discountType;
  final double rating;
  final int sales;
  final ProductLinks links;

  Product({
    required this.id,
    required this.slug,
    required this.name,
    required this.photos,
    required this.thumbnailImage,
    required this.basePrice,
    required this.baseDiscountedPrice,
    required this.discountPercentage,
    required this.todaysDeal,
    required this.featured,
    required this.unit,
    required this.discount,
    required this.discountType,
    required this.rating,
    required this.sales,
    required this.links,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    var photosList = json['photos'] != null
        ? List<String>.from(json['photos'])
        : <String>[];
    return Product(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      photos: photosList,
      thumbnailImage: json['thumbnail_image']?.toString() ?? '',
      basePrice:
          double.tryParse(json['base_price']?.toString() ?? '0') ?? 0.0,
      baseDiscountedPrice:
          double.tryParse(json['base_discounted_price']?.toString() ?? '0') ??
              0.0,
      discountPercentage: json['discount_percentage']?.toString() ?? '',
      todaysDeal: json['todays_deal'] == 1 ||
          json['todays_deal'] == true ||
          json['todays_deal']?.toString() == '1',
      featured: json['featured'] == 1 ||
          json['featured'] == true ||
          json['featured']?.toString() == '1',
      unit: json['unit']?.toString() ?? '',
      discount: double.tryParse(json['discount']?.toString() ?? '0') ?? 0.0,
      discountType: json['discount_type']?.toString() ?? '',
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      sales: json['sales'] is int
          ? json['sales']
          : int.tryParse(json['sales']?.toString() ?? '0') ?? 0,
      links: json['links'] != null && json['links'] is Map<String, dynamic>
          ? ProductLinks.fromJson(json['links'])
          : ProductLinks(details: '', reviews: ''),
    );
  }
}

class ProductLinks {
  final String details;
  final String reviews;

  ProductLinks({required this.details, required this.reviews});

  factory ProductLinks.fromJson(Map<String, dynamic> json) {
    return ProductLinks(
      details: json['details']?.toString() ?? '',
      reviews: json['reviews']?.toString() ?? '',
    );
  }
}
