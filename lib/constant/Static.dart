
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../model/ModelCategory.dart';

class Static{

  static bool isLoadingMainPage = false;  // متغير التحكم في التحميل

  //Sign In
  static TextEditingController emailController = TextEditingController();
  static TextEditingController passwordController = TextEditingController();
  static String email = '';
  static String password = '';
  static FocusNode emailFocus = FocusNode();
  static FocusNode passwordFocus = FocusNode();
  static String token = '';
////////////////////////////

  //Sign Up
  static TextEditingController emailControllerSignUp = TextEditingController();
  static TextEditingController passwordControllerSignUp = TextEditingController();
  static String emailSignUp = '';
  static String passwordSignUp = '';
  static FocusNode emailFocusSignUp = FocusNode();
  static FocusNode passwordFocusSignUp = FocusNode();

// Name Sign Up
  static TextEditingController nameControllerSignUp = TextEditingController();
  static String nameSignUp = '';
  static FocusNode nameFocusSignUp = FocusNode();

// Phone Number Sign Up
  static TextEditingController phoneControllerSignUp = TextEditingController();
  static String phoneSignUp = '';
  static FocusNode phoneFocusSignUp = FocusNode();

// WhatsApp Number Sign Up
  static TextEditingController whatsappControllerSignUp = TextEditingController();
  static String whatsappSignUp = '';
  static FocusNode whatsappFocusSignUp = FocusNode();

// City Sign Up
  static TextEditingController cityControllerSignUp = TextEditingController();
  static String citySignUp = '';
  static FocusNode cityFocusSignUp = FocusNode();


  // Image Person Sign Up
  static File selectedImage = File('');

  ////////////////////////////////////


// City Sign Up
  static TextEditingController forgetPasswordByEmailController = TextEditingController();
  static String forgetPasswordByEmail = '';

  //////////////Main Page//////////////
  static int numNavigation = 0;
  ///////////////////////////////////

  ////////////Add New Product////////////////

  // Title New Product
  static TextEditingController titleNewProductController = TextEditingController();
  static String titleNewProduct = '';

  // Category New Product
  static TextEditingController categoryNewProductController = TextEditingController();
  static String categoryNewProduct = '';

  // Price New Product
  static TextEditingController priceNewProductController = TextEditingController();
  static String priceyNewProduct = '';

  // PriceCategory New Product
  static TextEditingController priceCategoryNewProductController = TextEditingController();
  static String priceCategoryNewProduct = '';



  // Describe New Product
  static TextEditingController describeNewProductController = TextEditingController();
  static String describeNewProduct = '';

// Images New Product
  static List<File?> selectedImages = List.generate(5, (_) => null);
  static ImagePicker picker = ImagePicker();

  static ModelCategory? selectedCategory; // القسم الحالي المختار

// Get real-time count of picked images (not null values)
  static int get pickedImagesCount {
    return selectedImages.where((image) => image != null).length;
  }

  //getAll Category
  static List<ModelCategory> categories = [];


}