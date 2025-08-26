import 'package:cloud_firestore/cloud_firestore.dart';

class ModelProduct {
  final String productId;
  final String categoryId;
  final String personId;
  final String nameCategory;
  final String titleProduct;
  final String describe;
  final int price;
  final String categoryPrice;
  final String city;
  StatusProduct status;
  final String defaultPhoto;
  final int numberPhoto;
  final bool isBlocked;
  final DateTime dateAddedProduct;

  ModelProduct({
    required this.productId,
    required this.categoryId,
    required this.personId,
    required this.nameCategory,
    required this.titleProduct,
    required this.describe,
    required this.price,
    required this.categoryPrice,
    required this.city,
    this.status = StatusProduct.accept,
    required this.defaultPhoto,
    required this.isBlocked,
    required this.numberPhoto,
    required this.dateAddedProduct,
  });

  factory ModelProduct.fromFirestore(Map<String, dynamic> json, String id) {
    return ModelProduct(
      productId: id,
      categoryId: json['categoryId'] ?? '',
      personId: json['personId'] ?? '',
      nameCategory: json['nameCategory'] ?? '',
      titleProduct: json['titleProduct'] ?? '',
      describe: json['describe'] ?? '',
      price: json['price'] ?? 0,
      categoryPrice: json['categoryPrice'] ?? '',
      city: json['city'] ?? '',
      isBlocked: json['isBlocked'] ?? false,
      status: _statusFromString(json['status']),
      defaultPhoto: json['defaultPhoto'] ?? '',
      numberPhoto: json['numberPhoto'] ?? 0,
      dateAddedProduct: (json['dateAddedProduct'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory ModelProduct.fromDocument(DocumentSnapshot doc) {
    return ModelProduct.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
  }

  static StatusProduct _statusFromString(String? value) {
    switch (value) {
      case 'reject':
        return StatusProduct.reject;
      case 'review':
        return StatusProduct.review;
      case 'accept':
      default:
        return StatusProduct.accept;
    }
  }
}

enum StatusProduct {
  accept,
  reject,
  review,
}
