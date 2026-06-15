import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String name;
  final String icon;

  CategoryModel({required this.id, required this.name, required this.icon});
}

class ProductModel {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final double price;
  final int stock;
  final String imageUrl;
  final bool isFlashSale;
  final double discountPrice;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.price,
    required this.stock,
    required this.imageUrl,
    this.isFlashSale = false,
    this.discountPrice = 0.0,
  });
}

final categoriesProvider = Provider<List<CategoryModel>>((ref) {
  return [
    CategoryModel(id: 'sayur', name: 'Sayuran', icon: '🥦'),
    CategoryModel(id: 'buah', name: 'Buah', icon: '🍎'),
    CategoryModel(id: 'bumbu', name: 'Bumbu Dapur', icon: '🧄'),
    CategoryModel(id: 'beras', name: 'Beras', icon: '🌾'),
    CategoryModel(id: 'minyak', name: 'Minyak Goreng', icon: '🍳'),
    CategoryModel(id: 'telur', name: 'Telur', icon: '🥚'),
    CategoryModel(id: 'frozen', name: 'Frozen Food', icon: '🥩'),
    CategoryModel(id: 'bayi', name: 'Produk Bayi', icon: '👶'),
    CategoryModel(id: 'rumah', name: 'Alat Rumah Tangga', icon: '🧹'),
    CategoryModel(id: 'lpg', name: 'LPG Gas', icon: '🔥'),
    CategoryModel(id: 'galon', name: 'Galon Air', icon: '💧'),
  ];
});

final productsProvider = StreamProvider<List<ProductModel>>((ref) {
  // We stream from Firestore products collection.
  // If it fails or is empty, we fall back to a rich list of local dummy products.
  final firestore = FirebaseFirestore.instance;
  
  return firestore.collection('products').snapshots().map((snapshot) {
    if (snapshot.docs.isEmpty) {
      return _dummyProducts;
    }
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProductModel(
        id: doc.id,
        name: data['name'] ?? '',
        description: data['description'] ?? '',
        categoryId: data['categoryId'] ?? 'sayur',
        price: (data['price'] as num?)?.toDouble() ?? 0.0,
        stock: (data['stock'] as num?)?.toInt() ?? 0,
        imageUrl: data['imageUrl'] ?? 'https://images.unsplash.com/photo-1542838132-92c53300491e',
        isFlashSale: data['isFlashSale'] ?? false,
        discountPrice: (data['discountPrice'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();
  });
});

final _dummyProducts = [
  ProductModel(
    id: 'p1',
    name: 'Bayam Segar Sukabumi (Ikat)',
    description: 'Bayam segar langsung dipetik dari kebun lokal Sukabumi. Kaya zat besi dan serat.',
    categoryId: 'sayur',
    price: 4500,
    stock: 50,
    imageUrl: 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?q=80&w=400&auto=format&fit=crop',
    isFlashSale: true,
    discountPrice: 3000,
  ),
  ProductModel(
    id: 'p2',
    name: 'Tomat Merah Segar (500g)',
    description: 'Tomat merah ranum, segar, cocok untuk sambal atau sop keluarga.',
    categoryId: 'sayur',
    price: 8000,
    stock: 25,
    imageUrl: 'https://images.unsplash.com/photo-1595855759920-86582396756a?q=80&w=400&auto=format&fit=crop',
  ),
  ProductModel(
    id: 'p3',
    name: 'Minyak Goreng Bimoli (2L)',
    description: 'Minyak goreng kelapa sawit berkualitas tinggi untuk hasil masakan garing merata.',
    categoryId: 'minyak',
    price: 36000,
    stock: 10,
    imageUrl: 'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?q=80&w=400&auto=format&fit=crop',
    isFlashSale: true,
    discountPrice: 33500,
  ),
  ProductModel(
    id: 'p4',
    name: 'Beras Pandan Wangi Cianjur (5kg)',
    description: 'Beras pulen dengan aroma harum pandan alami khas daerah pegunungan.',
    categoryId: 'beras',
    price: 78000,
    stock: 15,
    imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?q=80&w=400&auto=format&fit=crop',
  ),
  ProductModel(
    id: 'p5',
    name: 'Telur Ayam Negeri (1kg)',
    description: 'Telur segar pilihan isi 15-16 butir per kilogram.',
    categoryId: 'telur',
    price: 28000,
    stock: 40,
    imageUrl: 'https://images.unsplash.com/photo-1516448620398-c5f44bf9f441?q=80&w=400&auto=format&fit=crop',
  ),
  ProductModel(
    id: 'p6',
    name: 'Gas LPG Pertamina (3kg)',
    description: 'Tabung gas isi ulang resmi Pertamina 3kg untuk keperluan memasak harian.',
    categoryId: 'lpg',
    price: 22000,
    stock: 12,
    imageUrl: 'https://images.unsplash.com/photo-1628157582853-a796fa650a6a?q=80&w=400&auto=format&fit=crop',
  ),
  ProductModel(
    id: 'p7',
    name: 'Aqua Galon Isi Ulang (19L)',
    description: 'Air minum berkualitas untuk kebutuhan hidrasi harian keluarga.',
    categoryId: 'galon',
    price: 20000,
    stock: 18,
    imageUrl: 'https://images.unsplash.com/photo-1608889175123-8ec330b86f84?q=80&w=400&auto=format&fit=crop',
  ),
];
