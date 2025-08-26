
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/constant/images.dart';
import 'package:gear_share/persantation/items/item_sign_up/item_button_sign_up.dart';
import 'package:gear_share/persantation/items/item_sign_up/item_input_city_sign_up.dart';
import 'package:gear_share/persantation/items/item_sign_up/item_input_email_sign_up.dart';
import 'package:gear_share/persantation/items/item_sign_up/item_input_name_sign_up.dart';
import 'package:gear_share/persantation/items/item_sign_up/item_input_password_sign_up.dart';
import 'package:gear_share/persantation/items/item_sign_up/item_input_phone_sign_up.dart';
import 'package:gear_share/persantation/items/item_sign_up/item_input_whats_up_sign_up.dart';
import 'package:image_picker/image_picker.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  @override
  void initState() {
    super.initState();

    Static.nameControllerSignUp = TextEditingController();
    Static.cityControllerSignUp = TextEditingController();
    Static.phoneControllerSignUp = TextEditingController();
    Static.whatsappControllerSignUp = TextEditingController();
    Static.emailControllerSignUp = TextEditingController();
    Static.passwordControllerSignUp = TextEditingController();
    // إضافة Listeners لكل الحقول لتحديث القيم بشكل ديناميكي
    Static.nameControllerSignUp.addListener(() {
      setState(() {
        Static.nameSignUp = Static.nameControllerSignUp.text;
      });
    });
    Static.phoneControllerSignUp.addListener(() {
      setState(() {
        Static.phoneSignUp = Static.phoneControllerSignUp.text;
      });
    });
    Static.whatsappControllerSignUp.addListener(() {
      setState(() {
        Static.whatsappSignUp = Static.whatsappControllerSignUp.text;
      });
    });
    Static.emailControllerSignUp.addListener(() {
      setState(() {
        Static.emailSignUp = Static.emailControllerSignUp.text;
      });
    });
    Static.passwordControllerSignUp.addListener(() {
      setState(() {
        Static.passwordSignUp = Static.passwordControllerSignUp.text;
      });
    });
    Static.cityControllerSignUp.addListener(() {
      setState(() {
        Static.citySignUp = Static.cityControllerSignUp.text;
      });
    });
  }

  Future<void> _pickImageFromGallery() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        Static.selectedImage = File(pickedFile.path);
      });
    } else {
      print('لم يتم اختيار صورة');
    }
  }

  @override
  void dispose() {
    Static.nameControllerSignUp.dispose();
    Static.nameSignUp = '';

    Static.cityControllerSignUp.dispose();
    Static.citySignUp = '';

    Static.phoneControllerSignUp.dispose();
    Static.phoneSignUp = '';

    Static.whatsappControllerSignUp.dispose();
    Static.whatsappSignUp = '';

    Static.emailControllerSignUp.dispose();
    Static.emailSignUp = '';

    Static.passwordControllerSignUp.dispose();
    Static.passwordSignUp = '';

    Static.selectedImage = File('');
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          padding: EdgeInsets.all(10),
          width: double.infinity,
          height: double.infinity,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // المحاذاة من اليمين
              mainAxisAlignment: MainAxisAlignment.start,  // محاذاة العناصر من الأعلى
              children: [
                Container(

                  alignment: Alignment.centerRight, // محاذاة النص من اليمين
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "انشأ حساب جديد",
                          style: TextStyle(
                            color: ColorConstant.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                          textAlign: TextAlign.right, // محاذاة النص من اليمين
                        ),
                        Text(
                          "سجل الان وابدأ بتأجير اي شئ تمتلكه وابدأ بجني الارباح",
                          style: TextStyle(
                            color: ColorConstant.gray,
                            fontWeight: FontWeight.normal,
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.right, // محاذاة النص من اليمين
                        ),
                      ],
                    ),
                  ),
                ),


                Center(
                  child:  imageCategory(),
                ),
                //select Image
                SizedBox(height: 20),
                inputNameSignUp(context),
                SizedBox(height: 20),
                inputCitySignUp(),
                SizedBox(height: 20),
                inputPhoneSignUp(context),
                SizedBox(height: 20),
                inputWhatsUpSignUp(context),
                SizedBox(height: 20),
                inputEmailSignUp(context),
                SizedBox(height: 20),
                inputPasswordSignUp(),
                SizedBox(height: 20),

                buttonSignUp(context),
                SizedBox(height: 10),
                // الزر "لدي حساب بالفعل"
                Container(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(ColorConstant.white),
                      shape: MaterialStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: BorderSide(color: ColorConstant.green),
                        ),
                      ),
                      fixedSize: MaterialStateProperty.all(Size(double.infinity, 55)),
                    ),
                    onPressed: () {
                      Navigator.pop(context); // العودة إلى الشاشة السابقة
                    },
                    child: Text(
                      "لدي حساب بالفعل",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ColorConstant.green,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget imageCategory() {
    return Container(
      width: 100,
      height: 100,
      child: InkWell(
        onTap: _pickImageFromGallery,
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(1000), // دائرة كاملة
          ),
          clipBehavior: Clip.antiAlias, // مهم لقص المحتوى داخل الشكل الدائري
          child: Stack(
            children: [
              // صورة المستخدم أو لا شيء
              Static.selectedImage.path.isNotEmpty
                  ? Image.file(
                Static.selectedImage,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              )
                  : Container(),

              // صورة افتراضية شفافة
              Positioned(
                top: 20,
                bottom: 20,
                left: 20,
                right: 20,
                child: Opacity(
                  opacity: 0.3,
                  child: Image.asset(
                    Images.image,
                    width: 30,
                    height: 30,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
