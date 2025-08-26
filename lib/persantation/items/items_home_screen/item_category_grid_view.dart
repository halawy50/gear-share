import 'package:flutter/material.dart';
import 'package:gear_share/model/ModelCategory.dart';
import 'package:gear_share/service/category_service.dart';

import '../../../constant/app_routes.dart';

Widget categoryGridViewWidget() {
  return _CategoryGridView();
}

class _CategoryGridView extends StatefulWidget {
  @override
  State<_CategoryGridView> createState() => _CategoryGridViewState();
}

class _CategoryGridViewState extends State<_CategoryGridView> {
  final CategoryService _categoryService = CategoryService();
  final ScrollController _scrollController = ScrollController();

  List<ModelCategory> _categories = [];
  bool _isInitialLoading = true;
  bool _isPaginating = false;

  @override
  void initState() {
    super.initState();
    _fetchInitialCategories();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100 &&
          !_isPaginating &&
          _categoryService.hasMore) {
        _fetchMoreCategories();
      }
    });
  }

  Future<void> _fetchInitialCategories() async {
    setState(() => _isInitialLoading = true);
    final result = await _categoryService.fetchCategoriesHomeScreen();
    setState(() {
      _categories = result;
      _isInitialLoading = false;
    });
  }

  Future<void> _fetchMoreCategories() async {
    setState(() => _isPaginating = true);
    final result = await _categoryService.fetchCategoriesHomeScreen(loadMore: true);
    setState(() {
      _categories.addAll(result);
      _isPaginating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () async {
        _categoryService.resetPagination();
        await _fetchInitialCategories();
      },
      child:
      GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(), // مهم جدًا
        itemCount: _categories.length + (_isPaginating ? 1 : 0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.75,
        ),
        itemBuilder: (context, index) {
          if (index < _categories.length) {
            final item = _categories[index];
            return _buildCategoryCard(item);
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  Widget _buildCategoryCard(ModelCategory category) {
    return InkWell(
      onTap: (){
        Navigator.pushNamed(
            context,
            AppRoutes.productsCategoryScreen,
            arguments: {
            'categoryID': '${category.categoryID}',
            'categoryName': '${category.titleCategory}',
            });
      },
      child: Container(
        decoration: BoxDecoration(
          // color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          // boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(10)),

                // const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  category.photo,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported),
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
