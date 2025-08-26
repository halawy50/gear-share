class ModelCategory {
  final String categoryID;
  final String titleCategory;
  final bool status;
  final String photo;

  // Constructor
  ModelCategory({
    required this.categoryID,
    required this.titleCategory,
    required this.status,
    required this.photo,
  });

  // تحويل البيانات من Firebase إلى ModelCategory
  factory ModelCategory.fromFirestore(Map<String, dynamic> firestoreData) {
    return ModelCategory(
      categoryID: firestoreData['categoryID'] ?? '',  // تعيين القيمة الافتراضية ''
      titleCategory: firestoreData['titleCategory'] ?? '', // تعيين القيمة الافتراضية ''
      status: firestoreData['status'] ?? false, // تعيين القيمة الافتراضية false
      photo: firestoreData['photo'] ?? '',  // تعيين القيمة الافتراضية ''
    );
  }

  // تحويل البيانات من ModelCategory إلى Map
  Map<String, dynamic> toMap() {
    return {
      'categoryID': categoryID,
      'titleCategory': titleCategory,
      'status': status,
      'photo': photo,
    };
  }
}
