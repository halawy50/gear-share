import 'package:flutter/material.dart';
import 'package:gear_share/constant/Static.dart';
import 'package:gear_share/constant/color.dart';
import 'package:gear_share/model/ModelCategory.dart';
import 'package:gear_share/persantation/screens/main_screen/add_product_screen/add_product_screen.dart';
import 'package:gear_share/persantation/screens/main_screen/home_screen/home_screen.dart';
import 'package:gear_share/persantation/screens/main_screen/setting_screen/setting_screen.dart';
import 'package:gear_share/persantation/screens/main_screen/share_screen/search_screen.dart';
import 'package:gear_share/service/category_service.dart';

import 'category_screen/category_screen.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {

  CategoryService categoryService = CategoryService();
  final List<Widget> _pages =  [
    HomeScreen(),
    CategoryScreen(),
    AddProductScreen(),
    SearchScreen(),
    SettingScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => Static.numNavigation = index);
  }

  Future<bool> _onWillPop() async {
    if (Static.numNavigation == 0) {
      return true;
    } else {
      setState(() {
        Static.numNavigation = 0;
      });
      return false;
    }
  }

  // دوال لعرض وإخفاء شاشة التحميل
  void showLoading() {
    setState(() => Static.isLoadingMainPage = true);
  }

  void hideLoading() {
    setState(() => Static.isLoadingMainPage = false);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getAllCategory();

  }
  Future<void> getAllCategory() async{
    List<ModelCategory> listCategory = await categoryService.fetchCategories();
    Static.categories.addAll(listCategory);
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Stack(
        children: [
          Scaffold(   // _pages[index] index 0 = home / inedx 1 = category
            body: _pages[Static.numNavigation],

            bottomNavigationBar: BottomNavigationBar(
              currentIndex: Static.numNavigation,
              onTap: _onItemTapped,
              selectedItemColor: ColorConstant.green,
              unselectedItemColor: ColorConstant.gray,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'الرئيسية',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.category),
                  label: 'الاقسام',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.add_circle_outline),
                  label: 'إضافة',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: 'بحث',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings),
                  label: 'الإعدادات',
                ),
              ],
            ),
          ),

          // شاشة التحميل التي تغطي الشاشة بالكامل
          if (Static.isLoadingMainPage)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black45, // الشفافية
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      "برجاء الانتظار...",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}



