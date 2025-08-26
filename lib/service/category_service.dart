import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gear_share/model/ModelCategory.dart';

class CategoryService {
  final int pageSize = 8;
  DocumentSnapshot? lastDocument;
  bool hasMore = true;


  /// جلب البيانات مع pagination
  Future<List<ModelCategory>> fetchCategoriesHomeScreen({bool loadMore = false}) async {
    try {
      Query query = FirebaseFirestore.instance
          .collection('categories')
          .orderBy('categoryID') // تأكد من وجود فهرس على هذا الحقل
          .limit(pageSize);

      if (loadMore && lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }

      QuerySnapshot snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        lastDocument = snapshot.docs.last;
      }

      if (snapshot.docs.length < pageSize) {
        hasMore = false;
      }

      return snapshot.docs.map((doc) {
        return ModelCategory.fromFirestore(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('🔥 خطأ أثناء تحميل التصنيفات: $e');
      return [];
    }
  }

  /// جلب البيانات مع pagination
  Future<List<ModelCategory>> fetchCategories() async {
    try {
      Query query = FirebaseFirestore.instance
          .collection('categories')
          .orderBy('categoryID');


      QuerySnapshot snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        lastDocument = snapshot.docs.last;
      }

      if (snapshot.docs.length < pageSize) {
        hasMore = false;
      }

      return snapshot.docs.map((doc) {
        return ModelCategory.fromFirestore(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('🔥 خطأ أثناء تحميل التصنيفات: $e');
      return [];
    }
  }



  /// إعادة تعيين الترقيم
  void resetPagination() {
    lastDocument = null;
    hasMore = true;
  }
}
