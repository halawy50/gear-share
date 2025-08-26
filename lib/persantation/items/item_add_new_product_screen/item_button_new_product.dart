import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelPerson.dart';
import 'package:gear_share/persantation/screens/main_screen/main_page.dart';
import 'package:gear_share/service/productService.dart';
import 'package:gear_share/service/server.dart';

/// ✅ زر إضافة منتج جديد مع شاشة تحميل ومعالجة الحالة
Widget buttonNewProduct() {
  ProductService productService = ProductService();
  bool isLoading = false;  // متغير للتحكم في حالة التحميل

  return StatefulBuilder(
    builder: (context, setState) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorConstant.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          fixedSize: const Size(double.maxFinite, 55),
        ),
        onPressed: () async {
          /// ✅ التحقق من صحة البيانات
          if (!_validateInputs(context)) return;

          /// ✅ عرض شاشة التحميل
          showLoadingDialog(context);

          /// ✅ بدأ التحميل
          setState(() {
            isLoading = true;
            Static.isLoadingMainPage = true;
          });

          try {
            bool result = await productService.uploadNewProductToFirestore(
                categoryId: Static.selectedCategory!.categoryID);

            /// ✅ إغلاق شاشة التحميل
            Navigator.of(context, rootNavigator: true).pop();

            /// ✅ معالجة النتيجة
            if (result == true) {
              setState(() {
                Static.isLoadingMainPage = false;
                isLoading = false;

                // إعادة تعيين المراقبة والبيانات
                reStartAddProductItem();
              });

              showMessage(context, "تم اضافة المنتج بنجاح");

              // التنقل إلى الصفحة الرئيسية
              Navigator.pushReplacementNamed(context, AppRoutes.mainPage);
            } else {
              setState(() {
                Static.isLoadingMainPage = false;
                isLoading = false;
              });

              showMessage(context, "حدث خطأ ما");
            }
          } catch (e) {
            /// ✅ معالجة الأخطاء
            // إغلاق شاشة التحميل في حالة حدوث خطأ
            Navigator.of(context, rootNavigator: true).pop();

            setState(() {
              Static.isLoadingMainPage = false;
              isLoading = false;
            });

            showMessage(context, "حدث خطأ: ${e.toString()}");
          }
        },
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)  // مؤشر التحميل
            : const Text(
          "اضف منتج جديد",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    },
  );
}

/// ✅ دالة عرض شاشة التحميل
void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // لمنع إغلاق الشاشة بالنقر خارجها
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(
                color: ColorConstant.green,
              ),
              SizedBox(height: 20),
              Text(
                "جاري رفع المنتج...",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// ✅ دالة إعادة تعيين جميع بيانات المنتج الجديد
void reStartAddProductItem() {
  // إعادة تعيين وحدات التحكم في الإدخال
  Static.titleNewProductController = TextEditingController();
  Static.categoryNewProductController = TextEditingController();
  Static.priceNewProductController = TextEditingController();
  Static.priceCategoryNewProductController = TextEditingController();
  Static.describeNewProductController = TextEditingController();

  // إعادة تعيين قيم النصوص
  Static.titleNewProduct = '';
  Static.categoryNewProduct = '';
  Static.priceyNewProduct = '';
  Static.priceCategoryNewProduct = '';
  Static.describeNewProduct = '';

  // إعادة تعيين الصور المحددة
  Static.selectedImages = List.generate(5, (_) => null);

  // إعادة تعيين الفئة المحددة (اختياري - حسب احتياجك)
  // Static.selectedCategory = null; // قم بإلغاء التعليق إذا كنت ترغب في إعادة تعيين الفئة المحددة أيضًا
}




/// ✅ دالة التحقق من صحة الحقول
bool _validateInputs(BuildContext context) {
  if (Static.titleNewProduct.isEmpty) {
    showMessage(context, "ادخل اسم المنتج");
    return false;
  }
  if (Static.pickedImagesCount == 0) {
    showMessage(context, "⚠️ اختر صورة واحدة على الأقل للمنتج");
    return false;
  }

  if (Static.selectedImages.isEmpty) {
    showMessage(context, "اختر صورة واحدة علي الاقل");
    return false;
  }

  if (Static.priceyNewProduct.isEmpty) {
    showMessage(context, "ادخل السعر");
    return false;
  }

  int price = int.parse(Static.priceyNewProduct);
  if (price < 5) {
    showMessage(context, "يجب ان يكون السعر اكبر من 5 جنيه");
    return false;
  }

  if (Static.describeNewProduct.isEmpty) {
    showMessage(context, "ادخل تفاصيل للمنتج");
    return false;
  }

  return true;
}

/// ✅ دالة عرض الرسائل
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.blue,
    ),
  );
}