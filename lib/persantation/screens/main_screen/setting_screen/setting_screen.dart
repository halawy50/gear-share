import 'package:flutter/material.dart';
import 'package:gear_share/constant/app_routes.dart';
import 'package:gear_share/constant/color.dart';
import '../../../../service/server.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final Server _server = Server();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الاعدادات'),
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildSettingItem(
                        title: "الملف الشخصي",
                        onTap: () {
                          // Navigate to profile screen
                          Navigator.pushNamed(context, AppRoutes.showProfileScreen);
                        },
                      ),
                      const Divider(),
                      _buildSettingItem(
                        title: "منتجاتي",
                        onTap: () {
                          // Navigate to my products screen
                          Navigator.pushNamed(context, AppRoutes.myProductsScreen);
                        },
                      ),
                      const Divider(),
                      _buildSettingItem(
                        title: "السياسة والخصوصية",
                        onTap: () {

                          // Navigate to privacy policy screen
                          // For example: Navigator.pushNamed(context, AppRoutes.privacyPolicyScreen);
                          Navigator.pushNamed(context, AppRoutes.privacyPolicyScreen);
                        },
                      ),
                      const Divider(),
                      _buildSettingItem(
                        title: "تواصل معنا",
                        onTap: () {
                          _showContactDialog();
                          // Navigate to contact us screen
                        },
                      ),
                      const Divider(),
                      _buildSettingItem(
                        title: "عن التطبيق",
                        onTap: () {
                          // Show about dialog
                          _showAboutDialog();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildLogoutButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required String title,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: ColorConstant.black,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorConstant.red,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(vertical: 15),
        minimumSize: const Size(double.infinity, 55),
      ),
      onPressed: _isLoading ? null : _handleLogout,
      child: _isLoading
          ? const SizedBox(
        height: 24,
        width: 24,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      )
          : const Text(
        "تسجيل الخروج",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    setState(() => _isLoading = true);

    try {
      await _server.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.signInScreen,
              (route) => false
      );
    } catch (e) {
      // Handle error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء تسجيل الخروج: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
                "Share",
                style: TextStyle(
                    color: ColorConstant.green,
                    fontWeight: FontWeight.bold
                )
            ),
            Text(
                "Gear",
                style: TextStyle(
                    color: ColorConstant.black,
                    fontWeight: FontWeight.bold
                )
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "الإصدار 1.0.0",
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              "تطبيق لمشاركة وتأجير المعدات",
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إغلاق"),
          ),
        ],
      ),
    );
  }


  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Center(
          child: Text(
            "تواصل معنا",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "صاحب التطبيق:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              "محمد نعمان",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 12),

            Text(
              "رقم الهاتف:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              "+20 102 137 0105",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إغلاق"),
          ),
        ],
      ),
    );
  }

}