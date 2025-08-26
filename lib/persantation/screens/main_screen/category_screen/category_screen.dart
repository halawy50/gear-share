import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelCategory.dart';

import '../share_screen/products_category_screen.dart';

class CategoryScreen extends StatefulWidget {
  @override
  State<CategoryScreen> createState() => CategoryScreenState();
}

class CategoryScreenState extends State<CategoryScreen> {
  late List<ModelCategory> _categories;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() {
    // تحاكي تأخير التحميل (مثلاً من الإنترنت أو قاعدة البيانات المحلية)
    Future.delayed(Duration(milliseconds: 300), () {
      setState(() {
        _categories = Static.categories;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_categories.isEmpty) {
      return const Center(child: Text("لا توجد بيانات", style: TextStyle(fontSize: 16)));
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: ColorConstant.white,
        elevation: 0, // نلغي الظل الافتراضي
        scrolledUnderElevation: 0, // نلغي الظل عند التمرير
        surfaceTintColor: ColorConstant.green, // نثبت لون الخلفية عند التمرير
        title: Align(
          alignment: Alignment.centerRight,
          child: Text('الأقسام', style: TextStyle(color: Colors.black , fontWeight: FontWeight.bold)),
        ),
      ),


      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: GridView.builder(
            itemCount: _categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // عدد العناصر في كل صف
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.75,
            ),
            itemBuilder: (context, index) {
              return _buildCategoryCard(_categories[index]);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(ModelCategory category) {
    return InkWell(
      onTap: (){

        Navigator.pushNamed(
        context,
        AppRoutes.productsCategoryScreen, // منتجات هذا القسم
        arguments: {
          'categoryID': '${category.categoryID}',
          'categoryName': '${category.titleCategory}',
        },
      );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  category.photo,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                category.titleCategory,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
