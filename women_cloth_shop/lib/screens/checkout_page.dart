import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/messenger.dart';

import '../components/glass_bottom_nav_widget.dart';
import '../components/checkout/step_indicator.dart';
import '../components/checkout/shipping_address_form.dart';
import '../components/checkout/payment_method_section.dart';
import '../components/checkout/order_review_section.dart';
import '../components/checkout/price_breakdown.dart';
import '../models/cart_store.dart';
import '../models/order.dart';
import '../models/order_store.dart';
import '../screens/map_picker_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _provinceCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  final _scrollController = ScrollController();

  bool _isPlacing = false;

  /// Reused if saving is retried, so a retry can't create a second order.
  final String _orderId = DateTime.now().millisecondsSinceEpoch.toString();

  String _selectedPayment = '';
  int _currentStep = 1;

  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  @override
  void initState() {
    super.initState();

    _firstNameCtrl.addListener(_updateStep);
    _lastNameCtrl.addListener(_updateStep);
    _addressCtrl.addListener(_updateStep);
    _provinceCtrl.addListener(_updateStep);
    _phoneCtrl.addListener(_updateStep);
  }

  bool _isShippingComplete() {
    return _firstNameCtrl.text.trim().isNotEmpty &&
        _lastNameCtrl.text.trim().isNotEmpty &&
        _addressCtrl.text.trim().isNotEmpty &&
        _provinceCtrl.text.trim().isNotEmpty &&
        _phoneCtrl.text.trim().isNotEmpty;
  }

  void _updateStep() {
    setState(() {
      if (!_isShippingComplete()) {
        _currentStep = 1;
      } else if (_selectedPayment.isEmpty) {
        _currentStep = 2;
      } else {
        _currentStep = 3;
      }
    });
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _addressCtrl.dispose();
    _provinceCtrl.dispose();
    _phoneCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_isPlacing || !_formKey.currentState!.validate()) return;
    if (cart.isEmpty) {
      showAppMessage('Your bag is empty.');
      return;
    }

    final order = Order(
      id: _orderId,
      items: List.from(cart),
      totalPrice: cartTotal,
      date: DateTime.now(),
      status: OrderStatus.processing,
    );

    setState(() => _isPlacing = true);
    try {
      await saveOrder(order).timeout(const Duration(seconds: 20));
    } catch (e) {
      debugPrint('Placing the order failed: $e');
      showAppMessage(
        "Couldn't confirm your order. Check your connection and try again.",
      );
      if (mounted) setState(() => _isPlacing = false);
      return;
    }

    final orderTotal = order.totalPrice;
    clearCart(); // empty cart AFTER saving order

    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      '/order_confirmation',
      arguments: {
        'customer': _firstNameCtrl.text,
        'total': orderTotal,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // APP BAR (MATCH HOMEPAGE STYLE)
      appBar: AppBar(
        iconTheme: const IconThemeData(color: darkText),
        title: Text(
          'Checkout',
          style: GoogleFonts.inter(
            fontSize: AppText.title,
            fontWeight: FontWeight.w700,
            color: darkText,
          ),
        ),
      ),

      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StepIndicator(currentStep: _currentStep),
              const SizedBox(height: 24),
              ShippingAddressForm(
                firstNameCtrl: _firstNameCtrl,
                lastNameCtrl: _lastNameCtrl,
                addressCtrl: _addressCtrl,
                provinceCtrl: _provinceCtrl,
                phoneCtrl: _phoneCtrl,
                onPickLocation: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MapPickerPage(),
                    ),
                  );

                  if (result == null || result is! Map) return;

                  setState(() {
                    // street / detail address
                    _addressCtrl.text = result["address"] ?? "";

                    // city only
                    _provinceCtrl.text = result["city"] ?? "";

                    // optional: if you want separate field later
                    // country can be stored elsewhere or merged
                  });
                },
              ),
              const SizedBox(height: 28),
              PaymentMethodSection(
                selectedPayment: _selectedPayment,
                onPaymentChanged: (value) {
                  setState(() => _selectedPayment = value);
                  _updateStep();
                },
              ),
              const SizedBox(height: 28),
              OrderReviewSection(cartItems: cart),
              const SizedBox(height: 20),
              PriceBreakdown(
                subtotal: cartSubtotal,
                tax: cartTax,
                total: cartTotal,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isPlacing ? null : _placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                  ),
                  child: Text(
                    'PLACE ORDER',
                    style: GoogleFonts.inter(
                      fontSize: AppText.body,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'By placing your order, you agree to our\nTerms of Service and Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: AppText.caption,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),

      bottomNavigationBar: const GlassBottomNavWidget(),
    );
  }
}
