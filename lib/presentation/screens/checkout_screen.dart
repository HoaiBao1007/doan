// File: lib/presentation/screens/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/cart_provider.dart';
import '../../data/models/address.dart';
import '../../data/models/create_order_request.dart';
import 'package:intl/intl.dart';
import 'order_success_screen.dart'; // IMPORT OrderSuccessScreen

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _shippingAddressLine1Ctrl = TextEditingController(text: "123 Đường ABC");
  final _shippingAddressLine2Ctrl = TextEditingController(text: "Phường XYZ");
  final _shippingCityCtrl = TextEditingController(text: "Thành phố HCM");
  final _shippingPostalCodeCtrl = TextEditingController(text: "700000");
  final _shippingCountryCtrl = TextEditingController(text: "VN");

  bool _useSameAsShipping = true;
  final _billingAddressLine1Ctrl = TextEditingController(text: "456 Đường DEF");
  final _billingAddressLine2Ctrl = TextEditingController();
  final _billingCityCtrl = TextEditingController(text: "Thành phố Hà Nội");
  final _billingPostalCodeCtrl = TextEditingController(text: "100000");
  final _billingCountryCtrl = TextEditingController(text: "VN");

  String _selectedPaymentMethod = 'COD';

  @override
  void dispose() {
    // ... (dispose controllers)
    _shippingAddressLine1Ctrl.dispose();
    _shippingAddressLine2Ctrl.dispose();
    _shippingCityCtrl.dispose();
    _shippingPostalCodeCtrl.dispose();
    _shippingCountryCtrl.dispose();
    _billingAddressLine1Ctrl.dispose();
    _billingAddressLine2Ctrl.dispose();
    _billingCityCtrl.dispose();
    _billingPostalCodeCtrl.dispose();
    _billingCountryCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    final authProvider = context.read<AuthProvider>();
    final orderProvider = context.read<OrderProvider>();
    final cartProvider = context.read<CartProvider>();

    if (authProvider.authToken == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để đặt hàng.'), backgroundColor: Colors.red),
      );
      return;
    }

    if (cartProvider.currentCart == null || cartProvider.currentCart!.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Giỏ hàng của bạn đang trống. Không thể đặt hàng.'), backgroundColor: Colors.orange),
      );
      return;
    }

    final shippingAddress = Address(
      addressLine1: _shippingAddressLine1Ctrl.text,
      addressLine2: _shippingAddressLine2Ctrl.text.isEmpty ? null : _shippingAddressLine2Ctrl.text,
      city: _shippingCityCtrl.text,
      postalCode: _shippingPostalCodeCtrl.text,
      country: _shippingCountryCtrl.text,
    );

    final billingAddress = _useSameAsShipping
        ? shippingAddress
        : Address(
      addressLine1: _billingAddressLine1Ctrl.text,
      addressLine2: _billingAddressLine2Ctrl.text.isEmpty ? null : _billingAddressLine2Ctrl.text,
      city: _billingCityCtrl.text,
      postalCode: _billingPostalCodeCtrl.text,
      country: _billingCountryCtrl.text,
    );

    final orderRequest = CreateOrderRequest(
      shippingAddress: shippingAddress,
      billingAddress: billingAddress,
      paymentMethod: _selectedPaymentMethod,
    );

    // Gọi hàm tạo đơn hàng từ OrderProvider
    final createdOrder = await orderProvider.createOrder(
      token: authProvider.authToken!,
      request: orderRequest,
    );

    if (mounted) {
      if (createdOrder != null) {
        // Xóa giỏ hàng sau khi đặt hàng thành công
        // API tạo đơn hàng của bạn có thể đã tự động xóa giỏ hàng trên server.
        await cartProvider.clearMyCart(authProvider.authToken!, calledAfterOrderCreation: true);

        // Điều hướng đến màn hình OrderSuccessScreen
        Navigator.of(context).pushReplacement( // pushReplacement để không quay lại checkout
          MaterialPageRoute(builder: (_) => OrderSuccessScreen(createdOrder: createdOrder)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(orderProvider.orderCreateErrorMessage ?? 'Đặt hàng thất bại. Vui lòng thử lại.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildAddressFormField(String label, TextEditingController controller, {bool isOptional = false, TextInputType keyboardType = TextInputType.text}) {
    // ... (giữ nguyên)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        keyboardType: keyboardType,
        validator: (value) {
          if (!isOptional && (value == null || value.isEmpty)) {
            return 'Vui lòng nhập $label';
          }
          if (label.toLowerCase().contains("postal code") || label.toLowerCase().contains("mã bưu điện")) {
            if (value != null && value.isNotEmpty && !RegExp(r'^[0-9]+$').hasMatch(value)) {
              return 'Mã bưu điện chỉ chứa số';
            }
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ... (giữ nguyên phần build UI của CheckoutScreen)
    final orderCreateStatus = context.watch<OrderProvider>().orderCreateStatus;
    final cart = context.watch<CartProvider>().currentCart;

    double cartTotalAmount = 0;
    if (cart != null && cart.items.isNotEmpty) {
      cartTotalAmount = cart.items.fold(0.0, (sum, item) {
        final itemPriceForCalc = item.currentPrice ?? item.priceAtAddition ?? 0.0;
        return sum + (item.lineItemTotal ?? (itemPriceForCalc * item.quantity));
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Hoàn Tất Đơn Hàng')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Địa Chỉ Giao Hàng', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _buildAddressFormField('Địa chỉ (Số nhà, đường)', _shippingAddressLine1Ctrl),
                _buildAddressFormField('Địa chỉ phụ (Tòa nhà, tầng - tùy chọn)', _shippingAddressLine2Ctrl, isOptional: true),
                _buildAddressFormField('Thành phố/Tỉnh', _shippingCityCtrl),
                _buildAddressFormField('Mã bưu điện', _shippingPostalCodeCtrl, keyboardType: TextInputType.number),
                _buildAddressFormField('Quốc gia (VD: VN)', _shippingCountryCtrl),
                const SizedBox(height: 20),

                CheckboxListTile(
                  title: const Text("Địa chỉ thanh toán giống địa chỉ giao hàng"),
                  value: _useSameAsShipping,
                  onChanged: (bool? value) {
                    setState(() { _useSameAsShipping = value ?? true; });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 10),

                if (!_useSameAsShipping) ...[
                  Text('Địa Chỉ Thanh Toán', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildAddressFormField('Địa chỉ (Số nhà, đường)', _billingAddressLine1Ctrl),
                  _buildAddressFormField('Địa chỉ phụ (Tùy chọn)', _billingAddressLine2Ctrl, isOptional: true),
                  _buildAddressFormField('Thành phố/Tỉnh', _billingCityCtrl),
                  _buildAddressFormField('Mã bưu điện', _billingPostalCodeCtrl, keyboardType: TextInputType.number),
                  _buildAddressFormField('Quốc gia (VD: VN)', _billingCountryCtrl),
                  const SizedBox(height: 20),
                ],

                Text('Phương Thức Thanh Toán', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  value: _selectedPaymentMethod,
                  items: const [
                    DropdownMenuItem(value: 'COD', child: Text('Thanh toán khi nhận hàng (COD)')),
                    DropdownMenuItem(value: 'BANK_TRANSFER', child: Text('Chuyển khoản ngân hàng')),
                  ],
                  onChanged: (value) {
                    setState(() { _selectedPaymentMethod = value ?? 'COD'; });
                  },
                  validator: (value) => value == null ? 'Vui lòng chọn phương thức' : null,
                ),
                const SizedBox(height: 24),

                if (cartTotalAmount > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tổng tiền thanh toán:', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Text(
                          NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(cartTotalAmount),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                        ),
                      ],
                    ),
                  ),

                if (orderCreateStatus == OrderCreateStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Xác Nhận Đặt Hàng'),
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                      ),
                      onPressed: (cart == null || cart.items.isEmpty) ? null : _submitOrder,
                    ),
                  ),
                const SizedBox(height: 16),
                if (orderCreateStatus == OrderCreateStatus.error)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      context.read<OrderProvider>().orderCreateErrorMessage ?? 'Đã có lỗi xảy ra khi đặt hàng.',
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
