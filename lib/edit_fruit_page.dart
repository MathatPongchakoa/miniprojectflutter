import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'models/models.dart';

final pb = PocketBase('http://127.0.0.1:8090');

class EditFruitPage extends StatefulWidget {
  final Fruit fruit;
  const EditFruitPage({super.key, required this.fruit});

  @override
  State<EditFruitPage> createState() => _EditFruitPageState();
}

class _EditFruitPageState extends State<EditFruitPage> {
  late final TextEditingController nameController;
  late final TextEditingController priceController;
  late final TextEditingController imageUrlController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.fruit.name);
    priceController = TextEditingController(text: widget.fruit.price.toString());
    imageUrlController = TextEditingController(text: widget.fruit.imageUrl);
  }

  Future<void> updateFruit() async {
    setState(() => isLoading = true);
    try {
      final body = <String, dynamic>{
        "name": nameController.text,
        "price": double.tryParse(priceController.text) ?? 0.0,
        "imageUrl": imageUrlController.text,
      };
      await pb.collection('fruits').update(widget.fruit.id, body: body);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("บันทึกข้อมูลสำเร็จ!")));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("เกิดข้อผิดพลาด: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("แก้ไขข้อมูล ${widget.fruit.name}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.network(
              imageUrlController.text,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                );
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "ชื่อผลไม้"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: "ราคา"),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: imageUrlController,
              decoration: const InputDecoration(labelText: "Image URL"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : updateFruit,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("บันทึก"),
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }
}