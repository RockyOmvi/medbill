import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subscription_models.dart';

class PaymentResult {
  final bool success;
  final String? paymentId;
  final String? orderId;
  final String? error;

  PaymentResult({
    required this.success,
    this.paymentId,
    this.orderId,
    this.error,
  });
}

class MockPaymentService {
  MockPaymentService();

  // Mock payment processing - simulates UPI/Card payments
  Future<PaymentResult> createPayment({
    required String userId,
    required double amount,
    required String currency,
    required String description,
    required PaymentMethod paymentMethod,
    String? userEmail,
    String? userPhone,
  }) async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));
      
      // Generate mock order ID
      final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';
      
      // Simulate payment success (90% success rate for demo)
      final random = Random();
      final isSuccess = random.nextDouble() > 0.1; // 90% success rate
      
      if (isSuccess) {
        final paymentId = 'pay_${DateTime.now().millisecondsSinceEpoch}';
        
        // Show payment success dialog
        _showPaymentDialog(
          title: 'Payment Successful!',
          message: 'Your subscription has been activated.\nPayment ID: $paymentId',
          isSuccess: true,
        );
        
        return PaymentResult(
          success: true,
          paymentId: paymentId,
          orderId: orderId,
        );
      } else {
        // Show payment failure dialog
        _showPaymentDialog(
          title: 'Payment Failed',
          message: 'Payment could not be processed. Please try again.',
          isSuccess: false,
        );
        
        return PaymentResult(
          success: false,
          orderId: orderId,
          error: 'Payment failed - Please try again',
        );
      }
    } catch (e) {
      return PaymentResult(
        success: false, 
        error: 'Payment service error: $e'
      );
    }
  }

  // Create recurring subscription
  Future<PaymentResult> createSubscription({
    required String userId,
    required double amount,
    required String currency,
    required String planId,
    required PaymentMethod paymentMethod,
    String? userEmail,
    String? userPhone,
  }) async {
    // For demo, handle as one-time payment
    return await createPayment(
      userId: userId,
      amount: amount,
      currency: currency,
      description: 'MedBill $planId Subscription',
      paymentMethod: paymentMethod,
      userEmail: userEmail,
      userPhone: userPhone,
    );
  }

  // Cancel subscription
  Future<bool> cancelSubscription(String subscriptionId) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      return true;
    } catch (e) {
      debugPrint('Subscription cancellation failed: $e');
      return false;
    }
  }

  void _showPaymentDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    // This would normally show a dialog in the UI context
    // For now, just print to console
    debugPrint('=== PAYMENT DIALOG ===');
    debugPrint('Title: $title');
    debugPrint('Message: $message');
    debugPrint('Success: $isSuccess');
    debugPrint('=====================');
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
final paymentServiceProvider = Provider<MockPaymentService>((ref) {
  return MockPaymentService();
});
