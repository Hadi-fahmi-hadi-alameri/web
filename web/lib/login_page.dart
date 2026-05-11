import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // المتحكمات لاستخراج النص من الحقول
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  
  // حالة التحميل لإظهار مؤشر الانتظار عند الضغط على الزر
  bool _isLoading = false;

  // الألوان الخاصة بهوية المطعم
  final Color customOrange = const Color(0xFFF06533);
  final Color lightGrey = const Color(0xFFF8F9FA);

  // دالة تسجيل الدخول باستخدام Firebase
  Future<void> _login() async {
    // التأكد من أن الحقول ليست فارغة قبل الإرسال
    if (emailController.text.isEmpty || passController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إدخال كافة البيانات")),
      );
      return;
    }

    setState(() => _isLoading = true); // تشغيل مؤشر التحميل

    try {
      // محاولة تسجيل الدخول عبر فيربيس
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passController.text.trim(),
      );

      // حفظ حالة تسجيل الدخول في ذاكرة الجهاز ليبقى الحساب مفتوحاً
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);

      if (!mounted) return;
      
      // الانتقال للوحة التحكم وحذف صفحة الدخول من الـ Stack
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => const AdminDashboard())
      );
    } catch (e) {
      // إظهار خطأ في حال كانت البيانات غير صحيحة
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("فشل الدخول: تأكد من البريد وكلمة المرور")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false); // إيقاف مؤشر التحميل
    }
  }

  @override
  Widget build(BuildContext context) {
    // حساب عرض الكرت بناءً على حجم الشاشة ليتناسب مع الويب والجوال
    double screenWidth = MediaQuery.of(context).size.width;
    double cardWidth = screenWidth > 600 ? 480 : screenWidth * 0.85;

    return Scaffold(
      backgroundColor: Colors.white, 
      body: Stack( // استخدام Stack لوضع العلامة المائية خلف المحتوى
        children: [
          // --- 1. العلامة المائية (نصوص وأيقونات باهتة) ---
          Positioned(
            top: -50,
            left: -50,
            child: Opacity(
              opacity: 0.03,
              child: Icon(Icons.restaurant_menu, size: 400, color: Colors.black),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 40,
            child: Opacity(
              opacity: 0.05,
              child: Text(
                "MOZAGI", 
                style: TextStyle(
                  fontSize: 80, 
                  fontWeight: FontWeight.w900, // تصحيح: تم تغييرها من black إلى w900
                  letterSpacing: 10
                ),
              ),
            ),
          ),

          // --- 2. المحتوى الرئيسي (الكرت) ---
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Container(
                width: cardWidth,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06), // تم إزالة const لتجنب الخطأ
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // الشعار الدائري
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: customOrange.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.white,
                        backgroundImage: const NetworkImage(
                          'https://img.pikbest.com/png-images/orange-food-restaurant-logo-design_3059342.png!sw800',
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    const Text(
                      "نظام تسجيل الإدارة",
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF2D2D2D)),
                    ),
                    const SizedBox(height: 8),
                    
                    // اسم المطعم في تسمية برتقالية
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: customOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "مطعم مذاقي ✨",
                        style: TextStyle(fontSize: 14, color: customOrange, fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 45),

                    // حقل البريد الإلكتروني
                    _buildModernField(
                      controller: emailController,
                      hint: "البريد الإلكتروني",
                      icon: Icons.alternate_email_rounded,
                      isPass: false,
                    ),
                    const SizedBox(height: 20),
                    
                    // حقل كلمة المرور
                    _buildModernField(
                      controller: passController,
                      hint: "كلمة المرور",
                      icon: Icons.lock_outline_rounded,
                      isPass: true,
                    ),

                    const SizedBox(height: 45),

                    // زر تسجيل الدخول
                    _isLoading
                        ? CircularProgressIndicator(color: customOrange)
                        : Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: customOrange.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: customOrange,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 65),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                elevation: 0,
                              ),
                              child: const Text(
                                "دخول النظام",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ويدجت مخصصة لبناء حقول الإدخال بشكل متناسق
  Widget _buildModernField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isPass,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: lightGrey,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPass, // إخفاء النص إذا كانت كلمة مرور
        textAlign: TextAlign.right, // الكتابة من اليمين لليسار
        style: const TextStyle(fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.withOpacity(0.6), fontSize: 14),
          prefixIcon: Icon(icon, color: customOrange, size: 22), // أيقونة في البداية
          border: InputBorder.none, // إخفاء الحدود الافتراضية
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        ),
      ),
    );
  }
}