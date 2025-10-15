import 'dart:convert';
import 'package:faker/faker.dart';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';

// ฟังก์ชันสำหรับเรียก Pexels API
Future<String> getFruitImageUrl(String fruitName, String apiKey) async {
  final url = Uri.parse('https://api.pexels.com/v1/search?query=$fruitName&per_page=1');
  try {
    final response = await http.get(
      url,
      headers: {'Authorization': apiKey},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['photos'].isNotEmpty) {
        return data['photos'][0]['src']['medium'];
      }
    }
    print('Pexels API Error or no photo found: ${response.statusCode}');
    return 'https://via.placeholder.com/200/FF0000/FFFFFF?text=Not+Found';
  } catch (e) {
    print('Network Error: $e');
    return 'https://via.placeholder.com/200/000000/FFFFFF?text=Network+Error';
  }
}

Future<void> main() async {
  final pb = PocketBase('http://127.0.0.1:8090');
  final faker = Faker();

  // --- ✅ วาง PEXELS API KEY ของคุณตรงนี้ ---
  // (หลังจากนี้ให้ใช้ Key ใหม่ที่คุณสร้างขึ้นมาแทนนะครับ)
  final pexelsApiKey = 'xSBDfobIAaM9U29FCseHZ6yMbl14iiwC03jByBvPByq3jEIAxzF04X5x';

  final fruitList = [
    'Apple', 'Banana', 'Orange', 'Grape', 'Strawberry',
    'Mango', 'Pineapple', 'Watermelon', 'Blueberry', 'Raspberry',
    'Durian', 'Lychee', 'Mangosteen', 'Rambutan'
  ];

  print('Adding 100 fake fruits using Pexels API to PocketBase...');

  for (var i = 0; i < 100; i++) {
    final fruitName = faker.randomGenerator.element(fruitList);
    final imageUrl = await getFruitImageUrl(fruitName, pexelsApiKey);
    final fruitData = <String, dynamic>{
      "name": fruitName,
      "price": faker.randomGenerator.decimal(scale: 50, min: 15),
      "imageUrl": imageUrl,
    };
    try {
      await pb.collection('fruits').create(body: fruitData);
      print('Added (${i + 1}/100): ${fruitData['name']} with image from Pexels');
    } catch (e) {
      print('Error adding fruit to PocketBase: $e');
    }
  }

  print('✅ Done!');
}