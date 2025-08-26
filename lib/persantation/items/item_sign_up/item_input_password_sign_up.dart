import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputPasswordSignUp() {
  bool isObscure = true; // يُعرف خارج builder

  return StatefulBuilder(
    builder: (context, setState) {
      return TextField(
        focusNode: Static.passwordFocusSignUp,
        controller: Static.passwordControllerSignUp,
        obscureText: isObscure,
        decoration: InputDecoration(
          labelText: 'كلمة المرور',
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(
              isObscure ? Icons.visibility_off : Icons.visibility,
            ),
            onPressed: () {
              // تغيير الحالة عند الضغط
              isObscure = !isObscure;
              setState(() {}); // إعادة بناء الواجهة
            },
          ),
            focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                    color: ColorConstant.green
                )
            )
        ),
      );
    },
  );
}
