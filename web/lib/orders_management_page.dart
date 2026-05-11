import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  final Color brandColor = const Color(0xFFF06533);

  // دالة تحديث الحالة في الفايربيس (تأكد من تنظيف النص)
  void _updateStatus(String docId, String newStatus) {
    FirebaseFirestore.instance.collection('orders').doc(docId).update({
      'status': newStatus.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("إدارة طلبات مذاقي 👨‍🍳", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: brandColor, centerTitle: true, elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("حدث خطأ"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          var orders = snapshot.data!.docs;
          if (orders.isEmpty) return const Center(child: Text("لا توجد طلبات حالياً"));

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: orders.length,
            itemBuilder: (context, i) {
              var order = orders[i].data() as Map<String, dynamic>;
              String docId = orders[i].id;
              // معالجة الحالة لضمان عدم وجود مسافات تفسد الشرط
              String status = (order['status'] ?? 'قيد الانتظار').toString().trim();

              return _buildOrderCard(docId, order, status);
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(String id, Map<String, dynamic> data, String status) {
    List items = data['items'] ?? [];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        // تغيير لون الإطار حسب الحالة لسهولة التمييز
        border: Border.all(color: _getStatusColor(status).withOpacity(0.2), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ListTile(
            title: Text(data['customerName'] ?? "عميل جديد", 
              textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("📞 ${data['phone'] ?? ''}", textAlign: TextAlign.right),
            leading: _buildStatusBadge(status),
            trailing: CircleAvatar(
              backgroundColor: brandColor.withOpacity(0.1), 
              child: Icon(Icons.person, color: brandColor),
            ),
          ),
          const Divider(),
          Text("الأصناف المطلوبة:", style: const TextStyle(fontWeight: FontWeight.bold)),
          ...items.map((item) => Text("- ${item['name']} (${item['price']} ريال)", 
            textAlign: TextAlign.right)).toList(),
          const SizedBox(height: 10),
          Text("الإجمالي: ${data['totalPrice']} ريال", 
            style: TextStyle(color: brandColor, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 15),
          
          // هنا يتم بناء الأزرار التي ستتحكم في علامات الصح عند العميل
          _buildActionButtons(id, status),
        ],
      ),
    );
  }

  Widget _buildActionButtons(String id, String status) {
    // 1. حالة الانتظار -> الزر يحولها لـ "تم قبول الطلب" (يفعل أول علامة صح)
    if (status == 'قيد الانتظار') {
      return Row(children: [
        Expanded(child: ElevatedButton(
          onPressed: () => _updateStatus(id, "تم قبول الطلب"), 
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green), 
          child: const Text("قبول الطلب ✅", style: TextStyle(color: Colors.white)))),
        const SizedBox(width: 10),
        Expanded(child: ElevatedButton(
          onPressed: () => _updateStatus(id, "مرفوض"), 
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red), 
          child: const Text("رفض", style: TextStyle(color: Colors.white)))),
      ]);
    } 
    // 2. حالة القبول -> الزر يحولها لـ "جاري التحضير" (يفعل ثاني علامة صح)
    else if (status == 'تم قبول الطلب') {
      return SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: () => _updateStatus(id, "جاري التحضير"), 
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), 
        child: const Text("بدء التحضير 👨‍🍳", style: TextStyle(color: Colors.white))));
    } 
    // 3. حالة التحضير -> الزر يحولها لـ "جاري التوصيل" (يفعل ثالث علامة صح)
    else if (status == 'جاري التحضير') {
      return SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: () => _updateStatus(id, "جاري التوصيل"), 
        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), 
        child: const Text("إرسال مع المندوب 🚚", style: TextStyle(color: Colors.white))));
    } 
    // 4. حالة التوصيل -> الزر يحولها لـ "تم التسليم" (يفعل آخر علامة صح)
    else if (status == 'جاري التوصيل') {
      return SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: () => _updateStatus(id, "تم التسليم"), 
        style: ElevatedButton.styleFrom(backgroundColor: Colors.teal), 
        child: const Text("تم التسليم بنجاح ✨", style: TextStyle(color: Colors.white))));
    }
    
    return const Center(child: Text("✅ الطلب مكتمل ومسلم للعميل", 
      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)));
  }

  Widget _buildStatusBadge(String status) {
    Color color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), 
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Color _getStatusColor(String status) {
    if (status == 'تم قبول الطلب') return Colors.green;
    if (status == 'جاري التحضير') return Colors.blue;
    if (status == 'جاري التوصيل') return Colors.orange;
    if (status == 'تم التسليم') return Colors.teal;
    if (status == 'مرفوض') return Colors.red;
    return Colors.orange;
  }
}