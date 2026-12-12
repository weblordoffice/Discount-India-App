import 'package:get/get.dart';

import '../../../core/utils/custom_snackbar.dart';
import '../data/customer_mock_data.dart';

class FamilyMemberModel {
  const FamilyMemberModel({
    required this.name,
    required this.phone,
    this.status = 'Active',
  });

  final String name;
  final String phone;
  final String status;
}

class ReminderModel {
  const ReminderModel({
    required this.id,
    required this.productName,
    required this.threshold,
    required this.dateText,
    required this.isActive,
  });

  final String id;
  final String productName;
  final int threshold;
  final String dateText;
  final bool isActive;

  ReminderModel copyWith({bool? isActive}) {
    return ReminderModel(
      id: id,
      productName: productName,
      threshold: threshold,
      dateText: dateText,
      isActive: isActive ?? this.isActive,
    );
  }
}

class BillHistoryItem {
  const BillHistoryItem({
    required this.storeName,
    required this.amount,
    required this.date,
    required this.status,
    required this.billNo,
    required this.itemsCount,
  });

  final String storeName;
  final int amount;
  final String date;
  final String status;
  final String billNo;
  final int itemsCount;
}

class CustomerMainController extends GetxController {
  final RxInt currentTabIndex = 0.obs;
  final RxString selectedCity = 'Bengaluru'.obs;
  final RxString storeQuery = ''.obs;
  final RxSet<String> wishlistStoreIds = <String>{}.obs;
  final RxInt cartCount = 0.obs;

  // Wallet & Family state (Screens 21-30)
  final RxInt walletBalance = 2750.obs;
  final RxInt familyBalance = 1250.obs;
  final RxInt totalSavings = 145.obs;
  final RxString selectedUpiApp = 'Google Pay'.obs;
  final RxString selectedBank = 'HDFC Bank ****4321'.obs;
  final RxString billFilter = 'All'.obs;
  final RxString reminderFilter = 'All'.obs;
  final RxString notificationFilter = 'All'.obs;

  final RxList<ReminderModel> reminders = <ReminderModel>[
    const ReminderModel(
      id: 'rem1',
      productName: 'Milk (500ml)',
      threshold: 2,
      dateText: 'Set: 10 Dec 2026',
      isActive: true,
    ),
    const ReminderModel(
      id: 'rem2',
      productName: 'Bread',
      threshold: 1,
      dateText: 'Set: 12 Dec 2026',
      isActive: true,
    ),
    const ReminderModel(
      id: 'rem3',
      productName: 'Eggs (Pack)',
      threshold: 2,
      dateText: 'Set: 15 Dec 2026',
      isActive: false,
    ),
  ].obs;

  List<ReminderModel> get filteredReminders {
    if (reminderFilter.value == 'Active') {
      return reminders.where((r) => r.isActive).toList();
    }
    if (reminderFilter.value == 'Paused') {
      return reminders.where((r) => !r.isActive).toList();
    }
    return reminders;
  }

  void toggleReminder(String id, bool value) {
    final idx = reminders.indexWhere((r) => r.id == id);
    if (idx != -1) {
      reminders[idx] = reminders[idx].copyWith(isActive: value);
    }
  }

  void addReminder(String productName, int threshold) {
    reminders.insert(
      0,
      ReminderModel(
        id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
        productName: productName,
        threshold: threshold,
        dateText: 'Set: Today',
        isActive: true,
      ),
    );
    CustomSnackbar.success(
      'Reminder saved for $productName (threshold $threshold).',
      title: 'Reminder Saved',
    );
  }

  final RxList<FamilyMemberModel> familyMembers = <FamilyMemberModel>[
    const FamilyMemberModel(name: 'Rahul Kumar', phone: '+91 98765 43210'),
    const FamilyMemberModel(name: 'Priya Sharma', phone: '+91 87654 32109'),
  ].obs;

  final List<BillHistoryItem> bills = const [
    BillHistoryItem(
      storeName: 'FreshMart Supermarket',
      amount: 752,
      date: '12 Dec 2026',
      status: 'Paid',
      billNo: '#FM20261212345',
      itemsCount: 3,
    ),
    BillHistoryItem(
      storeName: 'BigBasket',
      amount: 480,
      date: '10 Dec 2026',
      status: 'Paid',
      billNo: '#BB20261210112',
      itemsCount: 4,
    ),
    BillHistoryItem(
      storeName: 'Reliance Smart',
      amount: 1245,
      date: '08 Dec 2026',
      status: 'Paid',
      billNo: '#RS20261208450',
      itemsCount: 7,
    ),
    BillHistoryItem(
      storeName: 'DMart',
      amount: 670,
      date: '05 Dec 2026',
      status: 'Paid',
      billNo: '#DM20261205310',
      itemsCount: 5,
    ),
    BillHistoryItem(
      storeName: 'Amazon',
      amount: 999,
      date: '02 Dec 2026',
      status: 'Pending',
      billNo: '#AZ20261202999',
      itemsCount: 2,
    ),
  ];

  List<BillHistoryItem> get filteredBills {
    if (billFilter.value == 'All') return bills;
    if (billFilter.value == 'Completed') {
      return bills.where((b) => b.status == 'Paid').toList();
    }
    return bills.where((b) => b.status == 'Pending').toList();
  }

  List<StoreModel> get filteredStores {
    final q = storeQuery.value.trim().toLowerCase();
    if (q.isEmpty) return CustomerMockData.stores;
    return CustomerMockData.stores
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q),
        )
        .toList();
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  void toggleWishlist(String storeId, String storeName) {
    if (wishlistStoreIds.contains(storeId)) {
      wishlistStoreIds.remove(storeId);
      CustomSnackbar.info('$storeName removed from wishlist.');
    } else {
      wishlistStoreIds.add(storeId);
      CustomSnackbar.success('$storeName added to wishlist!');
    }
  }

  void addProductToBag(ProductDealModel product) {
    cartCount.value++;
    totalSavings.value += (product.originalPrice - product.price);
    CustomSnackbar.success(
      '${product.name} added • Saved ₹${product.originalPrice - product.price}!',
      title: 'Added to Bag',
    );
  }

  void addMoney(int amount) {
    walletBalance.value += amount;
    CustomSnackbar.success(
      '₹$amount added to your wallet!',
      title: 'Money Added',
    );
  }

  void withdrawFromWallet(int amount) {
    if (amount <= 0 || amount > walletBalance.value) {
      CustomSnackbar.error(
        'Enter an amount up to ₹${walletBalance.value}.',
        title: 'Invalid Amount',
      );
      return;
    }
    walletBalance.value -= amount;
    CustomSnackbar.success(
      '₹$amount withdrawal initiated to ${selectedBank.value}.',
      title: 'Withdrawal Initiated',
    );
  }

  void addFamilyMember(String name, String phone) {
    familyMembers.add(FamilyMemberModel(name: name, phone: phone));
    CustomSnackbar.success(
      'Invitation sent to $name ($phone).',
      title: 'Invitation Sent',
    );
  }

  void transferToFamily(int amount) {
    if (amount <= 0 || amount > walletBalance.value) {
      CustomSnackbar.error(
        'Enter an amount up to ₹${walletBalance.value}.',
        title: 'Insufficient Balance',
      );
      return;
    }
    walletBalance.value -= amount;
    familyBalance.value += amount;
    CustomSnackbar.success(
      '₹$amount transferred to Family Wallet!',
      title: 'Transfer Complete',
    );
  }
}
