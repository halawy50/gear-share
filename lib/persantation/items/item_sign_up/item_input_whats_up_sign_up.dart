
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputWhatsUpSignUp(BuildContext context){
  return TextField(
    focusNode: Static.whatsappFocusSignUp,
    onSubmitted: (_){
      FocusScope.of(context).requestFocus(Static.emailFocusSignUp);
    },
    controller: Static.whatsappControllerSignUp,
    keyboardType: TextInputType.phone, // استخدام لوحة المفاتيح الخاصة بالأرقام
    decoration: const InputDecoration(

      labelText: 'واتس اب (اختياري)',
      border: OutlineInputBorder(),

      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: ColorConstant.green
        )
      )
    ),
  );
}