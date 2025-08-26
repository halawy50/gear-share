
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget itemInputTitleNewProduct(){
  return TextField(
    controller: Static.titleNewProductController,
    decoration: const InputDecoration(
        labelText: 'اسم المنتج',
        border: OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: ColorConstant.green
            )
        )
    ),
  );
}