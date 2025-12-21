class Item {
  int? id;
  final String name;
  final String code;
  final String image;
  String category;

  int masuk;
  int keluar;
  int stok;
  double hargaJual;
  String? lastUpdated;
  
  // New Fields
  String? batchNumber;
  String? expiryDate;

  Item({
    this.id,
    required this.name,
    required this.code,
    required this.image,
    required this.category,
    required this.masuk,
    required this.keluar,
    required this.stok,
    required this.hargaJual,
    this.lastUpdated,
    this.batchNumber,
    this.expiryDate,
  });

  // Convert a Item into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'image': image,
      'category': category,
      'masuk': masuk,
      'keluar': keluar,
      'stok': stok,
      'harga_jual': hargaJual,
      'last_updated': lastUpdated,
      'batch_number': batchNumber,
      'expiry_date': expiryDate,
    };
  }

  // Implement toString to make it easier to see information about
  // each item when using the print statement.
  @override
  String toString() {
    return 'Item{id: $id, name: $name, code: $code, stock: $stok}';
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] is int ? map['id'] : int.tryParse(map['id'].toString()),
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      image: map['image'] ?? '',
      category: map['category'] ?? '',
      masuk: map['masuk'] is int ? map['masuk'] : int.tryParse(map['masuk'].toString()) ?? 0,
      keluar: map['keluar'] is int ? map['keluar'] : int.tryParse(map['keluar'].toString()) ?? 0,
      stok: map['stok'] is int ? map['stok'] : int.tryParse(map['stok'].toString()) ?? 0,
      hargaJual: (map['harga_jual'] is num) ? map['harga_jual'].toDouble() : double.tryParse(map['harga_jual'].toString()) ?? 0.0,
      lastUpdated: map['last_updated'],
      batchNumber: map['batch_number'],
      expiryDate: map['expiry_date'],
    );
  }
}
