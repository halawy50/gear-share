  import 'dart:io';

  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:firebase_storage/firebase_storage.dart';
  import 'package:gear_share/constant/Static.dart';
  import 'package:gear_share/model/ModelPerson.dart';
  import 'package:uuid/uuid.dart';

  import '../model/ModelProduct.dart';
  import '../model/ModelImagesProduct.dart';

  class ProductService {

    final FirebaseFirestore _firestore = FirebaseFirestore.instance;
    static const int batchSize = 10; // عدد العناصر في كل دفعة

    // الحصول على منتجات حسب القسم
    Future<List<ModelProduct>> getProductsByCategory(
        String categoryId, {
          String? lastDocumentId,
        }) async {
      try {

        // إنشاء الاستعلام الأساسي
        Query query = _firestore.collection('products')
            .where('categoryId', isEqualTo: categoryId)
            .where('isBlocked', isEqualTo: false)
            .where('status', isEqualTo: 'accept');


        print('Query before lastDocumentId check: $query');

        // إذا كان هناك معرف للوثيقة الأخيرة، نستخدمه للصفحات
        if (lastDocumentId != null && lastDocumentId.isNotEmpty) {
          print('lastDocumentId is provided: $lastDocumentId');

          // الحصول على المستند الأخير
          DocumentSnapshot lastDoc = await _firestore
              .collection('products')
              .doc(lastDocumentId)
              .get();

          print('Document snapshot fetched for lastDocumentId');

          if (lastDoc.exists) {
            // تحديث الاستعلام ليبدأ بعد آخر مستند تم الحصول عليه
            query = query.startAfterDocument(lastDoc);
            print('Updated query with startAfterDocument');
          } else {
            print('lastDocumentId does not exist in Firestore');
          }
        }

        // تنفيذ الاستعلام والحصول على النتائج
        final querySnapshot = await query.get();
        print('Query snapshot fetched: ${querySnapshot.docs.length} documents');

        return querySnapshot.docs.map((doc) {
          print('Mapping document to ModelProduct');
          return ModelProduct.fromFirestore(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );
        }).toList();
      } catch (e) {
        print('Error fetching products by category: $e');
        rethrow;
      }
    }


    Future<List<ModelProduct>> getAllProduct(
      String? lastDocumentId,
    )
    async {
      final query = FirebaseFirestore.instance
          .collection('products')
          .where('isBlocked', isEqualTo: false)
          .where('status', isEqualTo: 'accept')
          .limit(batchSize);

      if (lastDocumentId != null) {
        query.startAfter([lastDocumentId]);
      }

      final querySnapshot = await query.get();
      return querySnapshot.docs.map((doc) => ModelProduct.fromDocument(doc)).toList();
    }


    Future<bool> uploadNewProductToFirestore({
      required String categoryId,
    }) async {
      try {

        final userId = FirebaseAuth.instance.currentUser?.uid;
        if (userId == null) throw Exception("المستخدم غير مسجل الدخول");

        final List<File?> images = Static.selectedImages.where((file) => file != null).toList();
        if (images.isEmpty) throw Exception("يجب اختيار صورة واحدة على الأقل للمنتج");

        final String productId = const Uuid().v4(); // fdfsdf44r42r2r3

        // متغير لتخزين أول رابط صورة فقط كـ default
        String? defaultPhotoUrl;

        for (int i = 0; i < images.length; i++) {
          final File imageFile = images[i]!; // image1.png
          final String imageId = const Uuid().v4(); // معرف الصورة
          final String storagePath = 'products/$productId/photo_$i.jpg';

          final Reference ref = FirebaseStorage.instance.ref().child(storagePath);
          final UploadTask uploadTask = ref.putFile(imageFile);
          final TaskSnapshot snapshot = await uploadTask;
          final String imageUrl = await snapshot.ref.getDownloadURL();

          // استخدم أول صورة فقط كـ default
          if (i == 0) defaultPhotoUrl = imageUrl;

          // حفظ معلومات الصورة في document منفصل داخل collection productImages
          final imageModel = ModelImagesProduct(
            imageId: imageId,
            productId: productId,
            urlImage: imageUrl,
          );

          await FirebaseFirestore.instance
              .collection('imagesProduct')
              .doc(imageId)
              .set({
            'imageId': imageModel.imageId,
            'productId': imageModel.productId,
            'urlImage': imageModel.urlImage,
          });
        }

        final int price = int.tryParse(Static.priceNewProductController.text.trim()) ?? 0;

        final Map<String, dynamic> productData = {
          'productId': productId,
          'categoryId': categoryId,
          'personId': userId,
          'nameCategory': Static.categoryNewProductController.text.trim(),
          'titleProduct': Static.titleNewProductController.text.trim(),
          'describe': Static.describeNewProductController.text.trim(),
          'price': price,
          'categoryPrice': Static.priceCategoryNewProductController.text.trim(),
          'status': StatusProduct.review.name,
          'defaultPhoto': defaultPhotoUrl ?? '',
          'numberPhoto': images.length,
          'isBlocked': false,
          'dateAddedProduct': FieldValue.serverTimestamp(),
        };

        await FirebaseFirestore.instance.collection('products').doc(productId).set(productData);

        print("✅ تم رفع المنتج والصور بنجاح");

        return true;
      } catch (e) {
        print("❌ فشل رفع المنتج: $e");
        return false;
      }
    }


    // الحصول على تفاصيل منتج كاملة
    Future<Map<String, dynamic>> getProductDetails(String productId) async {
      try {
        // 1. جلب بيانات المنتج
        final productDoc = await _firestore.collection('products').doc(productId).get();

        if (!productDoc.exists) {
          throw Exception('المنتج غير موجود');
        }

        final product = ModelProduct.fromFirestore(
          productDoc.data() as Map<String, dynamic>,
          productDoc.id,
        );

        // 2. جلب صور المنتج
        final imagesSnapshot = await _firestore
            .collection('imagesProduct')
            .where('productId', isEqualTo: productId)
            .get();

        final List<ModelImagesProduct> images = imagesSnapshot.docs
            .map((doc) => ModelImagesProduct.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id))
            .toList();

        // 3. جلب بيانات المالك
        final ownerDoc = await _firestore.collection('users').doc(product.personId).get();
        ModelPerson? owner;

        if (ownerDoc.exists) {
          owner = ModelPerson.fromFirestore(ownerDoc);
        }

        // إرجاع جميع البيانات مجمعة
        return {
          'product': product,
          'images': images,
          'owner': owner,
        };
      } catch (e) {
        print('Error getting product details: $e');
        rethrow;
      }
    }
    final FirebaseFirestore _firestore1 = FirebaseFirestore.instance;
