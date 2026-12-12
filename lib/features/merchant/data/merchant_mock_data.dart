import 'package:flutter/material.dart';

class MerchantProduct {
  const MerchantProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.stock,
    required this.price,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String name;
  final String category;
  final int stock;
  final int price;
  final IconData icon;
  final Color accentColor;

  MerchantProduct copyWith({int? price, int? stock}) {
    return MerchantProduct(
      id: id,
      name: name,
      category: category,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      icon: icon,
      accentColor: accentColor,
    );
  }
}

class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.dateTime,
    required this.amount,
    required this.status,
    required this.address,
  });

  final String id;
  final String customerName;
  final String phone;
  final String dateTime;
  final int amount;
  final String status;
  final String address;

  DeliveryOrder copyWith({String? status}) {
    return DeliveryOrder(
      id: id,
      customerName: customerName,
      phone: phone,
      dateTime: dateTime,
      amount: amount,
      status: status ?? this.status,
      address: address,
    );
  }
}

class ReservationItem {
  const ReservationItem({
    required this.id,
    required this.customerName,
    required this.dateTime,
    required this.status,
  });

  final String id;
  final String customerName;
  final String dateTime;
  final String status;
}

class AdCampaignItem {
  const AdCampaignItem({
    required this.title,
    required this.offerLine,
    required this.status,
    required this.impressions,
    required this.clicks,
    required this.ctr,
    required this.gradientColors,
  });

  final String title;
  final String offerLine;
  final String status;
  final String impressions;
  final String clicks;
  final String ctr;
  final List<Color> gradientColors;
}

class LedgerTransaction {
  const LedgerTransaction({
    required this.title,
    required this.dateTime,
    required this.amountText,
    required this.isCredit,
  });

  final String title;
  final String dateTime;
  final String amountText;
  final bool isCredit;
}

abstract final class MerchantMockData {
  static const List<String> inventoryCategories = [
    'All',
    'Groceries',
    'Beverages',
    'Snacks',
  ];

  static const List<String> orderStatuses = [
    'Pending',
    'Out for Delivery',
    'Delivered',
  ];

  static const List<MerchantProduct> products = [
    MerchantProduct(
      id: 'm1',
      name: 'Amul Milk (500ml)',
      category: 'Beverages',
      stock: 120,
      price: 32,
      icon: Icons.local_drink_rounded,
      accentColor: Color(0xFF2563EB),
    ),
    MerchantProduct(
      id: 'm2',
      name: 'Bread (400g)',
      category: 'Groceries',
      stock: 80,
      price: 24,
      icon: Icons.bakery_dining_rounded,
      accentColor: Color(0xFFD97706),
    ),
    MerchantProduct(
      id: 'm3',
      name: 'Eggs (Pack of 6)',
      category: 'Groceries',
      stock: 50,
      price: 48,
      icon: Icons.egg_rounded,
      accentColor: Color(0xFFEA580C),
    ),
    MerchantProduct(
      id: 'm4',
      name: 'Maggi Noodles (70g)',
      category: 'Snacks',
      stock: 200,
      price: 14,
      icon: Icons.ramen_dining_rounded,
      accentColor: Color(0xFFEAB308),
    ),
    MerchantProduct(
      id: 'm5',
      name: 'Dettol Soap (125g)',
      category: 'Groceries',
      stock: 150,
      price: 36,
      icon: Icons.clean_hands_rounded,
      accentColor: Color(0xFF16A34A),
    ),
  ];

  static const List<DeliveryOrder> orders = [
    DeliveryOrder(
      id: '#D1001',
      customerName: 'Rohit Sharma',
      phone: '+91 98111 22334',
      dateTime: '12 Dec, 10:30 AM',
      amount: 450,
      status: 'Pending',
      address: '12 Indiranagar 2nd Stage, Bengaluru - 560038',
    ),
    DeliveryOrder(
      id: '#D1002',
      customerName: 'Priya Singh',
      phone: '+91 98765 12345',
      dateTime: '12 Dec, 11:15 AM',
      amount: 320,
      status: 'Out for Delivery',
      address: '45 Green Park, Bengaluru - 560076',
    ),
    DeliveryOrder(
      id: '#D1003',
      customerName: 'Amit Verma',
      phone: '+91 99001 44556',
      dateTime: '12 Dec, 12:00 PM',
      amount: 610,
      status: 'Delivered',
      address: '88 Koramangala 5th Block, Bengaluru - 560095',
    ),
  ];

  static const List<ReservationItem> reservations = [
    ReservationItem(
      id: '#R1001',
      customerName: 'Neha Gupta',
      dateTime: '12 Dec, 09:45 AM',
      status: 'Pending',
    ),
    ReservationItem(
      id: '#R1002',
      customerName: 'Suresh Kumar',
      dateTime: '22 Dec, 10:20 AM',
      status: 'Confirmed',
    ),
  ];

  static const List<AdCampaignItem> campaigns = [
    AdCampaignItem(
      title: 'Diwali Special',
      offerLine: 'Up to 70% OFF',
      status: 'Active',
      impressions: '1.2M',
      clicks: '48K',
      ctr: '4.0%',
      gradientColors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
    ),
    AdCampaignItem(
      title: 'Mega Sale',
      offerLine: 'Flat 50% OFF',
      status: 'Expired',
      impressions: '856K',
      clicks: '32K',
      ctr: '3.7%',
      gradientColors: [Color(0xFF0F172A), Color(0xFF334155)],
    ),
  ];

  static const List<LedgerTransaction> transactions = [
    LedgerTransaction(
      title: 'Sales Credit',
      dateTime: '12 Dec, 09:20 AM',
      amountText: '+₹8,420',
      isCredit: true,
    ),
    LedgerTransaction(
      title: 'Commission',
      dateTime: '12 Dec, 09:20 AM',
      amountText: '-₹42',
      isCredit: false,
    ),
    LedgerTransaction(
      title: 'Sales Credit',
      dateTime: '11 Dec, 08:15 PM',
      amountText: '+₹4,120',
      isCredit: true,
    ),
  ];
}
