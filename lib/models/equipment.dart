class Equipment {
  final String name;
  final String code;
  final String image;
  bool isAvailable;
  final String category;

  Equipment({
    required this.name,
    required this.code,
    required this.image,
    required this.category,
    this.isAvailable = true,
  });
}

final List<Equipment> equipments = [
  Equipment(name: 'Laptop Acer', code: 'LTP-AC01', image: 'https://via.placeholder.com/150', category: 'Laptop', isAvailable: true),
  Equipment(name: 'Laptop Asus', code: 'LTP-AS02', image: 'https://via.placeholder.com/150', category: 'Laptop', isAvailable: false),
  Equipment(name: 'Proyektor Epson', code: 'PRJ-EP01', image: 'https://via.placeholder.com/150', category: 'Proyektor', isAvailable: true),
  Equipment(name: 'Kabel HDMI 5m', code: 'KBL-HM05', image: 'https://via.placeholder.com/150', category: 'Kabel', isAvailable: true),
];
