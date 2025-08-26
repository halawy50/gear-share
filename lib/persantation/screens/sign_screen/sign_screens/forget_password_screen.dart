
import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/images.dart';
import 'package:gear_share/persantation/items/item_forget_password/item_button_forget_password.dart';
import 'package:gear_share/persantation/items/item_forget_password/item_input_forget_password.dart';

import '../../../../constant/color.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //listener forgetPasswordByEmailController
    Static.forgetPasswordByEmailController.addListener(() {
      setState(() {
        Static.forgetPasswordByEmail = Static.forgetPasswordByEmailController.text;
      });
    });

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Image.asset(Images.forgetPassword , width: double.infinity, height: 200,),
                    SizedBox(height: 20,),
                    inputForgetPassword(context),
                    SizedBox(height: 20,),

                    buttonForgetPassword(context),

                    SizedBox(height: 10,),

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
                          "رجوع",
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
          )
      ),
    ) ;
  }
}
