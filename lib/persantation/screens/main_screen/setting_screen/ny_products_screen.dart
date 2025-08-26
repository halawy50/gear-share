import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';

import '../../../../model/ModelProduct.dart';

class MyProductsPage extends StatefulWidget {
  const MyProductsPage({Key? key}) : super(key: key);

  @override
  State<MyProductsPage> createState() => _MyProductsPageState();
}

class _MyProductsPageState extends State<MyProductsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  List<ModelProduct> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);

    try {
      String? currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        setState(() => _isLoading = false);
        return;
      }

      QuerySnapshot productSnapshot = await _firestore
          .collection('products')
          .where('personId', isEqualTo: currentUserId)
          .get();

      _products = productSnapshot.docs
          .map((doc) => ModelProduct.fromDocument(doc))
          .toList();
    } catch (e) {
      print("objectFase : ${e}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في تحميل المنتجات: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduct(ModelProduct product) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا المنتج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmDelete) return;
    setState(() => _isLoading = true);

    try {
      // حذف صور المنتج
      QuerySnapshot imageSnapshot = await _firestore
          .collection('product_images')
          .where('productId', isEqualTo: product.productId)
          .get();

      WriteBatch batch = _firestore.batch();

      // حذف الصور من Storage
      for (var doc in imageSnapshot.docs) {
        String urlImage = (doc.data() as Map<String, dynamic>)['urlImage'] ?? '';
        if (urlImage.isNotEmpty) {
          String? filePath = _getStoragePathFromUrl(urlImage);
          if (filePath != null) {
            await _storage.ref(filePath).delete();
          }
        }
        batch.delete(doc.reference);
      }

      // حذف المنتج
      batch.delete(_firestore.collection('products').doc(product.productId));
      await batch.commit();

      setState(() {
        _products.removeWhere((p) => p.productId == product.productId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف المنتج بنجاح')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _editProduct(ModelProduct product) {
    // انتقل إلى صفحة التعديل مع إرسال المنتج
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProductPage(
          product: product,
          onProductUpdated: (updatedProduct) {
            // تحديث القائمة بعد التعديل
            setState(() {
              int index = _products.indexWhere((p) => p.productId == updatedProduct.productId);
              if (index != -1) {
                _products[index] = updatedProduct;
              }
            });
          },
        ),
      ),
    );
  }

  String? _getStoragePathFromUrl(String url) {
    try {
      Uri uri = Uri.parse(url);
      String path = uri.path;
      int startIndex = path.indexOf('/o/') + 3;
      if (startIndex < 3) return null;

      int endIndex = path.indexOf('?', startIndex);
      if (endIndex == -1) endIndex = path.length;

      String encodedPath = path.substring(startIndex, endIndex);
      return Uri.decodeComponent(encodedPath);
    } catch (e) {
      return null;
    }
  }

  String _getStatusText(StatusProduct status) {
    switch (status) {
      case StatusProduct.accept: return 'تمت الموافقة';
      case StatusProduct.reject: return 'مرفوض';
      case StatusProduct.review: return 'جاري المراجعة';
    }
  }

  Color _getStatusColor(StatusProduct status) {
    switch (status) {
      case StatusProduct.accept: return Colors.green;
      case StatusProduct.reject: return Colors.red;
      case StatusProduct.review: return const Color(0xFFbaba00);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('منتجاتي'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('لا توجد منتجات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _products.length,
        itemBuilder: (context, index) => _buildProductCard(_products[index]),
      ),
    );
  }

  Widget _buildProductCard(ModelProduct product) {
    String formattedPrice = '${NumberFormat('#,###').format(product.price)} ${product.categoryPrice}';
    String timeAgo = _getTimeAgo(product.dateAddedProduct);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: product.defaultPhoto.isNotEmpty
                    ? Image.network(
                  product.defaultPhoto,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.error)),
                    );
                  },
                )
                    : Container(
                  color: Colors.grey[300],
                  child: const Center(child: Icon(Icons.photo)),
                ),
              ),

              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: const Icon(Icons.edit, color: Colors.blue),
                              title: const Text('تعديل المنتج'),
                              onTap: () {
                                Navigator.pop(context);
                                _editProduct(product);
                              },
                            ),
                            ListTile(
                              leading: const Icon(Icons.delete, color: Colors.red),
                              title: const Text('حذف المنتج'),
                              onTap: () {
                                Navigator.pop(context);
                                _deleteProduct(product);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(Icons.more_vert, color: Colors.grey[800]),
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(product.status),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _getStatusText(product.status),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  product.titleProduct,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.right,
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'القسم : ${product.nameCategory} | $formattedPrice',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'عدد الصور : ${product.numberPhoto} | $timeAgo',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return 'منذ $years ${years == 1 ? 'سنة' : 'سنوات'}';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return 'منذ $months ${months == 1 ? 'شهر' : 'شهور'}';
    } else if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} ${difference.inDays == 1 ? 'يوم' : 'أيام'}';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else {
      return 'الآن';
    }
  }
}

// صفحة تعديل المنتج
class EditProductPage extends StatefulWidget {
  final ModelProduct product;
  final Function(ModelProduct) onProductUpdated;

  const EditProductPage({
    Key? key,
    required this.product,
    required this.onProductUpdated,
  }) : super(key: key);

  @override
  _EditProductPageState createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.product.titleProduct);
    _descriptionController = TextEditingController(text: widget.product.describe);
    _priceController = TextEditingController(text: widget.product.price.toString());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // تعديل المنتج وتغيير حالته إلى قيد المراجعة
      final updatedProduct = widget.product.copyWith(
        titleProduct: _titleController.text,
        describe: _descriptionController.text,
        price: int.parse(_priceController.text),
        status: StatusProduct.review,
      );

      // تحديث المنتج في Firestore
      await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.product.productId)
          .update({
        'titleProduct': updatedProduct.titleProduct,
        'describe': updatedProduct.describe,
        'price': updatedProduct.price,
        'status': 'review', // تحديث الحالة إلى قيد المراجعة
        'updatedAt': FieldValue.serverTimestamp(),
      });

      widget.onProductUpdated(updatedProduct);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث المنتج وإرساله للمراجعة')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء التحديث: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل المنتج'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المنتج',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال عنوان المنتج';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'وصف المنتج',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال وصف المنتج';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: 'السعر',
                border: const OutlineInputBorder(),
                suffixText: widget.product.categoryPrice,
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال السعر';
                }
                try {
                  int.parse(value);
                } catch (e) {
                  return 'يرجى إدخال رقم صحيح';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveChanges,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('حفظ التغييرات وإرسال للمراجعة'),
            ),
          ],
        ),
      ),
    );
  }
}

// امتداد ModelProduct لإضافة دالة copyWith
extension ProductExtension on ModelProduct {
  ModelProduct copyWith({
    String? titleProduct,
    String? describe,
    int? price,
    String? city,
    StatusProduct? status,
    String? defaultPhoto,
    int? numberPhoto,
  }) {
    return ModelProduct(
      productId: this.productId,
      categoryId: this.categoryId,
      personId: this.personId,
      nameCategory: this.nameCategory,
      titleProduct: titleProduct ?? this.titleProduct,
      describe: describe ?? this.describe,
      price: price ?? this.price,
      categoryPrice: this.categoryPrice,
      city: city ?? this.city,
      status: status ?? this.status,
      defaultPhoto: defaultPhoto ?? this.defaultPhoto,
      isBlocked: this.isBlocked,
      numberPhoto: numberPhoto ?? this.numberPhoto,
      dateAddedProduct: this.dateAddedProduct,
    );
  }
}