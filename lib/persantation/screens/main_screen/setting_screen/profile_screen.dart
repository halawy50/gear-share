import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gear_share/constant/color.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;

import '../../../../model/ModelPerson.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _emailController;
  String _selectedCity = 'القاهرة';
  bool _whatsappEnabled = false;
  File? _imageFile;
  bool _isLoading = true;
  late ModelPerson _userProfile;

  // قائمة محافظات مصر
  final List<String> _egyptGovernorates = [
    'القاهرة', 'الإسكندرية', 'الإسماعيلية', 'أسوان', 'أسيوط', 'الأقصر', 'البحر الأحمر',
    'البحيرة', 'بني سويف', 'بورسعيد', 'جنوب سيناء', 'الجيزة', 'الدقهلية',
    'دمياط', 'سوهاج', 'السويس', 'الشرقية', 'شمال سيناء', 'الغربية', 'الفيوم',
    'القليوبية', 'قنا', 'كفر الشيخ', 'مطروح', 'المنوفية', 'المنيا', 'الوادي الجديد'
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _whatsappController = TextEditingController();
    _emailController = TextEditingController();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // تحميل بيانات المستخدم
  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('لم يتم العثور على المستخدم'))
        );
        return;
      }

      _userProfile = await ServerProvider.getUserProfile(userId);

      // تعبئة البيانات في الحقول
      _nameController.text = _userProfile.name;
      _phoneController.text = _userProfile.phoneNumber;
      _whatsappController.text = _userProfile.whatsUp;
      _emailController.text = _userProfile.email;
      _selectedCity = _userProfile.city;
      _whatsappEnabled = _userProfile.whatsUp.isNotEmpty;

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل البيانات: $e'))
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // اختيار صورة ملف شخصي
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  // حفظ التغييرات
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // تحديث النموذج بالبيانات الجديدة
      final updatedProfile = _userProfile.copyWith(
        name: _nameController.text,
        phoneNumber: _phoneController.text,
        whatsUp: _whatsappEnabled ? _whatsappController.text : '',
        city: _selectedCity,
      );

      // رفع الصورة إذا تم تغييرها
      String? newPhotoUrl;
      if (_imageFile != null) {
        newPhotoUrl = await ServerProvider.uploadProfilePhoto(_userProfile.personId, _imageFile!);
      }

      // تحديث البيانات مع الصورة الجديدة
      final finalProfile = newPhotoUrl != null
          ? updatedProfile.copyWith(photo: newPhotoUrl)
          : updatedProfile;

      // حفظ البيانات في Firebase
      await ServerProvider.updateUserProfile(finalProfile);

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث البيانات بنجاح!'))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في حفظ البيانات: $e'))
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.green,
        title: const Text('الملف الشخصي'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildProfileImage(),
              const SizedBox(height: 16),
              _buildNameField(),
              const SizedBox(height: 16),
              _buildCityDropdown(),
              const SizedBox(height: 16),
              _buildPhoneField(),
              const SizedBox(height: 16),
              _buildWhatsappToggle(),
              if (_whatsappEnabled) ...[
                const SizedBox(height: 16),
                _buildWhatsappField(),
              ],
              const SizedBox(height: 16),
              _buildEmailField(),
              const SizedBox(height: 20),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 60,
            backgroundImage: _imageFile != null
                ? FileImage(_imageFile!)
                : (_userProfile.photo.isNotEmpty
                ? NetworkImage(_userProfile.photo) as ImageProvider
                : const AssetImage('assets/images/default_profile.png')),
          ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.camera_alt,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'الاسم',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال الاسم';
        } else if (value.length < 3) {
          return 'الاسم يجب أن يكون 3 أحرف على الأقل';
        }
        return null;
      },
    );
  }

  Widget _buildCityDropdown() {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(
        labelText: 'المحافظة',
        border: OutlineInputBorder(),
      ),
      value: _selectedCity,
      isExpanded: true,
      onChanged: (newValue) {
        setState(() {
          _selectedCity = newValue!;
        });
      },
      items: _egyptGovernorates.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار المحافظة';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      decoration: const InputDecoration(
        labelText: 'رقم الهاتف',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.phone,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال رقم الهاتف';
        } else if (!RegExp(r'^01[0-2,5]{1}[0-9]{8}$').hasMatch(value)) {
          return 'يرجى إدخال رقم هاتف مصري صحيح';
        }
        return null;
      },
    );
  }

  Widget _buildWhatsappToggle() {
    return Row(
      children: [
        Checkbox(
          value: _whatsappEnabled,
          onChanged: (value) {
            setState(() {
              _whatsappEnabled = value ?? false;
              if (_whatsappEnabled && _whatsappController.text.isEmpty) {
                _whatsappController.text = _phoneController.text;
              }
            });
          },
        ),
        const Text('استخدام واتساب'),
      ],
    );
  }

  Widget _buildWhatsappField() {
    return TextFormField(
      controller: _whatsappController,
      decoration: const InputDecoration(
        labelText: 'رقم الواتساب',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.phone,
      validator: (value) {
        if (_whatsappEnabled) {
          if (value == null || value.isEmpty) {
            return 'يرجى إدخال رقم الواتساب';
          } else if (!RegExp(r'^01[0-2,5]{1}[0-9]{8}$').hasMatch(value)) {
            return 'يرجى إدخال رقم واتساب صحيح';
          }
        }
        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      decoration: const InputDecoration(
        labelText: 'البريد الإلكتروني',
        border: OutlineInputBorder(),
        hintText: 'لا يمكن تعديل البريد الإلكتروني',
      ),
      enabled: false,
    );
  }

  Widget _buildSaveButton() {
    return InkWell(
      onTap: (){
          _saveChanges();
      },
      child: Container(
        width: double.infinity,
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: ColorConstant.green,
          
          borderRadius: BorderRadius.all(Radius.circular(10))
        ),
        child:Text('حفظ التغييرات' , style: TextStyle(color: Colors.white , fontWeight: FontWeight.bold , fontSize: 20),) ,
      )
    );
  }
}

// فئة لإدارة التفاعل مع Firebase
class ServerProvider {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // جلب بيانات المستخدم
  static Future<ModelPerson> getUserProfile(String userId) async {
    final docSnapshot = await _firestore.collection('users').doc(userId).get();

    if (!docSnapshot.exists) {
      throw Exception('لم يتم العثور على بيانات المستخدم');
    }

    return ModelPerson.fromFirestore(docSnapshot);
  }

  // تحديث بيانات المستخدم
  static Future<void> updateUserProfile(ModelPerson profile) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      throw Exception('المستخدم غير مسجل دخول');
    }

    if (userId != profile.personId) {
      throw Exception('غير مسموح بتحديث بيانات مستخدم آخر');
    }

    final Map<String, dynamic> data = {
      'name': profile.name,
      'phoneNumber': profile.phoneNumber,
      'whatsUp': profile.whatsUp,
      'city': profile.city,
      'photo': profile.photo,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('users').doc(userId).update(data);
  }

  // رفع صورة الملف الشخصي
  static Future<String> uploadProfilePhoto(String userId, File imageFile) async {
    final storageRef = firebase_storage.FirebaseStorage.instance
        .ref()
        .child('profile_photos')
        .child('$userId.jpg');

    final uploadTask = storageRef.putFile(
      imageFile,
      firebase_storage.SettableMetadata(contentType: 'image/jpeg'),
    );

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }
}

