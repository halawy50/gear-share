
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget itemInputPriceNewProduct(){
  return TextField(
    controller: Static.priceNewProductController,
    keyboardType: TextInputType.number,

    decoration: const InputDecoration(
        labelText: 'السعر',
        border: OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: ColorConstant.green
            )
        )
    ),
  );
}