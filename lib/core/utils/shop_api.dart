
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/auth_storage.dart';

// ---------------------------------------------------------------------------
// أدوات تحويل (Sequelize بيرجّع الـ DECIMAL كنص، فبنحوّله)
// ---------------------------------------------------------------------------

double _toDouble(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
int _toInt(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
DateTime? _toDate(dynamic v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();

// 🔌 شكل حقل image في الباك object فيه public_id. لو الصور مش بتظهر في السلة،
// اطبعي listing['image'] وابعتيهولي وأظبط اسم المفتاح.
String? _imageUrl(dynamic image) {
  if (image is String && image.startsWith('http')) return image;
  if (image is Map) {
    for (final key in const ['secure_url', 'url', 'publicUrl', 'public_url']) {
      final value = image[key];
      if (value is String && value.startsWith('http')) return value;
    }
  }
  return null;
}

Map<String, dynamic> _asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

// ---------------------------------------------------------------------------
// الموديلز
// ---------------------------------------------------------------------------

class Ingredient {
  final String name;
  final bool isAllergen;

  const Ingredient({required this.name, required this.isAllergen});
}

class ListingDetails {
  final int id;
  final String title;
  final String description;
  final double price;
  final int quantityLeft;
  final DateTime? pickupFrom;
  final DateTime? pickupTo;
  final DateTime? expiresAt;
  final String restaurantName;
  final String restaurantPlace;
  final List<Ingredient> ingredients;

  const ListingDetails({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.quantityLeft,
    required this.pickupFrom,
    required this.pickupTo,
    required this.expiresAt,
    required this.restaurantName,
    required this.restaurantPlace,
    required this.ingredients,
  });

  String get restaurantLine => restaurantPlace.isEmpty
      ? restaurantName
      : '$restaurantName · $restaurantPlace';

  factory ListingDetails.fromJson(Map<String, dynamic> j) {
    final restaurant = _asMap(j['restaurant']);

    dynamic raw = j['ingredients'];
    if (raw is String) {
      try {
        raw = jsonDecode(raw);
      } catch (_) {
        raw = null;
      }
    }
    final ingredients = raw is List
        ? raw
        .whereType<Map>()
        .map((e) => Ingredient(
      name: '${e['name'] ?? ''}'.trim(),
      isAllergen: e['isAllergen'] == true,
    ))
        .where((i) => i.name.isNotEmpty)
        .toList()
        : <Ingredient>[];

    final place = ['${restaurant['area'] ?? ''}', '${restaurant['city'] ?? ''}']
        .where((s) => s.trim().isNotEmpty)
        .join(', ');

    return ListingDetails(
      id: _toInt(j['id']),
      title: '${j['title'] ?? ''}',
      description: '${j['description'] ?? ''}',
      price: _toDouble(j['price']),
      quantityLeft: _toInt(j['quantityLeft']),
      pickupFrom: _toDate(j['pickupFrom']),
      pickupTo: _toDate(j['pickupTo']),
      expiresAt: _toDate(j['expiresAt']),
      restaurantName: '${restaurant['name'] ?? ''}',
      restaurantPlace: place,
      ingredients: ingredients,
    );
  }
}

class CartProduct {
  final int listingId;
  final String title;
  final String? imageUrl;
  final String restaurantName;
  final double price;
  final int quantity;
  final double finalPrice;
  final int quantityLeft;
  final bool available;

  const CartProduct({
    required this.listingId,
    required this.title,
    required this.imageUrl,
    required this.restaurantName,
    required this.price,
    required this.quantity,
    required this.finalPrice,
    required this.quantityLeft,
    required this.available,
  });

  factory CartProduct.fromJson(Map<String, dynamic> j) {
    return CartProduct(
      listingId: _toInt(j['listingId']),
      title: '${j['title'] ?? ''}',
      imageUrl: _imageUrl(j['image']),
      restaurantName: '${_asMap(j['restaurant'])['name'] ?? ''}',
      price: _toDouble(j['price']),
      quantity: _toInt(j['quantity']),
      finalPrice: _toDouble(j['finalPrice']),
      quantityLeft: _toInt(j['quantityLeft']),
      available: j['available'] != false,
    );
  }
}

class CartData {
  final List<CartProduct> products;
  final int ordersCount;
  final double subTotal;
  final double deliveryFee;

  const CartData({
    required this.products,
    required this.ordersCount,
    required this.subTotal,
    required this.deliveryFee,
  });

  double get total => subTotal + deliveryFee;
  bool get isEmpty => products.isEmpty;
  bool get allAvailable => products.every((p) => p.available);

  factory CartData.fromJson(Map<String, dynamic> j) {
    final list = j['products'];
    return CartData(
      products: list is List
          ? list
          .whereType<Map>()
          .map((e) => CartProduct.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : <CartProduct>[],
      ordersCount: _toInt(j['ordersCount']),
      subTotal: _toDouble(j['subTotal']),
      deliveryFee: _toDouble(j['deliveryFee']),
    );
  }
}

// ---------------------------------------------------------------------------
// الـ API
// ---------------------------------------------------------------------------

class ShopApi {
  ShopApi._();

  // 🔌 لو مسارات الباك مختلفة غيّريها هنا بس
  static const _listings = '/listings';
  static const _cart = '/cart';

  /// الزيادة دي بتخلي شاشة الـ Cart تعمل refresh بعد Add to Cart
  static final ValueNotifier<int> cartChanged = ValueNotifier<int>(0);

  static Future<String> _token() async {
    final token = await AuthStorage.getToken(); // 🔌 اسم الدالة حسب AuthStorage
    if (token == null || token.isEmpty) {
      throw const ApiException('Please log in again.', statusCode: 401);
    }
    return token;
  }

  static Future<ListingDetails> getListing(String id) async {
    final data = await _send('GET', '$_listings/$id');
    return ListingDetails.fromJson(_asMap(data['listing']));
  }

  static Future<CartData> getCart() async {
    final data = await _send('GET', _cart, auth: true);
    return CartData.fromJson(_asMap(data['cart']));
  }

  /// بيستبدل الكمية (مش بيزودها)
  static Future<CartData> addToCart({
    required String listingId,
    required int quantity,
  }) async {
    final data = await _send(
      'POST',
      _cart,
      auth: true,
      body: {
        'listingId': int.tryParse(listingId) ?? listingId,
        'quantity': quantity,
      },
    );
    return CartData.fromJson(_asMap(data['cart']));
  }

  static Future<CartData> removeFromCart(int listingId) async {
    final data = await _send('DELETE', '$_cart/$listingId', auth: true);
    return CartData.fromJson(_asMap(data['cart']));
  }

  static Future<Map<String, dynamic>> _send(
      String method,
      String path, {
        bool auth = false,
        Map<String, dynamic>? body,
      }) async {
    try {
      final headers = auth
          ? ApiServices.authHeaders(await _token())
          : {'Content-Type': 'application/json', 'Accept': 'application/json'};

      final request = http.Request(method, Uri.parse('${ApiConfig.baseUrl}$path'))
        ..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);

      final streamed = await request.send().timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamed);
      return _handle(response);
    } on TimeoutException {
      throw const ApiException(
          'The server took too long to respond. Please try again.');
    } on http.ClientException {
      throw const ApiException(
          'Could not connect to the server. Check your connection.');
    }
  }

  static Map<String, dynamic> _handle(http.Response response) {
    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) data = decoded;
    } catch (_) {}

    if (response.statusCode >= 200 && response.statusCode < 300) return data;

    throw ApiException(
      (data['message'] ?? 'Something went wrong').toString(),
      statusCode: response.statusCode,
    );
  }
}