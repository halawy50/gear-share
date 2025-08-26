import 'package:flutter/material.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/service/ProductService.dart';
import 'package:gear_share/model/ModelProduct.dart';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode(); // FocusNode لتحديد التركيز
  List<ModelProduct> _products = [];
  bool _isLoading = false;
  String? _lastDocumentId;

  @override
  void initState() {
    super.initState();
    // تعيين التركيز على الـ TextField عند فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  // دالة البحث عند تغيير النص في الـ TextField
  void _onSearch() async {
    setState(() {
      _isLoading = true;
    });

    final productService = ProductService();
    List<ModelProduct> result = await productService.searchProducts(_searchController.text.trim(), lastDocumentId: _lastDocumentId);

    setState(() {
      _isLoading = false;
      _products = result;
      if (result.isNotEmpty) {
        _lastDocumentId = result.last.productId; // تحديث معرف الوثيقة الأخيرة
      }
    });
  }

  Widget _buildProductsContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_products.isEmpty) {
      return const Center(
        child: Text(
          "نتائج عمليات البحث",
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return Stack(
      children: [
        GridView.builder(
          itemCount: _products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.65,
          ),
          itemBuilder: (context, index) {
            return _buildProductCard(_products[index]);
          },
        ),
      ],
    );
  }

  Widget _buildProductCard(ModelProduct product) {
    return InkWell(
      onTap: (){
        Navigator.pushNamed(
          context,
          AppRoutes.showProductScreen,
          arguments: {'productId': product.productId},
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                child: Image.network(
                  product.defaultPhoto,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[300],
                    child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey[600]),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.titleProduct,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product.categoryPrice,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${product.price} ج.م',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('عملية البحث'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode, // ربط الـ FocusNode بالـ TextField
              decoration: InputDecoration(
                hintText: 'ابحث عن منتجات...',
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: _onSearch,
                ),
              ),
              textInputAction: TextInputAction.search, // تغيير نوع الإدخال إلى البحث
              onSubmitted: (_) => _onSearch(), // تنفيذ البحث عند الضغط على Enter
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _buildProductsContent(),
          ),
        ],
      ),
    );
  }
}
