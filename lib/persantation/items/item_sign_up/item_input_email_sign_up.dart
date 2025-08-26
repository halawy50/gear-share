
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputEmailSignUp(BuildContext context){
  return TextField(
    focusNode: Static.emailFocusSignUp,
    onSubmitted: (_){
      FocusScope.of(context).requestFocus(Static.passwordFocusSignUp);
    },
    controller: Static.emailControllerSignUp,
    decoration: const InputDecoration(

      labelText: 'البريد الإلكتروني',
      border: OutlineInputBorder(),

      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: ColorConstant.green
        )
      )
    ),
  );
}