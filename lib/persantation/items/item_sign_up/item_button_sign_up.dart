import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelPerson.dart';
import 'package:gear_share/service/server.dart';

/// ✅ زر تسجيل الدخول أو إنشاء حساب جديد
Widget buttonSignUp(BuildContext context) {
  Server server = Server();
  bool isLoading = false;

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

          /// ✅ إنشاء كائن الشخص
          ModelPerson modelPerson = ModelPerson(
            personId: '',
            name: Static.nameSignUp,
            phoneNumber: Static.phoneSignUp,
            whatsUp: Static.whatsappSignUp,
            email: Static.emailSignUp,
            photo: Static.phoneSignUp,
            city: Static.citySignUp,
            status: true,
            createdAt: Timestamp.now(),
          );

          /// ✅ بدأ التحميل
          setState(() => isLoading = true);

          /// ✅ تنفيذ عملية التسجيل
          String result = await handleSignUp(server, modelPerson, Static.passwordSignUp);


          /// ✅ معالجة النتيجة
          if (result == 'success') {
              String resultSignIn = await server.signInWithEmailAndCheckStatus(
                  email: "${Static.emailSignUp}",
                  password: "${Static.passwordSignUp}"
              );
              if (resultSignIn == 'success') {
                showMessage(context, "تم أنشاء حساب بنجاح");

                Navigator.pushReplacementNamed(context, AppRoutes.mainPage);

                setState(() => isLoading = false);
              } else {
                showMessage(context, resultSignIn);
                setState(() => isLoading = false);
              }
          } else {
            showMessage(context, result);
            setState(() => isLoading = false);

          }
        },
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
          "انشأ حساب جديد",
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

/// ✅ دالة التحقق من صحة الحقول
bool _validateInputs(BuildContext context) {
  if (Static.selectedImage.path.isEmpty) {
    showMessage(context, "اختار صورة");
    return false;
  }
  if (Static.nameSignUp.isEmpty) {
    showMessage(context, "ادخل الاسم بالكامل");
    return false;
  }

  if (Static.citySignUp.isEmpty) {
    showMessage(context, "برجاء اختيار المدينة");
    return false;
  }

  if (Static.phoneSignUp.isEmpty) {
    showMessage(context, "ادخل رقم الهاتف");
    return false;
  }

  if (Static.emailSignUp.isEmpty) {
    showMessage(context, "برجاء إدخال البريد الإلكتروني");
    return false;
  }

  if (!isValidEmail(Static.emailSignUp)) {
    showMessage(context, "صيغة البريد الإلكتروني غير صحيحة");
    return false;
  }

  if (Static.passwordSignUp.isEmpty) {
    showMessage(context, "برجاء إدخال كلمة المرور");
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

/// ✅ التحقق من صحة الإيميل
bool isValidEmail(String email) {
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  return emailRegex.hasMatch(email);
}

/// ✅ تسجيل مستخدم جديد باستخدام Server
Future<String> handleSignUp(Server server, ModelPerson person, String password) async {
  try {
    String result = await server.signUpWithModelPerson(
      selectedImage: Static.selectedImage,
      person: person,
      password: password,
    );
    return result == 'success' ? 'success' : result;
  } catch (e) {
    return "حدث خطأ: ${e.toString()}";
  }
}
