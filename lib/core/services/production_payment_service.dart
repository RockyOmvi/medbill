import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentResult {
  final bool success;
  final String? paymentId;
  final String? orderId;
  final String? subscriptionId;
  final String? error;

  PaymentResult({
    required this.success,
    this.paymentId,
    this.orderId,
    this.subscriptionId,
    this.error,
  });
}

class ProductionPaymentService {
  final String _razorpayKeyId = const String.fromEnvironment('RAZORPAY_KEY_ID', 
      defaultValue: 'rzp_test_demo_key');
  final String _razorpayKeySecret = const String.fromEnvironment('RAZORPAY_KEY_SECRET',
      defaultValue: 'demo_secret_key');

  // Callback for payment results
  Function(PaymentResult)? onPaymentResult;

  ProductionPaymentService();

  // Create Razorpay subscription plan
  Future<String?> createSubscriptionPlan({
    required String planId,
    required double amount,
    required String currency,
    required String interval,
    required int intervalCount,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.razorpay.com/v1/plans'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$_razorpayKeyId:$_razorpayKeySecret'))}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'period': interval, // monthly, yearly
          'interval': intervalCount, // 1 for every month
          'item': {
            'name': 'MedBill $planId Plan',
            'amount': (amount * 100).toInt(), // Amount in paise
            'currency': currency,
            'description': 'MedBill subscription plan',
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['id'];
      }
      return null;
    } catch (e) {
      debugPrint('Plan creation failed: $e');
      return null;
    }
  }

  // Create subscription with web-based payment
  Future<PaymentResult> createSubscription({
    required String userId,
    required String planId,
    required String userEmail,
    required String userPhone,
    required String userName,
    String? addons,
    int? totalCount,
  }) async {
    try {
      // Create order for web payment
      final order = await _createRazorpayOrder(
        amount: _getPlanAmount(planId),
        currency: 'INR',
        receipt: 'subscription_$userId',
      );

      if (order == null) {
        return PaymentResult(
          success: false,
          error: 'Failed to create payment order',
        );
      }

      // For now, redirect to web payment or show payment instructions
      await _showPaymentInstructions(order, userEmail, userPhone, userName);
      
      return PaymentResult(
        success: true,
        orderId: order['id'],
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        error: 'Subscription creation failed: $e',
      );
    }
  }

  // Create one-time payment
  Future<PaymentResult> createPayment({
    required String userId,
    required double amount,
    required String currency,
    required String description,
    required String userEmail,
    required String userPhone,
    required String userName,
  }) async {
    try {
      // Create order on Razorpay
      final order = await _createRazorpayOrder(
        amount: amount,
        currency: currency,
        receipt: 'payment_$userId',
      );

      if (order == null) {
        return PaymentResult(
          success: false,
          error: 'Failed to create payment order',
        );
      }

      // Show payment instructions or redirect to web payment
      await _showPaymentInstructions(order, userEmail, userPhone, userName);
      
      return PaymentResult(
        success: true,
        orderId: order['id'],
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        error: 'Payment creation failed: $e',
      );
    }
  }

  // Create Razorpay order
  Future<Map<String, dynamic>?> _createRazorpayOrder({
    required double amount,
    required String currency,
    required String receipt,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.razorpay.com/v1/orders'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$_razorpayKeyId:$_razorpayKeySecret'))}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'amount': (amount * 100).toInt(), // Amount in paise
          'currency': currency,
          'receipt': receipt,
          'payment_capture': 1,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('Order creation failed: $e');
      return null;
    }
  }

  // Show payment instructions (placeholder for web payment)
  Future<void> _showPaymentInstructions(
    Map<String, dynamic> order,
    String userEmail,
    String userPhone,
    String userName,
  ) async {
    // In a real implementation, this would:
    // 1. Open Razorpay checkout in a web view
    // 2. Or redirect to a payment page
    // 3. Or show UPI payment QR code
    
    debugPrint('Payment Order Created: ${order['id']}');
    debugPrint('Amount: ₹${order['amount'] / 100}');
    debugPrint('User: $userName ($userEmail, $userPhone)');
    
    // For demo, simulate successful payment after 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    
    onPaymentResult?.call(PaymentResult(
      success: true,
      paymentId: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      orderId: order['id'],
    ));
  }

  // Get plan amount based on plan ID
  double _getPlanAmount(String planId) {
    switch (planId) {
      case 'premium':
        return 999.0;
      case 'enterprise':
        return 2499.0;
      default:
        return 0.0;
    }
  }

  // Cancel subscription
  Future<bool> cancelSubscription(String subscriptionId) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.razorpay.com/v1/subscriptions/$subscriptionId/cancel'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$_razorpayKeyId:$_razorpayKeySecret'))}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'cancel_at_cycle_end': 0, // Cancel immediately
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Subscription cancellation failed: $e');
      return false;
    }
  }

  // Pause subscription
  Future<bool> pauseSubscription(String subscriptionId) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.razorpay.com/v1/subscriptions/$subscriptionId/pause'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$_razorpayKeyId:$_razorpayKeySecret'))}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'pause_at': 'now',
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Subscription pause failed: $e');
      return false;
    }
  }

  // Resume subscription
  Future<bool> resumeSubscription(String subscriptionId) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.razorpay.com/v1/subscriptions/$subscriptionId/resume'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$_razorpayKeyId:$_razorpayKeySecret'))}',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Subscription resume failed: $e');
      return false;
    }
  }

  void dispose() {
    // Cleanup if needed
  }
}

// Indian-specific payment methods
class IndianPaymentMethods {
  static const List<Map<String, dynamic>> methods = [
    {
      'id': 'upi',
      'name': 'UPI',
      'displayName': 'UPI (Google Pay, PhonePe, Paytm)',
      'icon': 'assets/icons/upi.png',
      'popular': true,
    },
    {
      'id': 'card',
      'name': 'Card',
      'displayName': 'Credit/Debit Card',
      'icon': 'assets/icons/card.png',
      'popular': true,
    },
    {
      'id': 'netbanking',
      'name': 'Net Banking',
      'displayName': 'Net Banking',
      'icon': 'assets/icons/netbanking.png',
      'popular': false,
    },
    {
      'id': 'wallet',
      'name': 'Wallet',
      'displayName': 'Paytm, PhonePe Wallet',
      'icon': 'assets/icons/wallet.png',
      'popular': false,
    },
  ];

  static Map<String, dynamic>? getMethodById(String id) {
    try {
      return methods.firstWhere((method) => method['id'] == id);
    } catch (e) {
      return null;
    }
  }
}

// Provider
final productionPaymentServiceProvider = Provider<ProductionPaymentService>((ref) {
  return ProductionPaymentService();
});
