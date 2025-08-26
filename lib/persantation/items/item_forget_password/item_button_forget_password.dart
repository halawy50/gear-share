import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelPerson.dart';
import 'package:gear_share/service/server.dart';

/// ✅ زر تسجيل الدخول أو إنشاء حساب جديد
Widget buttonForgetPassword(BuildContext context) {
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

          if (!_validateInputs(context)) return;

          setState(() => isLoading = true);

          String result = await server.forgetPassword(Static.forgetPasswordByEmail);
          showMessage(context, "${result}");

          setState(() => isLoading = false);


        },
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
          "ارسل راط اعادة التعيين",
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

  if (Static.forgetPasswordByEmail.isEmpty) {
    showMessage(context, "برجاء إدخال البريد الإلكتروني");
    return false;
  }

  if (!isValidEmail(Static.forgetPasswordByEmail)) {
    showMessage(context, "صيغة البريد الإلكتروني غير صحيحة");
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

