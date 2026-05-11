import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProductPage extends StatelessWidget {
  const EditProductPage({super.key});

  final Color primaryColor = const Color(0xFFF06533); // لون مذاقي البرتقالي

  // دالة تفتح نافذة التعديل بتصميم عصري
  void _showEditDialog(BuildContext context, DocumentSnapshot doc) {
    TextEditingController nameController = TextEditingController(text: doc['name']);
    TextEditingController priceController = TextEditingController(text: doc['price']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        title: Column(
          children: [
            Icon(Icons.edit_note_rounded, color: primaryColor, size: 40),
            const SizedBox(height: 10),
            const Text("تعديل تفاصيل المنتج", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogTextField(nameController, "اسم المنتج", Icons.fastfood_rounded),
            const SizedBox(height: 15),
            _buildDialogTextField(priceController, "السعر (ريال)", Icons.payments_rounded, isNumber: true),
          ],
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("إلغاء", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: () async {
                    await doc.reference.update({
                      'name': nameController.text,
                      'price': priceController.text,
                    });
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text("حفظ التغيير", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ويدجت لبناء حقول الإدخال داخل الدايلوج
  Widget _buildDialogTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.right,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryColor, size: 20),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: primaryColor, width: 1.5)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // خلفية هادئة
      appBar: AppBar(
        title: const Text("تعديل المنيو", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // --- 1. العلامة المائية في الخلفية ---
          Positioned(
            bottom: 50,
            left: -30,
            child: Opacity(
              opacity: 0.04, // شفافة جداً لعدم التشويش
              child: Icon(Icons.soup_kitchen_rounded, size: 350, color: primaryColor),
            ),
          ),
          
          StreamBuilder(
            stream: FirebaseFirestore.instance.collection('products').snapshots(),
            builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
              if (snapshot.hasError) return const Center(child: Text("حدث خطأ ما"));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var doc = snapshot.data!.docs[index];
                  return _buildProductItem(context, doc);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // تصميم كرت المنتج الفردي
  Widget _buildProductItem(BuildContext context, DocumentSnapshot doc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // زر التعديل المطور
          ElevatedButton(
            onPressed: () => _showEditDialog(context, doc),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE3F2FD),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Row(
              children: [
                const Icon(Icons.edit_rounded, size: 16, color: Colors.blue),
                const SizedBox(width: 5),
                const Text("تعديل", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // البيانات جهة اليمين
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  doc['name'],
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2D2D2D)),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Text(
                  "${doc['price']} ريال",
                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}