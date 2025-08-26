
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputPhoneSignUp(BuildContext context) {
  return TextField(
    focusNode: Static.phoneFocusSignUp,
    onSubmitted: (_) {
      FocusScope.of(context).requestFocus(Static.whatsappFocusSignUp);
    },
    controller: Static.phoneControllerSignUp,
    keyboardType: TextInputType.phone, // استخدام لوحة المفاتيح الخاصة بالأرقام
    decoration: const InputDecoration(
      labelText: 'رقم الهاتف',
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: ColorConstant.green,
        ),
      ),
    ),
  );
}
