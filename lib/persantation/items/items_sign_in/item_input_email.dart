
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputEmail(BuildContext context){
  return TextField(
    focusNode: Static.emailFocus,
    onSubmitted: (_){
      FocusScope.of(context).requestFocus(Static.passwordFocus);
    },
    controller: Static.emailController,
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