import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'models/models.dart'; // ตรวจสอบให้แน่ใจว่าไฟล์ model ถูกแก้ไขแล้ว
import 'edit_fruit_page.dart';

// สร้าง instance ของ PocketBase ไว้ที่เดียวเพื่อเรียกใช้ง่าย
final pb = PocketBase('http://127.0.0.1:8090');

class FruitListPage extends StatefulWidget {
  const FruitListPage({super.key});

  @override
  State<FruitListPage> createState() => _FruitListPageState();
}

class _FruitListPageState extends State<FruitListPage> {
  Future<List<Fruit>> getFruits() async {
    final records = await pb.collection('fruits').getFullList(sort: '-created');
    // แปลงข้อมูลที่ได้จาก PocketBase ให้เป็น List<Fruit>
    return records.map((record) => Fruit.fromJson(record.toJson())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("รายการผลไม้"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}), // กดเพื่อโหลดข้อมูลใหม่
          ),
        ],
      ),
      body: FutureBuilder<List<Fruit>>(
        future: getFruits(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("ไม่พบข้อมูลผลไม้"));
          }

          final fruits = snapshot.data!;
          return ListView.builder(
            itemCount: fruits.length,
            itemBuilder: (context, index) {
              final fruit = fruits[index];
              return ListTile(
                // --- จุดที่แก้ไข ---
                // 1. เปลี่ยนเงื่อนไขการเช็คจาก fruit.imageName.isNotEmpty
                //    มาเป็น fruit.imageUrl.isNotEmpty
                leading: fruit.imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.network(
                          // 2. ใช้ fruit.imageUrl โดยตรงได้เลย
                          fruit.imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          // แสดง Icon กรณีโหลดรูปไม่สำเร็จ
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.error, size: 40);
                          },
                        ),
                      )
                    : const Icon(Icons.image_not_supported, size: 40),
                // --- จบจุดที่แก้ไข ---
                title: Text(fruit.name),
                subtitle: Text("ราคา: ${fruit.price.toStringAsFixed(2)} บาท"),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditFruitPage(fruit: fruit),
                    ),
                  );
                  if (result == true) {
                    setState(() {});
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}