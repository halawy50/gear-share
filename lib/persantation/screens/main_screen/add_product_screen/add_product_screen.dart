import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/persantation/items/item_add_new_product_screen/item_button_new_product.dart';
import 'package:gear_share/persantation/items/item_add_new_product_screen/item_input_category_new_product.dart';
import 'package:gear_share/persantation/items/item_add_new_product_screen/item_input_category_price_new_product.dart';
import 'package:gear_share/persantation/items/item_add_new_product_screen/item_input_details_new_product.dart';
import 'package:gear_share/persantation/items/item_add_new_product_screen/item_input_price_new_product.dart';
import 'package:image_picker/image_picker.dart';

import '../../../items/item_add_new_product_screen/item_input_title_new_product.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {

  Future<void> _pickImage(int index) async {
    final XFile? pickedImage = await Static.picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        Static.selectedImages[index] = File(pickedImage.path);
      });
    }
  }
  @override
  void initState() {
    super.initState();

    // إضافة Listeners لكل الحقول لتحديث القيم بشكل ديناميكي
    Static.titleNewProductController.addListener(() {
      setState(() {
        Static.titleNewProduct = Static.titleNewProductController.text;
      });
    });

    Static.categoryNewProductController.addListener(() {
      setState(() {
        Static.categoryNewProduct = Static.categoryNewProductController.text;
      });
    });


    Static.categoryNewProductController.addListener(() {
      setState(() {
        Static.categoryNewProduct = Static.categoryNewProductController.text;
      });
    });

    Static.priceNewProductController.addListener(() {
      setState(() {
        Static.priceyNewProduct = Static.priceNewProductController.text;
      });
    });

    Static.priceCategoryNewProductController.addListener(() {
      setState(() {
        Static.priceCategoryNewProduct = Static.priceCategoryNewProductController.text;
      });
    });



    Static.describeNewProductController.addListener(() {
      setState(() {
        Static.describeNewProduct = Static.describeNewProductController.text;
      });
    });


  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: EdgeInsets.only(top: 20 , left: 10 , right: 10 , bottom: 10),
        child: SafeArea(child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text("اضافة منتج" , style: TextStyle(
                color: ColorConstant.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
                textAlign: TextAlign.right,
              ),

              Text("ستقوم بتأجيره للأخريين" , style: TextStyle(
                color: ColorConstant.gray,
                fontSize: 18,
                fontWeight: FontWeight.normal,
              ),
                textAlign: TextAlign.right,
              ),

              SizedBox(height: 15,),


              //title new Product
              itemInputTitleNewProduct(),

              SizedBox(height: 15,),

              Text("اختار صور المنتج (${Static.pickedImagesCount}/5)" , style: TextStyle(
                color: ColorConstant.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
                textAlign: TextAlign.right,
              ),

              Text("صورة واحدة علي الاقل" , style: TextStyle(
                color: ColorConstant.gray,
                fontSize: 18,
                fontWeight: FontWeight.normal,
              ),
                textAlign: TextAlign.right,
              ),

              SizedBox(height: 15,),


              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () => _pickImage(index),
                      child: Container(
                        width: 100,
                        height: 150,
                        margin: EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          color: Static.selectedImages[index] == null ? Color(0xFFD9D9D9) : null,
                        ),
                        alignment: Alignment.center,
                        child: Static.selectedImages[index] == null
                            ? Text(
                          "اضف صورة",
                          style: TextStyle(
                            color: Color(0xFF828282),
                            fontWeight: FontWeight.normal,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        )
                            : Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                Static.selectedImages[index]!,
                                width: 100,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                            ),
                            // أيقونة الحذف
                            Positioned(
                              top: 5,
                              right: 5,
                              child: GestureDetector(
                                onTap: () {
                                  // دالة لحذف الصورة
                                  setState(() {
                                    Static.selectedImages[index] = null;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),

              SizedBox(height: 25,),

              //Category new Product
              inputCategoryNewProduct(),

              SizedBox(height: 25,),


              Container(
                child: Row(
                  children: [

                    Expanded(
                      flex: 1,
                      child: itemInputPriceNewProduct(), // Change to a different widget for price value
                    ),

                    SizedBox(width: 10), // Add spacing between inputs

                    Expanded(
                      flex: 1,
                      child: inputCategoryPriceNewProduct(),
                    ),

                  ],
                ),
              ),

              SizedBox(height: 25,),

              //Details new Product
              inputDetailsNewProduct(),

              SizedBox(height: 25,),

              buttonNewProduct()

            ],
          ),
        )),
      ),
    );
  }

  void reStartAddProductItem() {
    Static.titleNewProductController = TextEditingController();
    Static.priceCategoryNewProductController = TextEditingController();
    Static.priceNewProductController = TextEditingController();
    Static.describeNewProductController = TextEditingController();

    // إعادة تعيين selectedImages إلى قيمتها الأولية (فارغة أو null)
    Static.selectedImages = List.generate(5, (_) => null); // إذا كنت تريد إعادة تعيين الصور إلى 5 صور فارغة

    // إعادة تعيين القيم النصية إلى قيمها الأولية
    Static.titleNewProduct = '';
    Static.priceyNewProduct = '';
    Static.priceCategoryNewProduct = '';
    Static.describeNewProduct = '';
  }

}
