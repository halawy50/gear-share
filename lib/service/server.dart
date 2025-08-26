

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/model/ModelPerson.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Server {

  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

   Future<bool> getUserManager() async {
    final String? email = _prefs.getString('email');
    final String? password = _prefs.getString('password');
    if (email!.isNotEmpty && password!.isNotEmpty) {
      String result = await signInWithEmailAndCheckStatus(email: email , password: password);
      if(result=='success'){
        return true;
      }else{
        return false;
      }
    } else {
      return false;
    }
  }

  static void setUserManager(String email , String password)
  {
    _prefs.setString('email' ,email );
    _prefs.setString('password' ,password );
  }

// Sign Up
  Future<String> signUpWithModelPerson({
    required ModelPerson person,
    required String password, // الباسورد لا يُخزن في Firestore لأسباب أمنية
    required File selectedImage
  }) async {
    try {
      // محاولة إنشاء المستخدم بالبريد وكلمة المرور
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: person.email,
        password: password,
      );

      // إذا كانت الصورة موجودة، رفعها إلى Firebase Storage
      String? photoUrl = person.photo;
      if (selectedImage.path.isNotEmpty) {
        photoUrl = await uploadImageToFirebase(selectedImage);
      }

      // الحصول على معرف المستخدم من auth
      String uid = userCredential.user!.uid;

      // إنشاء مستند جديد داخل Firestore بنفس UID وتخزين uid كـ personId
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'personId': uid, // ✅ إضافة معرف المستخدم داخل البيانات
        'name': person.name,
        'email': person.email,
        'phoneNumber': person.phoneNumber,
        'whatsUp': person.whatsUp,
        'photo': photoUrl,
        'city': person.city,
        'status': person.status,
        'createdAt': Timestamp.now(), // استخدام الوقت الحالي
      });

      setUserManager(person.email , password);
      return 'success';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'هذا البريد الإلكتروني مستخدم بالفعل';
      } else if (e.code == 'invalid-email') {
        return 'البريد الإلكتروني غير صالح';
      } else if (e.code == 'weak-password') {
        return 'كلمة المرور ضعيفة جدًا';
      } else {
        return 'خطأ: ${e.message}';
      }
    } catch (e) {
      return 'حدث خطأ: $e';
    }
  }


  // دالة لرفع الصورة إلى Firebase Storage
  Future<String> uploadImageToFirebase(File image) async {
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    Reference ref = FirebaseStorage.instance.ref().child("person/$fileName");
    await ref.putFile(image);
    String downloadUrl = await ref.getDownloadURL();
    return downloadUrl;
  }

  //Sign In
  Future<String> signInWithEmailAndCheckStatus({
    required String email,
    required String password,
  }) async {
    try {
      // محاولة تسجيل الدخول بالبريد وكلمة المرور
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      // الحصول على UID الخاص بالمستخدم
      String uid = userCredential.user!.uid;
      Static.token = uid;

      // البحث عن بيانات المستخدم في Firestore
      DocumentSnapshot<Map<String, dynamic>> doc = await FirebaseFirestore.instance
          .collection('users') // ✅ نفس الاسم المستخدم في التسجيل
          .doc(uid)
          .get();

      // التأكد إذا كانت البيانات موجودة
      if (doc.exists) {
        final data = doc.data();
        final status = data?['status'] ?? true;

        if (status == true) {
          setUserManager(email , password);

          return 'success';
        } else {
          // الحساب محظور
          await FirebaseAuth.instance.signOut(); // تسجيل خروج فوري
          return 'هذا الحساب محظور من قبل الإدارة';
        }
      } else {
        // لم يتم العثور على بيانات في Firestore
        return 'لم يتم العثور على بيانات هذا المستخدم';
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'لا يوجد حساب بهذا البريد الإلكتروني';
      } else if (e.code == 'wrong-password') {
        return 'كلمة المرور غير صحيحة';
      } else if (e.code == 'invalid-email') {
        return 'البريد الإلكتروني غير صالح';
      } else {
        return 'خطأ في تسجيل الدخول: ${e.message}';
      }
    } catch (e) {
      return 'حدث خطأ غير متوقع: ${e.toString()}';
    }
  }

  Future<String> forgetPassword(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      return 'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'لا يوجد مستخدم بهذا البريد الإلكتروني';
      } else if (e.code == 'invalid-email') {
        return 'البريد الإلكتروني غير صالح';
      } else {
        return 'حدث خطأ: ${e.message}';
      }
    } catch (e) {
      return 'حدث خطأ غير متوقع: $e';
    }
  }

  Future<void> signOut() async {
    setUserManager("" , "");
    await FirebaseAuth.instance.signOut();
  }



}