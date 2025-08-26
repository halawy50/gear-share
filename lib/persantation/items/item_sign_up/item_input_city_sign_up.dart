import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputCitySignUp() {
  // قائمة بمحافظات مصر
  final List<String> egyptGovernorates = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'الدقهلية',
    'البحر الأحمر',
    'البحيرة',
    'الفيوم',
    'الغربية',
    'الإسماعيلية',
    'المنوفية',
    'المنيا',
    'القليوبية',
    'الوادي الجديد',
    'السويس',
    'أسوان',
    'أسيوط',
    'بني سويف',
    'بورسعيد',
    'دمياط',
    'الشرقية',
    'جنوب سيناء',
    'كفر الشيخ',
    'مطروح',
    'الأقصر',
    'قنا',
    'شمال سيناء',
    'سوهاج',
  ];

  // إذا لم يتم تحديد مدينة بعد، قم بتعيين أول محافظة كخيار افتراضي
  Static.cityControllerSignUp.text = Static.cityControllerSignUp.text.isEmpty
      ? egyptGovernorates[0]
      : Static.cityControllerSignUp.text;

  return DropdownButtonFormField<String>(
    value: Static.cityControllerSignUp.text,
    items: egyptGovernorates.map((String city) {
      return DropdownMenuItem<String>(
        value: city,
        child: Text(city),
      );
    }).toList(),
    onChanged: (String? newValue) {
      if (newValue != null) {
        Static.cityControllerSignUp.text = newValue;
      }
    },
    decoration: const InputDecoration(
      labelText: 'المدينة',
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: ColorConstant.green,
        ),
      ),
    ),
    onSaved: (String? newValue) {
      if (newValue != null) {
        Static.cityControllerSignUp.text = newValue;
      }
    },
  );
}
