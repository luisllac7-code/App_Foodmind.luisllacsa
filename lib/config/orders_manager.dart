import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Modelo de datos para un pedido de receta
class RecipeOrder {
  final String id; // ID único para Firestore
  final String title;
  final String category;
  final String time;
  final String imagePath;
  final DateTime addedAt;

  RecipeOrder({
    required this.id,
    required this.title,
    required this.category,
    required this.time,
    required this.imagePath,
    required this.addedAt,
  });

  // Convertir a Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'time': time,
      'imagePath': imagePath,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }

  // Crear desde Map de Firestore
  factory RecipeOrder.fromMap(String id, Map<String, dynamic> map) {
    return RecipeOrder(
      id: id,
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      time: map['time'] ?? '',
      imagePath: map['imagePath'] ?? '',
      addedAt: (map['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

// Gestor de pedidos con persistencia en Firebase
class OrdersManager extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<RecipeOrder> _orders = [];
  bool _isLoading = false;

  List<RecipeOrder> get orders => _orders;
  bool get isLoading => _isLoading;
  int get orderCount => _orders.length;

  // Cargar pedidos desde Firebase
  Future<void> loadOrders() async {
    final user = _auth.currentUser;
    if (user == null) {
      _orders = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('orders')
          .doc(user.uid)
          .collection('recipes')
          .orderBy('addedAt', descending: true)
          .get();

      _orders = snapshot.docs
          .map((doc) => RecipeOrder.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      print('Error loading orders: $e');
      _orders = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Agregar una receta a pedidos
  Future<bool> addOrder({
    required String title,
    required String category,
    required String time,
    required String imagePath,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    // Verificar si ya existe
    if (_orders.any((order) => order.title == title)) {
      return false; // Ya existe
    }

    try {
      // Crear ID único basado en el título (normalizado)
      final id = title.toLowerCase().replaceAll(' ', '_');

      final newOrder = RecipeOrder(
        id: id,
        title: title,
        category: category,
        time: time,
        imagePath: imagePath,
        addedAt: DateTime.now(),
      );

      // Guardar en Firebase
      await _firestore
          .collection('orders')
          .doc(user.uid)
          .collection('recipes')
          .doc(id)
          .set(newOrder.toMap());

      // Actualizar lista local
      _orders.insert(0, newOrder);
      notifyListeners();

      return true;
    } catch (e) {
      print('Error adding order: $e');
      return false;
    }
  }

  // Remover una receta de pedidos
  Future<bool> removeOrder(String orderId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      // Eliminar de Firebase
      await _firestore
          .collection('orders')
          .doc(user.uid)
          .collection('recipes')
          .doc(orderId)
          .delete();

      // Actualizar lista local
      _orders.removeWhere((order) => order.id == orderId);
      notifyListeners();

      return true;
    } catch (e) {
      print('Error removing order: $e');
      return false;
    }
  }

  // Verificar si una receta ya está en pedidos
  bool isInOrders(String title) {
    return _orders.any((order) => order.title == title);
  }

  // Limpiar todos los pedidos
  Future<void> clearAllOrders() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('orders')
          .doc(user.uid)
          .collection('recipes')
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      _orders.clear();
      notifyListeners();
    } catch (e) {
      print('Error clearing orders: $e');
    }
  }
}
