import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';

Widget inputDetailsNewProduct() {
  return TextField(
    controller: Static.describeNewProductController,
    keyboardType: TextInputType.multiline,
    maxLines: null, // يسمح بعدد غير محدود من الأسطر حسب الكتابة
    minLines: 5,    // عدد الأسطر الظاهرة افتراضياً (يمكنك تغييره حسب الحاجة)
    decoration: const InputDecoration(
      labelText: 'تفاصيل',
      alignLabelWithHint: true, // يجعل العنوان يتماشى مع النص الطويل
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: ColorConstant.green),
      ),
    ),
  );
}
