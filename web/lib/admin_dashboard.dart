import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'products_page.dart';
import 'orders_management_page.dart';
import 'edit_product_page.dart';
import 'login_page.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  final Color primaryColor = const Color(0xFFF06533); 
  final Color bgColor = const Color(0xFFF8F9FA); 

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          Positioned(
            bottom: -70,
            left: -70,
            child: Opacity(
              opacity: 0.07,
              child: Icon(Icons.restaurant, size: 350, color: primaryColor),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  
                  // تعديل: عكس اتجاه سهم تسجيل الخروج لليسار
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: Transform.flip(
                        flipX: true, // عكس الأيقونة
                        child: Icon(Icons.logout_rounded, color: primaryColor, size: 30),
                      ),
                      onPressed: () => _logout(context),
                    ),
                  ),

                  _buildHeaderCard(),

                  const SizedBox(height: 40),
                  
                  const Text(
                    "التحكم السريع",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2D2D2D)),
                  ),
                  
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _buildMenuCard(
                          context,
                          "قائمة المنتجات",
                          "عرض المنيو",
                          Icons.restaurant_menu_rounded,
                          const ProductsPage(),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildMenuCard(
                          context,
                          "تعديل الأصناف",
                          "تحديث البيانات",
                          Icons.edit_document,
                          const EditProductPage(),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // تعديل: كرت إدارة الطلبات أصبح أبيض مثل البقية
                  _buildWideMenuCard(
                    context,
                    "إدارة الطلبات الواردة",
                    "متابعة طلبات الزبائن",
                    Icons.assignment_turned_in_rounded,
                    const AdminOrdersPage(),
                  ),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 35),
          ),
          const SizedBox(width: 15),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("لوحة تحكم الإدارة", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
              Text("مرحباً بك، مطعم مذاقي ✨", style: TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, String subTitle, IconData icon, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        height: 180,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: primaryColor.withOpacity(0.1), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: primaryColor, size: 32),
            ),
            const SizedBox(height: 15),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            const SizedBox(height: 5),
            Text(subTitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  // الكرت العريض: تم تعديله ليكون باللون الأبيض (مثل طلبك)
  Widget _buildWideMenuCard(BuildContext context, String title, String subTitle, IconData icon, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white, // تغيير من برتقالي إلى أبيض
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: primaryColor.withOpacity(0.1), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: primaryColor, size: 35), // أيقونة برتقالية
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFF2D2D2D))),
                  Text(subTitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade400, size: 18),
          ],
        ),
      ),
    );
  }
}