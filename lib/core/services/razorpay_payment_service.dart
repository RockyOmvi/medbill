import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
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

class RazorpayPaymentService {
  late Razorpay _razorpay;
  final String _razorpayKeyId = const String.fromEnvironment('RAZORPAY_KEY_ID', 
      defaultValue: 'rzp_test_your_key_id');
  final String _razorpayKeySecret = const String.fromEnvironment('RAZORPAY_KEY_SECRET',
      defaultValue: 'your_secret_key');

  // Callback for payment results
  Function(PaymentResult)? onPaymentResult;

  RazorpayPaymentService() {
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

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

  // Create subscription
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
      // First create the subscription on Razorpay
      final response = await http.post(
        Uri.parse('https://api.razorpay.com/v1/subscriptions'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$_razorpayKeyId:$_razorpayKeySecret'))}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'plan_id': planId,
          'customer_notify': 1,
          'total_count': totalCount ?? 12, // 12 months
          'addons': addons != null ? [addons] : [],
          'notes': {
            'user_id': userId,
            'app': 'MedBill',
          },
        }),
      );

      if (response.statusCode == 200) {
        final subscriptionData = jsonDecode(response.body);
        final subscriptionId = subscriptionData['id'];
        
        // Now initiate payment
        var options = {
          'key': _razorpayKeyId,
          'subscription_id': subscriptionId,
          'name': 'MedBill',
          'description': 'MedBill Subscription',
          'prefill': {
            'contact': userPhone,
            'email': userEmail,
            'name': userName,
          },
          'theme': {
            'color': '#667eea',
          },
          'modal': {
            'ondismiss': () {
              onPaymentResult?.call(PaymentResult(
                success: false,
                error: 'Payment cancelled by user',
              ));
            },
          },
        };

        _razorpay.open(options);
        
        return PaymentResult(
          success: true,
          subscriptionId: subscriptionId,
        );
      } else {
        return PaymentResult(
          success: false,
          error: 'Failed to create subscription: ${response.body}',
        );
      }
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

      // Configure payment options
      var options = {
        'key': _razorpayKeyId,
        'amount': (amount * 100).toInt(), // Amount in paise
        'name': 'MedBill',
        'description': description,
        'order_id': order['id'],
        'prefill': {
          'contact': userPhone,
          'email': userEmail,
          'name': userName,
        },
        'theme': {
          'color': '#667eea',
        },
        'method': {
          'upi': true,
          'card': true,
          'netbanking': true,
          'wallet': true,
        },
        'modal': {
          'ondismiss': () {
            onPaymentResult?.call(PaymentResult(
              success: false,
              error: 'Payment cancelled by user',
            ));
          },
        },
      };

      _razorpay.open(options);
      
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

  // Payment success callback
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint('Payment Success: ${response.paymentId}');
    onPaymentResult?.call(PaymentResult(
      success: true,
      paymentId: response.paymentId,
      orderId: response.orderId,
      // subscriptionId may not be available in all payment responses
    ));
  }

  // Payment error callback
  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint('Payment Error: ${response.code} - ${response.message}');
    onPaymentResult?.call(PaymentResult(
      success: false,
      error: '${response.message} (Code: ${response.code})',
    ));
  }

  // External wallet callback
  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
    // Handle external wallet payment
    // Usually redirect to wallet app
  }

  void dispose() {
    _razorpay.clear();
  }
}

// Provider
final razorpayPaymentServiceProvider = Provider<RazorpayPaymentService>((ref) {
  return RazorpayPaymentService();
});
