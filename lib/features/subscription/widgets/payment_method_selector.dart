import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/subscription_models.dart';
import '../../../core/services/payment_service.dart';

class PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod selectedMethod;
  final Function(PaymentMethod) onMethodSelected;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: IndianPaymentMethods.methods.map((method) {
        final paymentMethod = PaymentMethod.values.firstWhere(
          (pm) => pm.name == method['id'],
        );
        final isSelected = selectedMethod == paymentMethod;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.1) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ] : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onMethodSelected(paymentMethod),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Payment method icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _getMethodColor(method['id']).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getMethodIcon(method['id']),
                          color: _getMethodColor(method['id']),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Method details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  method['displayName'],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? AppTheme.primaryBlue : Colors.black87,
                                  ),
                                ),
                                if (method['popular']) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Popular',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getMethodDescription(method['id']),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Selection indicator
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade400,
                            width: 2,
                          ),
                          color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  IconData _getMethodIcon(String methodId) {
    switch (methodId) {
      case 'upi':
        return Icons.account_balance_wallet;
      case 'card':
        return Icons.credit_card;
      case 'netbanking':
        return Icons.account_balance;
      case 'wallet':
        return Icons.wallet;
      default:
        return Icons.payment;
    }
  }

  Color _getMethodColor(String methodId) {
    switch (methodId) {
      case 'upi':
        return const Color(0xFF00C851); // Green for UPI
      case 'card':
        return const Color(0xFF1976D2); // Blue for cards
      case 'netbanking':
        return const Color(0xFFFF6F00); // Orange for net banking
      case 'wallet':
        return const Color(0xFF9C27B0); // Purple for wallets
      default:
        return AppTheme.primaryBlue;
    }
  }

  String _getMethodDescription(String methodId) {
    switch (methodId) {
      case 'upi':
        return 'Instant payment via UPI apps';
      case 'card':
        return 'Visa, Mastercard, RuPay accepted';
      case 'netbanking':
        return 'All major banks supported';
      case 'wallet':
        return 'Digital wallet payments';
      default:
        return 'Secure payment method';
    }
  }
}
