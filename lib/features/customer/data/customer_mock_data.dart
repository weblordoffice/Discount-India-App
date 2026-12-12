import 'package:flutter/material.dart';

class StoreModel {
  const StoreModel({
    required this.id,
    required this.name,
    required this.distance,
    required this.rating,
    required this.reviewsCount,
    required this.discountText,
    required this.address,
    required this.hours,
    required this.offerBanner,
    required this.highlights,
    required this.accentColor,
    required this.mapPosition,
  });

  final String id;
  final String name;
  final String distance;
  final double rating;
  final String reviewsCount;
  final String discountText;
  final String address;
  final String hours;
  final String offerBanner;
  final List<String> highlights;
  final Color accentColor;
  final Offset mapPosition;
}

class ProductDealModel {
  const ProductDealModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.discountPercent,
    required this.storeName,
    required this.badgeColor,
    required this.accentColor,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final int originalPrice;
  final int discountPercent;
  final String storeName;
  final Color badgeColor;
  final Color accentColor;
}

abstract final class CustomerMockData {
  static const List<String> locations = [
    'Bengaluru, Karnataka',
    'Mumbai, Maharashtra',
    'New Delhi, Delhi',
    'Hyderabad, Telangana',
    'Pune, Maharashtra',
  ];

  static const List<StoreModel> stores = [
    StoreModel(
      id: 'freshmart',
      name: 'FreshMart Supermarket',
      distance: '1.2 km',
      rating: 4.5,
      reviewsCount: '12k reviews',
      discountText: '10% OFF',
      address: '123 MG Road, Bengaluru, KA',
      hours: '8:00 AM - 11:00 PM',
      offerBanner: '10% OFF\non selected products',
      highlights: ['Fresh Produce', 'Daily Deals', 'Wide Range', '5% Cashback'],
      accentColor: Color(0xFF16A34A),
      mapPosition: Offset(0.24, 0.34),
    ),
    StoreModel(
      id: 'dmart',
      name: 'DMart',
      distance: '2.1 km',
      rating: 4.3,
      reviewsCount: '8.4k reviews',
      discountText: '8% OFF',
      address: '45 Indiranagar 100ft Rd, Bengaluru',
      hours: '9:00 AM - 10:30 PM',
      offerBanner: '8% OFF\non groceries & staples',
      highlights: ['Value Packs', 'Everyday Low Price', 'Express Billing'],
      accentColor: Color(0xFF2563EB),
      mapPosition: Offset(0.76, 0.28),
    ),
    StoreModel(
      id: 'reliance',
      name: 'Reliance Smart',
      distance: '2.5 km',
      rating: 4.2,
      reviewsCount: '6.1k reviews',
      discountText: '5% OFF',
      address: '88 Koramangala 4th Block, Bengaluru',
      hours: '8:30 AM - 10:00 PM',
      offerBanner: '5% OFF\n+ Instant 5% Cashback',
      highlights: ['Organic Fruits', 'Dairy & Bakery', 'Home Essentials'],
      accentColor: Color(0xFFEA580C),
      mapPosition: Offset(0.68, 0.68),
    ),
  ];

  static const List<String> productCategories = [
    'All',
    'Groceries',
    'Snacks',
    'Beverages',
  ];

  static const List<ProductDealModel> products = [
    ProductDealModel(
      id: 'amul_butter',
      name: 'Amul Butter',
      category: 'Groceries',
      price: 65,
      originalPrice: 70,
      discountPercent: 7,
      storeName: 'FreshMart Supermarket',
      badgeColor: Color(0xFFF59E0B),
      accentColor: Color(0xFFFEF3C7),
    ),
    ProductDealModel(
      id: 'aashirvaad_atta',
      name: 'Aashirvaad Atta',
      category: 'Groceries',
      price: 275,
      originalPrice: 300,
      discountPercent: 8,
      storeName: 'FreshMart Supermarket',
      badgeColor: Color(0xFFDC2626),
      accentColor: Color(0xFFFEE2E2),
    ),
    ProductDealModel(
      id: 'tata_salt',
      name: 'Tata Salt',
      category: 'Groceries',
      price: 27,
      originalPrice: 30,
      discountPercent: 10,
      storeName: 'DMart',
      badgeColor: Color(0xFFEA580C),
      accentColor: Color(0xFFFFEDD5),
    ),
    ProductDealModel(
      id: 'maggi_noodles',
      name: 'Maggi Noodles',
      category: 'Snacks',
      price: 14,
      originalPrice: 16,
      discountPercent: 12,
      storeName: 'Reliance Smart',
      badgeColor: Color(0xFFEAB308),
      accentColor: Color(0xFFFEF9C3),
    ),
    ProductDealModel(
      id: 'lays_classic',
      name: 'Lay\'s Classic Salted',
      category: 'Snacks',
      price: 18,
      originalPrice: 20,
      discountPercent: 10,
      storeName: 'DMart',
      badgeColor: Color(0xFF2563EB),
      accentColor: Color(0xFFDBEAFE),
    ),
    ProductDealModel(
      id: 'nescafe_classic',
      name: 'Nescafe Classic Jar',
      category: 'Beverages',
      price: 165,
      originalPrice: 185,
      discountPercent: 11,
      storeName: 'FreshMart Supermarket',
      badgeColor: Color(0xFF78350F),
      accentColor: Color(0xFFFEF3C7),
    ),
  ];
}
