import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelProduct.dart';
import 'package:gear_share/persantation/screens/main_screen/category_screen/category_screen.dart';
import 'package:gear_share/persantation/screens/main_screen/share_screen/search_screen.dart';
import 'package:gear_share/service/ProductService.dart';
import '../../../../constant/app_routes.dart';
import '../../../items/items_home_screen/item_category_grid_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService _productService = ProductService();
  final ScrollController _scrollController = ScrollController();

  // استخدام Set للتحقق من عدم تكرار المنتجات بناءً على معرف المنتج
  final Set<String> _uniqueProductIds = {};
  List<ModelProduct> _products = [];
  bool _isLoading = false;
  bool _hasMoreData = true;
  String? _lastDocumentId;

  @override
  void initState() {
    super.initState();
    _fetchProducts();

    // إضافة مستمع للتمرير لتنفيذ التحميل المتتالي
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.8 &&
          !_isLoading &&
          _hasMoreData) {
        _fetchProducts();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    if (_isLoading || !_hasMoreData) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final fetchedProducts = await _productService.getAllProduct(_lastDocumentId);

      setState(() {
        if (fetchedProducts.isNotEmpty) {
          // إضافة المنتجات الفريدة فقط التي لم تتم إضافتها من قبل
          List<ModelProduct> uniqueNewProducts = fetchedProducts.where((product) {
            return _uniqueProductIds.add(product.productId);
          }).toList();

          // فحص إذا كانت هناك منتجات فريدة جديدة تمت إضافتها
          if (uniqueNewProducts.isNotEmpty) {
            _products.addAll(uniqueNewProducts);
            _lastDocumentId = fetchedProducts.last.productId;
          } else if (fetchedProducts.length > 0) {
            // إذا لم يتم إضافة منتجات جديدة ولكن كان هناك منتجات مكررة
            // محاولة طلب المزيد من المنتجات بدءًا من آخر معرف في القائمة المستلمة
            _lastDocumentId = fetchedProducts.last.productId;
            // لا نقوم بتعيين hasMoreData إلى false لأننا سنحاول مرة أخرى
          } else {
            _hasMoreData = false;
          }
        } else {
          _hasMoreData = false;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // _showErrorSnackBar("حدث خطأ أثناء تحميل المنتجات");
      debugPrint("Error fetching products: $e");
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _refreshProducts() async {
    setState(() {
      _products = [];
      _uniqueProductIds.clear(); // مسح قائمة معرفات المنتجات الفريدة
      _lastDocumentId = null;
      _hasMoreData = true;
    });

    await _fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        SystemNavigator.pop();
        return false;
      },
      child: Scaffold(
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refreshProducts,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(10),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(),
                      _buildSearchBar(),
                      const SizedBox(height: 20),
                      _buildCategorySection(),
                      const SizedBox(height: 20),


                      categoryGridViewWidget(),  //GridView Category

                      const SizedBox(height: 20),

                      const Text(
                        "مضاف حديثا",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.start,
                      ),

                      const SizedBox(height: 10),

                    ]),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  sliver: _buildProductsGrid(),
                ),
                if (_isLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                if (!_hasMoreData && _products.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(
                        child: Text(
                          "لا توجد المزيد من المنتجات",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(10),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
              "Share",
              style: TextStyle(
                  color: ColorConstant.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 30
              )
          ),
          Text(
              "Gear",
              style: TextStyle(
                  color: ColorConstant.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 30
              )
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => SearchScreen()));
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFFEAEAEA),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
                "بحث",
                style: TextStyle(color: Color(0xFF828282), fontSize: 20)
            ),
            Transform.rotate(
              angle: 1.5,
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.search, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
            "استكشف الاقسام",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorConstant.black
            )
        ),

        InkWell(
          onTap: () {
            // التنقل إلى صفحة الفئات
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CategoryScreen()),
            );

          },
          child: Text(
              "عرض المزيد",
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.normal,
                  color: ColorConstant.green
              )
          ),
        ),
      ],
    );
  }

  Widget _buildProductsGrid() {
    if (_products.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: _isLoading
              ? const CircularProgressIndicator()
              : const Text("لا توجد منتجات", style: TextStyle(fontSize: 16)),
        ),
      );
    }

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.65,
      ),
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          return _buildProductCard(_products[index]);
        },
        childCount: _products.length,
      ),
    );
  }

  Widget _buildProductCard(ModelProduct product) {
    return InkWell(
      onTap: () {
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
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                child: Image.network(
                  product.defaultPhoto,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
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
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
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
}