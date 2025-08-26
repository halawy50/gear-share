
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/service/server.dart';

Widget buttonSignIn(BuildContext context) {
  Server server = Server();
  bool isCheckUserAdmin = false;

  return StatefulBuilder(
    builder: (context, setState) {
      return ElevatedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(ColorConstant.green),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          ),
          fixedSize: WidgetStatePropertyAll(Size(double.maxFinite, 55)),
        ),
        onPressed: () async {
          // التحقق من البريد وكلمة المرور
          if (Static.email.isEmpty) {
            showMessage(context, "برجاء إدخال البريد الإلكتروني");
            return;
          }

          if (!isValidEmail(Static.email)) {
            showMessage(context, "صيغة البريد الإلكتروني غير صحيحة");
            return;
          }

          if (Static.password.isEmpty) {
            showMessage(context, "برجاء إدخال كلمة المرور");
            return;
          }

          // بداية التحميل
          setState(() => isCheckUserAdmin = true);

          String resultSignIn = await server.signInWithEmailAndCheckStatus(
            email: Static.email,
            password: Static.password,
          );

          if (resultSignIn == 'success') {
            Navigator.pushReplacementNamed(context, AppRoutes.mainPage);
          } else {
            showMessage(context, resultSignIn);
          }

          // إنهاء التحميل
          setState(() => isCheckUserAdmin = false);
        },
        child: isCheckUserAdmin
            ? CircularProgressIndicator(color: ColorConstant.white)
            : Text(
          "تسجيل الدخول",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: ColorConstant.white,
          ),
        ),
      );
    },
  );
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: Duration(seconds: 2),
      backgroundColor: Colors.blue,
    ),
  );
}

bool isValidEmail(String email) {
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  return emailRegex.hasMatch(email);
}
