import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/constant/images.dart';
import 'package:gear_share/persantation/items/items_sign_in/item_button_sign_in.dart';
import 'package:gear_share/persantation/items/items_sign_in/item_input_password.dart';
import 'package:gear_share/service/server.dart';

import '../../../items/items_sign_in/item_input_email.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {


  @override
  void initState() {
    super.initState();

    //listener Email
    Static.emailController.addListener(() {
      setState(() {
        Static.email = Static.emailController.text;
      });
    });

    //listener Password
    Static.passwordController.addListener(() {
      setState(() {
        Static.password = Static.passwordController.text;
      });
    });
  }
  @override
  void dispose() {
    Static.emailController.dispose();
    Static.passwordController.dispose();
    Static.email = '';
    Static.password = '';
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    // تعديل الـ System UI بعد بناء الشاشة
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
        statusBarColor: ColorConstant.green,
        systemNavigationBarColor: ColorConstant.white, // جعل الخلفية شفافة
        systemNavigationBarIconBrightness: Brightness.light, // لون الأيقونات
    ));



    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Container(
          color: ColorConstant.white,
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.center,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
            
                Image.asset(Images.signIn , width: double.infinity, height: 250,),
                SizedBox(height: 20,),
                Text("تسجيل الدخول", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold , color: ColorConstant.black),),
                Text("ابدأ تأجير أدواتك الآن بسهولة", style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal , color: ColorConstant.gray),),
            
                SizedBox(height: 20,),
            
                //input Email
                inputEmail(context),
            
                SizedBox(height: 20,),
            
                //input Password
                inputPassword(),

                Container(
                  width: double.infinity,
                  alignment: Alignment.topLeft,
                  child:   TextButton(onPressed: (){
                    Navigator.pushNamed(context, AppRoutes.forgetPasswordScreen);
                  }, child:
                  Text("هل نسيت كلمة السر"
                    , style: TextStyle(color: ColorConstant.green)
                    , textAlign: TextAlign.right,
                  )
                    ,),
                ),

            
                SizedBox(height: 10,),
            
            
                //button SignIn
                buttonSignIn(context),

                SizedBox(height: 10,),

                //button SignUp
                Container(
                  width: double.infinity,
                  height: 55,
                  child:  ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(ColorConstant.white),
                      shape: MaterialStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: BorderSide(color: ColorConstant.green), // حد أخضر حول الزر
                        ),
                      ),
                      fixedSize: MaterialStateProperty.all(Size(double.infinity, 55)), // الزر يشغل العرض بالكامل
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.signUpScreen); // التوجه إلى صفحة التسجيل
                    },
                    child: Text(
                      "إنشاء حساب جديد",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ColorConstant.green, // النص باللون الأخضر
                      ),
                    ),
                  ),
                )


            
            
              ],
            ),
          ),
        ),
      ),
    );
  }
}