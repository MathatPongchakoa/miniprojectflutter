class Fruit {
  String id;
  String name;
  double price;
  String imageUrl; // เปลี่ยนมาใช้ imageUrl ที่เป็น String

  Fruit({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
  });

  factory Fruit.fromJson(Map<String, dynamic> json) {
    return Fruit(
      id: json['id'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      // ดึงข้อมูลจาก field 'imageUrl' และถ้าไม่มีให้เป็นค่าว่าง
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  // toJson ไม่ต้องแก้ไข เพราะเราไม่ได้ส่งรูปกลับไป
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
    };
  }
}