class ModelImagesProduct {
  final String imageId;
  final String productId;
  final String urlImage;

  ModelImagesProduct({
    required this.imageId,
    required this.productId,
    required this.urlImage,
  });

  // دالة لتحويل البيانات من Firestore إلى ModelImagesProduct
  factory ModelImagesProduct.fromFirestore(
      Map<String, dynamic> firestoreData, String documentId) {
    return ModelImagesProduct(
      imageId: documentId,  // يمكن استخدام الـ documentId كـ imageId إذا لم يكن موجودًا في Firestore
      productId: firestoreData['productId'] ?? '', // تأكد من وجود `productId` في البيانات
      urlImage: firestoreData['urlImage'] ?? '', // تأكد من وجود `urlImage` في البيانات
    );
  }
}