// كاميرا
// دالة البحث عن المنتجات بناءً على النص المدخل
    Future<List<ModelProduct>> searchProducts(String searchQuery, {String? lastDocumentId}) async {
      if (searchQuery.isEmpty) {
        return [];
      }

      try {
        // تحويل نص البحث إلى أحرف صغيرة للبحث غير الحساس لحالة الأحرف
        searchQuery = searchQuery.toLowerCase();

        // جلب المنتجات المتاحة (غير محظورة ومقبولة)
        Query query = _firestore1.collection('products')
            .where('isBlocked', isEqualTo: false)
            .where('status', isEqualTo: 'accept');

        // تحديد حجم الصفحة
        query = query.limit(20); // زيادة الحد لضمان وجود نتائج كافية بعد التصفية

        // إذا كان هناك معرف للوثيقة الأخيرة، نستخدمه للتحميل المتتالي
        if (lastDocumentId != null && lastDocumentId.isNotEmpty) {
          DocumentSnapshot lastDoc = await _firestore1.collection('products').doc(lastDocumentId).get();
          if (lastDoc.exists) {
            query = query.startAfterDocument(lastDoc);
          }
        }

        // تنفيذ الاستعلام
        final querySnapshot = await query.get();

        // تصفية النتائج يدويًا للحصول على تطابق جزئي أو كلمات مشابهة
        List<ModelProduct> products = [];

        for (var doc in querySnapshot.docs) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          String title = (data['titleProduct'] ?? '').toLowerCase();
          String description = (data['description'] ?? '').toLowerCase();

          // البحث في العنوان والوصف
          if (title.contains(searchQuery) ||
              _hasPartialMatch(title, searchQuery) ||
              description.contains(searchQuery) ||
              _hasPartialMatch(description, searchQuery)) {
            products.add(ModelProduct.fromFirestore(data, doc.id));
          }
        }

        // اقتصار النتائج على 10 منتجات
        if (products.length > 10) {
          products = products.sublist(0, 10);
        }

        return products;
      } catch (e) {
        print('Error searching products: $e');
        return [];
      }
    }

// دالة للتحقق من وجود تطابق جزئي بين الكلمات
    bool _hasPartialMatch(String text, String query) {
      // تقسيم النص إلى كلمات
      List<String> words = text.split(' ');
      List<String> queryWords = query.split(' ');

      for (String word in words) {
        for (String queryWord in queryWords) {
          // تحقق مما إذا كانت الكلمة تبدأ بجزء من كلمة البحث
          if (word.length >= 3 && queryWord.length >= 3) {
            if (word.startsWith(queryWord) || queryWord.startsWith(word)) {
              return true;
            }

            // تحقق من تطابق جزئي إذا كانت الكلمات طويلة بما يكفي
            if (word.length >= 5 && queryWord.length >= 5) {
              // تحقق من وجود 3 أحرف متتالية مشتركة على الأقل
              for (int i = 0; i <= word.length - 3; i++) {
                String subWord = word.substring(i, i + 3);
                if (queryWord.contains(subWord)) {
                  return true;
                }
              }
            }
          }
        }
      }

      return false;
    }



  }
