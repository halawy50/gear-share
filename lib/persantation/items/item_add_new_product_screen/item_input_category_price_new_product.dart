import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputCategoryPriceNewProduct() {
  final List<String> categoryPrice = [
    'يومي',
    'شهري',
  ];

  // Check if the current controller value is in the list, otherwise use the first item
  if (!categoryPrice.contains(Static.priceCategoryNewProductController.text)) {
    Static.priceCategoryNewProductController.text = categoryPrice[0];
  }

  return DropdownButtonFormField<String>(
    value: Static.priceCategoryNewProductController.text,
    items: categoryPrice.map((String categoryPriceParams) {
      return DropdownMenuItem<String>(
        value: categoryPriceParams,
        child: Text(categoryPriceParams),
      );
    }).toList(),
    onChanged: (String? newValue) {
      if (newValue != null) {
        Static.priceCategoryNewProductController.text = newValue;
      }
    },
    decoration: const InputDecoration(
      labelText: 'الدفع',
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: ColorConstant.green,
        ),
      ),
    ),
    onSaved: (String? newValue) {
      if (newValue != null) {
        Static.priceCategoryNewProductController.text = newValue;
      }
    },
  );
}