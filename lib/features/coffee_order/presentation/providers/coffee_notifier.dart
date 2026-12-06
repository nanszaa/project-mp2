import 'package:coffee_shop/features/coffee_order/application/helpers/user_info.dart';
import 'package:coffee_shop/features/coffee_order/application/services/order_service.dart';
import 'package:coffee_shop/features/coffee_order/application/services/voucher_service.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/voucher.dart';
import 'package:flutter/material.dart';
import 'package:coffee_shop/features/coffee_order/application/services/coffee_service.dart';
import 'package:coffee_shop/features/coffee_order/application/services/table_number_service.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/coffee_item.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/order.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/payment.dart';
import 'package:coffee_shop/features/coffee_order/domain/entities/table_number.dart';
import 'package:coffee_shop/features/coffee_order/application/services/register_service.dart';

class CoffeeNotifier extends ChangeNotifier {
  // INIT VARIABLE
  bool isLoading = false;
  String? errorMessage;
  bool isSuccess = false;

  String? token;
  String? userId;
  String? username;
  String? member;

  // State variable
  List<CoffeeItem> menuList = [];
  List<Voucher> vouchers = [];
  List<CoffeeItem> cart = [];

  TableNumber? activeTable;
  Order? currentOrder;
  Payment? currentPayment;
  Voucher? selectedVoucher;

  final List<String> paymentMethods = const [
    'GoPay',
    'DANA',
    'Bank Transfer',
    'QRIS',
    'Tunai di Kasir',
  ];

  String? selectedPaymentMethod = 'GoPay';

  // Helper untuk mendapatkan nomor meja aktif di UI
  String get tableNumber => activeTable?.tableNumber ?? '';
  double get totalPrice => cart.fold(0, (sum, item) => sum + item.price);

  bool get isMember {
    final String? m = member;
    if (m == null) return false;
    final normalized = m.trim().toLowerCase();
    return normalized.isNotEmpty && normalized != 'false';
  }

  List<Voucher> get availableVouchers {
    return vouchers.where((v) {
      if (!v.isActive) return false;
      if (v.memberOnly && !isMember) return false;
      return true;
    }).toList();
  }

  // Potongan harga dari voucher terpilih (tidak melebihi totalPrice)
  double get voucherDiscount {
    if (selectedVoucher == null || !isMember) return 0;
    final double percent = selectedVoucher!.value.clamp(0, 100);
    return (totalPrice * percent) / 100;
  }

  // Total akhir setelah potongan voucher
  double get finalPrice {
    final double result = totalPrice - voucherDiscount;
    return result < 0 ? 0 : result;
  }

  void selectVoucher(Voucher? voucher) {
    selectedVoucher = voucher;
    notifyListeners();
  }

  void selectPaymentMethod(String? method) {
    if (method != null && !paymentMethods.contains(method)) return;
    selectedPaymentMethod = method;
    notifyListeners();
  }

  Future<void> loadSession({
    String? initialToken,
    String? initialUserId,
    String? initialUsername,
    String? initialMember,
  }) async {
    // Isi awal jika diteruskan dari route/main
    if (initialToken != null) token = initialToken;
    if (initialUserId != null) userId = initialUserId;
    if (initialUsername != null) username = initialUsername;
    if (initialMember != null) member = initialMember;

    try {
      token = await UserInfo().getToken() ?? token;
      userId = await UserInfo().getUserID() ?? userId;
      username = await UserInfo().getUsername() ?? username;
      member = await UserInfo().getMember() ?? member;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  // load menu
  Future<void> loadMenu() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      menuList = await CoffeeService().getCoffee();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // load voucher
  Future<void> loadVouchers() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      vouchers = await VoucherService().getVouchers();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Kelola Cart
  void addToCart(CoffeeItem item) {
    cart.add(item);
    notifyListeners();
  }

  void removeFromCart(CoffeeItem item) {
    cart.remove(item);
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  // Scan / Ambil Data Meja
  Future<void> scanTable(String? rawScanValue) async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    if (rawScanValue == null || rawScanValue.trim().isEmpty) {
      isLoading = false;
      errorMessage = 'QR code tidak sesuai.';
      notifyListeners();
      return;
    }

    try {
      final String tableId = _extractTableId(rawScanValue.trim());
      activeTable = await TableNumberService().getTableById(tableId);
    } catch (e) {
      errorMessage = 'Format QR meja tidak valid.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _extractTableId(String rawValue) {
    final uri = Uri.tryParse(rawValue);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.last;
    }
    return rawValue;
  }

  // Checkout Pesanan
  Future<bool> checkout({String notes = ''}) async {
    final String userId = await UserInfo().getUserID() ?? '';

    // Validasi user
    if (userId.isEmpty) {
      errorMessage = 'Silahkan login terlebih dahulu';
      notifyListeners();
      return false;
    }
    // Validasi Keranjang
    if (cart.isEmpty) {
      errorMessage = 'Keranjang belanja masih kosong.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final double payableAmount = finalPrice;

      final Order order = Order(
        userId: userId,
        tableId: activeTable?.id,
        items: List.from(cart),
        totalPrice: payableAmount,
        orderStatus: 'Pending',
        notes: notes,
        metode: selectedPaymentMethod ?? '-',
        timestamp: DateTime.now(),
      );

      final Order createdOrder = await OrderService().create(order);

      debugPrint('=== [CHECKOUT DEBUG] ===');
      debugPrint('Dikirim (toMap): ${order.toMap()}');
      debugPrint('Respons createdOrder.id: ${createdOrder.id}');
      debugPrint(
        'Respons createdOrder.items count: ${createdOrder.items.length}',
      );
      debugPrint('Respons createdOrder.toMap(): ${createdOrder.toMap()}');

      currentOrder = Order(
        id: (createdOrder.id != null && createdOrder.id!.isNotEmpty)
            ? createdOrder.id
            : null, // jangan di-fallback ke '214'
        userId: createdOrder.userId.isNotEmpty
            ? createdOrder.userId
            : order.userId,
        tableId: createdOrder.tableId ?? order.tableId,
        items: createdOrder.items.isNotEmpty ? createdOrder.items : order.items,
        totalPrice: createdOrder.totalPrice > 0
            ? createdOrder.totalPrice
            : order.totalPrice,
        orderStatus: createdOrder.orderStatus.isNotEmpty
            ? createdOrder.orderStatus
            : order.orderStatus,
        notes: createdOrder.notes.isNotEmpty ? createdOrder.notes : order.notes,
        metode: createdOrder.metode.isNotEmpty
            ? createdOrder.metode
            : order.metode,
        timestamp: createdOrder.timestamp,
      );

      debugPrint(
        'currentOrder tersimpan -> id: ${currentOrder?.id}, total: ${currentOrder?.totalPrice}, items: ${currentOrder?.items.map((e) => e.name).toList()}',
      );
      debugPrint('========================');

      // Bersihkan keranjang saat order sudah tercatat
      cart.clear();

      selectedVoucher = null;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final result = await RegisterService().registerUser(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );

      // Jika result tidak null, berarti API sukses mengembalikan data
      if (result != null) {
        return true;
      }
      return false;
    } catch (e) {
      print('Notifier Register Error: $e');
      return false;
    }
  }
}
