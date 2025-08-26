import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelCategory.dart';
import 'package:gear_share/service/category_service.dart';

class CategoryDropdown extends StatefulWidget {
  const CategoryDropdown({Key? key}) : super(key: key);

  @override
  _CategoryDropdownState createState() => _CategoryDropdownState();
}

class _CategoryDropdownState extends State<CategoryDropdown> {
  List<ModelCategory> _categories = [];
  bool _isLoading = true;
  String? _error;


  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = Static.categories;
      // final categories = await categoryService.fetchCategories();

      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoading = false;

          // تعيين القيمة الافتراضية
          if (Static.categoryNewProductController.text.isEmpty && categories.isNotEmpty) {
            Static.selectedCategory = categories[0];
            Static.categoryNewProductController.text = Static.selectedCategory!.titleCategory;
          } else {
            // البحث عن القسم المطابق للنص الموجود مسبقًا
            Static.selectedCategory = categories.firstWhere(
                  (cat) => cat.titleCategory == Static.categoryNewProductController.text,
              orElse: () => categories[0],
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      return Center(child: Text('حدث خطأ: $_error'));
    } else if (_categories.isEmpty) {
      return const Center(child: Text('لا توجد بيانات'));
    }

    // إنشاء قائمة فريدة بناءً على titleCategory
    final Map<String, ModelCategory> uniqueCategories = {};
    for (var category in _categories) {
      uniqueCategories[category.titleCategory] = category;
    }

    // تحويل القائمة الفريدة إلى قائمة
    final List<ModelCategory> uniqueCategoriesList = uniqueCategories.values.toList();

    // التأكد من أن القيمة المحددة موجودة في القائمة الفريدة
    ModelCategory? selectedCategory;
    try {
      selectedCategory = uniqueCategoriesList.firstWhere(
            (cat) => cat.titleCategory == Static.categoryNewProductController.text,
        orElse: () => uniqueCategoriesList[0],
      );
    } catch (e) {
      selectedCategory = uniqueCategoriesList.isNotEmpty ? uniqueCategoriesList[0] : null;
    }

    // تحديث المراجع الثابتة
    if (selectedCategory != null) {
      Static.selectedCategory = selectedCategory;
      Static.categoryNewProductController.text = selectedCategory.titleCategory;
    }

    return DropdownButtonFormField<ModelCategory>(
      value: selectedCategory,
      items: uniqueCategoriesList.map<DropdownMenuItem<ModelCategory>>((ModelCategory category) {
        return DropdownMenuItem<ModelCategory>(
          value: category,
          child: Text(category.titleCategory),
        );
      }).toList(),
      onChanged: (ModelCategory? newCategory) {
        if (newCategory != null) {
          setState(() {
            Static.selectedCategory = newCategory;
            Static.categoryNewProductController.text = newCategory.titleCategory;
          });
        }
      },
      decoration: const InputDecoration(
        labelText: 'القسم',
        border: OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: ColorConstant.green,
          ),
        ),
      ),
    );
  }
}

// استخدام الكلاس كدالة لتسهيل الاستخدام
Widget inputCategoryNewProduct() {
  return const CategoryDropdown();
}