import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' as excel_lib;
import 'dart:typed_data';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

// تم حذف الكلاس الدخيل _LoginPageState وترك الهيكل الصحيح فقط
class _ProductsPageState extends State<ProductsPage> {
  bool _isLoading = false;
  final Color primaryColor = const Color(0xFFF06533); 

  // --- دالة رفع ملف الإكسل ---
  Future<void> _uploadFromExcel() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
      withData: true,
    );

    if (result != null) {
      setState(() => _isLoading = true);
      try {
        Uint8List? bytes = result.files.first.bytes;
        var excel = excel_lib.Excel.decodeBytes(bytes!);

        for (var table in excel.tables.keys) {
          var rows = excel.tables[table]!.rows;
          // تخطي الصف الأول (العناوين)
          for (var i = 1; i < rows.length; i++) {
            var row = rows[i];
            if (row.isEmpty || row[0] == null) continue;

            await FirebaseFirestore.instance.collection('products').add({
              'name': row[0]?.value.toString(),
              'price': row[1]?.value.toString(),
              'category': row[2]?.value.toString(),
              'image_url': row[3]?.value.toString(),
              'created_at': FieldValue.serverTimestamp(),
            });
          }
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ تم رفع المنتجات بنجاح")),
          );
        }
      } catch (e) {
        debugPrint("Error: $e");
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("المنتجات", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // 1. العلامة المائية لشعار المطعم في الخلفية
          Center(
            child: Opacity(
              opacity: 0.03, 
              child: Image.network(
                'https://img.pikbest.com/png-images/orange-food-restaurant-logo-design_3059342.png!sw800',
                width: 300,
              ),
            ),
          ),
          
          _isLoading 
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
              child: Column(
                children: [
                  // الجزء العلوي الملون (Header)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Image.network(
                          'https://cdn-icons-png.flaticon.com/512/3075/3075977.png',
                          height: 80,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // عرض المنتجات من فيربيس
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('products').orderBy('created_at', descending: true).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return const Center(child: Text("حدث خطأ في جلب البيانات"));
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                      
                      var docs = snapshot.data!.docs;
                      if (docs.isEmpty) return const Center(child: Text("لا توجد منتجات حالياً"));

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          return _buildProductCard(docs[index]);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadFromExcel,
        backgroundColor: primaryColor,
        icon: const Icon(Icons.cloud_upload_rounded, color: Colors.white),
        label: const Text("رفع Excel", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ويدجت كرت المنتج
  Widget _buildProductCard(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>; // استخراج البيانات بشكل آمن

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1), 
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              data['image_url'] ?? '',
              width: 75,
              height: 75,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 75, height: 75, color: Colors.grey[100],
                child: Icon(Icons.fastfood, color: primaryColor),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['name'] ?? 'بدون اسم',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Text(
                  "الفئة: ${data['category'] ?? 'عام'}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  "${data['price'] ?? '0'} ريال",
                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}