
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputNameSignUp(BuildContext context){
  return TextField(

    focusNode: Static.nameFocusSignUp,
    onSubmitted: (_){
      FocusScope.of(context).requestFocus(Static.cityFocusSignUp);
    },
    controller: Static.nameControllerSignUp,
    decoration: const InputDecoration(

      labelText: 'الاسم بالكامل',
      border: OutlineInputBorder(),

      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: ColorConstant.green
        )
      )
    ),
  );
}