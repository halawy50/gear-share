import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelProduct.dart';
import 'package:gear_share/model/ModelPerson.dart';
import 'package:gear_share/model/ModelImagesProduct.dart';
import 'package:url_launcher/url_launcher.dart';

class ShowProductScreen extends StatefulWidget {
  final String productId;

  const ShowProductScreen({
    Key? key,
    required this.productId,
  }) : super(key: key);

  @override
  State<ShowProductScreen> createState() => _ShowProductScreenState();
}

class _ShowProductScreenState extends State<ShowProductScreen> {
  bool _isLoading = true;
  ModelProduct? _product;
  ModelPerson? _owner;
  List<ModelImagesProduct> _images = [];
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  bool _isExpanded = false;
  bool _showButton = false;

  final int _maxLines = 5;


  @override
  void initState() {
    super.initState();
    _loadProductData();
    // نتحقق من طول النص لاحقًا بعد أن يُرسم
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkTextHeight());

  }

  void _checkTextHeight() {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: _product!.describe,
        style: TextStyle(
          fontSize: 16,
          height: 1.5,
        ),
      ),
      maxLines: _maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: MediaQuery.of(context).size.width);

    if (textPainter.didExceedMaxLines) {
      setState(() {
        _showButton = true;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadProductData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. جلب بيانات المنتج
      final productDoc = await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .get();



      if (!productDoc.exists) {
        setState(() {
          _isLoading = false;
        });
        print('ProductShow : ${widget.productId}');
        print('ProductShow : ${productDoc.data()}');

        // يمكن إضافة معالجة لحالة عدم وجود المنتج
        return;
      }

      final product = ModelProduct.fromFirestore(
          productDoc.data() as Map<String, dynamic>, productDoc.id);

      print('ProductShow : ${widget.productId}');

      // 2. جلب صور المنتج
      final imagesSnapshot = await FirebaseFirestore.instance
          .collection('imagesProduct')
          .where('productId', isEqualTo: widget.productId)
          .get();

      final images = imagesSnapshot.docs
          .map((doc) => ModelImagesProduct.fromFirestore(
          doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // 3. جلب بيانات المالك
      final ownerDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(product.personId)
          .get();

      final owner = ModelPerson.fromFirestore(ownerDoc);

      setState(() {

        _product = product;
        _images = images;
        _owner = owner;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading product data: $e');
      setState(() {
        _isLoading = false;
      });
      // يمكن إضافة معالجة للأخطاء هنا
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _product == null
          ? const Center(child: Text("لم يتم العثور على المنتج"))
          : SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImageSlider(),
                    _buildProductInfo(),
                    _buildDescription(),
                    _buildOwnerInfo(),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSlider() {
    final List<String> imageUrls = _images.isNotEmpty
        ? _images.map((img) => img.urlImage).toList()
        : [_product!.defaultPhoto];

    return Stack(
      children: [
        Container(
          height: 300,
          child: PageView.builder(
            controller: _pageController,
            itemCount: imageUrls.length,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Image.network(
                imageUrls[index],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey[300],
                  child: Icon(Icons.image_not_supported,
                      size: 50, color: Colors.grey[600]),
                ),
              );
            },
          ),
        ),
        // مؤشرات الصور
        Positioned(
          bottom: 15,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              imageUrls.length,
                  (index) => Container(
                margin: EdgeInsets.symmetric(horizontal: 3),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentImageIndex == index
                      ? ColorConstant.green
                      : Colors.grey[400],
                ),
              ),
            ),
          ),
        ),
        // زر الرجوع
        Positioned(
          top: 15,
          left: 15,
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: Transform.rotate(
                angle: 3.1416, // 180 درجة (π راديان)
                child: Icon(Icons.arrow_back, color: Colors.black),
              ),
            ),
          ),
        ),
        // علامة متاحة
        Positioned(
          top: 15,
          right: 15,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: ColorConstant.green,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'متاحة',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductInfo() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // التصنيف
          Text(
            _product!.nameCategory,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 5),
          // اسم المنتج
          Text(
            _product!.titleProduct,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          SizedBox(height: 10),
          // السعر
          Row(
            children: [
              Text(
                'يومي: ',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 18,
                ),
              ),
              Text(
                '${_product!.price} ج.م',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerInfo() {
    if (_owner == null) return SizedBox.shrink();

    return Container(
      color: Colors.white,
      margin: EdgeInsets.only(top: 10),
      padding: EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'صاحب المنتج',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundImage: _owner!.photo.isNotEmpty
                    ? NetworkImage(_owner!.photo)
                    : null,
                child: _owner!.photo.isEmpty
                    ? Icon(Icons.person, size: 30, color: Colors.grey)
                    : null,
              ),
              SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _owner!.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    _owner!.city,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Row(
                children: [
                  _buildContactButton(
                    color: Colors.blue,
                    icon: Icons.phone,
                    onTap: () => _launchPhoneCall(_owner!.phoneNumber),
                  ),
                  SizedBox(width: 10),
                  _buildContactButton(
                    color: ColorConstant.green,
                    icon: FontAwesomeIcons.whatsapp,
                    onTap: () => _launchWhatsApp(_owner!.whatsUp),
                  ),

                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactButton({
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: CircleAvatar(
        backgroundColor: color,
        radius: 20,
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  Future<void> _launchPhoneCall(String phoneNumber) async {
    phoneNumber = phoneNumber.replaceAll(' ', '');

    if (phoneNumber.startsWith('010')) {
      phoneNumber = '+2$phoneNumber';
    } else if (phoneNumber.startsWith('10')) {
      phoneNumber = '+20$phoneNumber';
    } else if (phoneNumber.startsWith('2010')) {
      phoneNumber = '+$phoneNumber';
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);

    try {
      // Try launching directly without checking canLaunchUrl first
      await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      print('Error launching phone call: $e');

      // Fallback method using the legacy approach
      try {
        final String url = 'tel:$phoneNumber';
        if (await canLaunch(url)) {
          await launch(url);
        } else {
          throw 'Could not launch $url';
        }
      } catch (e) {
        print('Fallback error: $e');
      }
    }
  }


  Future<void> _launchWhatsApp(String phoneNumber) async {
    // إزالة المسافات من الرقم
    String formattedNumber = phoneNumber.replaceAll(' ', '');

    // معالجة الأرقام المصرية بنفس الطريقة المطلوبة
    if (formattedNumber.startsWith('010')) {
      formattedNumber = '+2$formattedNumber';
    } else if (formattedNumber.startsWith('10')) {
      formattedNumber = '+20$formattedNumber';
    } else if (formattedNumber.startsWith('2010')) {
      formattedNumber = '+$formattedNumber';
    }

    // إزالة علامة + إذا وجدت (لأن WhatsApp يتطلب الرقم بدون +)
    final whatsappNumber = formattedNumber.startsWith('+')
        ? formattedNumber.substring(1)
        : formattedNumber;

    final whatsappUrl = Uri.parse('whatsapp://send?phone=$whatsappNumber');

    try {
      // محاولة مباشرة لفتح WhatsApp
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (e) {
      print('Error launching WhatsApp: $e');

      // محاولة بديلة باستخدام رابط الويب
      final webWhatsappUrl = Uri.parse('https://wa.me/$whatsappNumber');
      try {
        await launchUrl(webWhatsappUrl, mode: LaunchMode.externalApplication);
      } catch (e) {
        print('Error launching WhatsApp web URL: $e');
        _showMessage('تطبيق WhatsApp غير مثبت على جهازك أو يوجد مشكلة في الاتصال.');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }





  Widget _buildDescription() {
    return Container(
      color: Colors.white,
      margin: EdgeInsets.only(top: 10),
      padding: EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الوصف',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          SizedBox(height: 10),
          Text(
            _product!.describe,
            // maxLines: _isExpanded ? null : _maxLines,
            overflow: TextOverflow.fade,
            style: TextStyle(
              color: Colors.grey[800],
              fontSize: 16,
              height: 1.5,
            ),
          ),
          if (_showButton && !_isExpanded)
            TextButton(
              onPressed: () {
                setState(() {
                  _isExpanded = true;
                });
              },
              child: Text(
                'عرض المزيد',
                style: TextStyle(
                  color: ColorConstant.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: ElevatedButton(
        onPressed: () {
          // يمكن إضافة وظيفة حجز المنتج هنا
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorConstant.green,
          padding: EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          'حجز الآن',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}