
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/persantation/screens/main_screen/home_screen/home_screen.dart';
import 'package:gear_share/persantation/screens/main_screen/main_page.dart';
import 'package:gear_share/persantation/screens/main_screen/setting_screen/privacy_policy_screen.dart';
import 'package:gear_share/persantation/screens/main_screen/share_screen/products_category_screen.dart';
import 'package:gear_share/persantation/screens/main_screen/share_screen/show_product_screen.dart';
import 'package:gear_share/persantation/screens/sign_screen/sign_screens/forget_password_screen.dart';
import 'package:gear_share/persantation/screens/sign_screen/sign_screens/sign_in_screen.dart';
import 'package:gear_share/persantation/screens/sign_screen/sign_screens/sign_up_screen.dart';

import '../persantation/screens/main_screen/setting_screen/ny_products_screen.dart';
import '../persantation/screens/main_screen/setting_screen/profile_screen.dart';
import '../persantation/screens/sign_screen/sign_screens/splash_screen.dart';

class AppRoutes{
  static const String splashScreen = '/splashScreen';
  static const String signInScreen = '/signInScreen';
  static const String signUpScreen = '/signUpScreen';
  static const String forgetPasswordScreen = '/forgetPasswordScreen';
  static const String homeScreen = '/homeScreen';
  static const String categoryScreen = '/categoryScreen';
  static const String addProductScreen = '/addProductScreen';
  static const String searchScreen = '/searchScreen';
  static const String settingScreen = '/settingScreen';
  static const String showProductScreen = '/showProductScreen';
  static const String showProfileScreen = '/showProfileScreen';
  static const String privacyPolicyScreen = '/privacyPolicyScreen';
  static const String myProductsScreen = '/myProductsScreen';
  static const String editProfileScreen = '/editProfileScreen';
  static const String productsCategoryScreen = '/productCategoryScreen';
  static const String mainPage = '/mainPage';



  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splashScreen:
        return MaterialPageRoute(builder: (_) => SplashScreen());

      case signInScreen:
        return MaterialPageRoute(builder: (_) => SignInScreen());

      case signUpScreen:
        return MaterialPageRoute(builder: (_) => SignUpScreen());

      case forgetPasswordScreen:
        return MaterialPageRoute(builder: (_) => ForgetPasswordScreen());

      case mainPage:
        return MaterialPageRoute(builder: (_) => MainPage());

      case homeScreen:
        return MaterialPageRoute(builder: (_) => HomeScreen());

      case privacyPolicyScreen:
        return MaterialPageRoute(builder: (_) => PrivacyPolicyScreen());

      case showProfileScreen:
        return MaterialPageRoute(builder: (_) => ProfilePage());

      case myProductsScreen:
        return MaterialPageRoute(builder: (_) => MyProductsPage());


      case productsCategoryScreen:
        final Map<String, dynamic> args = settings.arguments as Map<String, dynamic>;
        String categoryID = args['categoryID'];
        String categoryName = args['categoryName'];
        return MaterialPageRoute(builder: (_) => ProductCategoryScreen(categoryId: categoryID , categoryName: categoryName,));


      case showProductScreen:
        final Map<String, dynamic> args = settings.arguments as Map<String, dynamic>;
        final String productId = args['productId'];
        print("ProductId : ${productId}");
        return MaterialPageRoute(builder: (_) => ShowProductScreen(productId: productId));



      default:
        return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(child: Text('404 | Page Not Found')),
            ));
    }
  }
}