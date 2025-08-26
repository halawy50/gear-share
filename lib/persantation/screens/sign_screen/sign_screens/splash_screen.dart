
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/service/server.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Server server = Server();
  @override
  void initState() {
    super.initState();
    checkUser();
  }

  void checkUser() async {
    await Server.init(); // تهيئة SharedPreferences

    try {
      bool result = await server.getUserManager();

      if (result) { // result = true
        Navigator.pushReplacementNamed(context, AppRoutes.mainPage);
      } else { // result = false
        Navigator.pushReplacementNamed(context, AppRoutes.signInScreen);
      }
    } catch (e) {
      Future.delayed(Duration(seconds: 3),(){
        // في حال حدوث Timeout أو أي خطأ آخر
        Navigator.pushReplacementNamed(context, AppRoutes.signInScreen);

      });
    }
  }


  @override
  Widget build(BuildContext context) {
    // تعديل الـ System UI بعد بناء الشاشة
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      systemNavigationBarColor: ColorConstant.green, // جعل الخلفية شفافة
      systemNavigationBarIconBrightness: Brightness.light, // لون الأيقونات
      statusBarColor: ColorConstant.green
    ));
    return Scaffold(
      body: Container(
        color: ColorConstant.green,
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: ColorConstant.white,),
                  SizedBox(height: 20,),
                  Text("Gear Share", style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold , color: ColorConstant.white),),
                  Text("استخدم. أجر. استفيد", style: TextStyle(fontSize: 20,
                      fontWeight: FontWeight.normal ,
                      color: ColorConstant.white),
                    textAlign: TextAlign.right,
                  ),


                ],
              ),
            ),

            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Container(
                  alignment: Alignment.center,
                  child: Text("v1.0 by Mohamed Noaman", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold , color: ColorConstant.white),)),
            )
          ],
        ),
      ),
    );
  }
}
