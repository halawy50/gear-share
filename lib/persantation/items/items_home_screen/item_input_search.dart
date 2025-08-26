
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputPhoneSignUp() {
  TextEditingController searchController = TextEditingController();
  return Row(
    children: [

      Expanded(
        flex: 90,
        child: TextField(
          controller: searchController,
          decoration: const InputDecoration(
            labelText: 'بحث',
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: ColorConstant.green,
              ),
            ),
          ),
        ),
      ),


      Expanded(
        flex: 20,
        child: IconButton(
          onPressed: () {},
          icon: Icon(Icons.search , size: 40,),
        ),
      ),

    ],
  );
}
