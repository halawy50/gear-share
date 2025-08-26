
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputForgetPassword(BuildContext context){
  return TextField(
    controller: Static.forgetPasswordByEmailController,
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