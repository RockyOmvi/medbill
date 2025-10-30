import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/subscription_models.dart';

class SubscriptionTierCard extends StatelessWidget {
  final SubscriptionTier tier;
  final bool isSelected;
  final VoidCallback onTap;
  final String? currentTierId;

  const SubscriptionTierCard({
    super.key,
    required this.tier,
    required this.isSelected,
    required this.onTap,
    this.currentTierId,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = currentTierId == tier.id;
    final isPopular = tier.isPopular;

    return Stack(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: _getCardGradient(),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected 
                  ? AppTheme.primaryBlue
                  : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _getCardGradient().colors.first.withValues(alpha: 0.2),
                blurRadius: isSelected ? 20 : 10,
                offset: Offset(0, isSelected ? 10 : 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tier.displayName,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _getTextColor(),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tier.description,
                              style: TextStyle(
                                fontSize: 14,
                                color: _getTextColor().withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.check_circle,
                              color: _getTextColor(),
                              size: 24,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          tier.price == 0 ? 'Free' : '₹${tier.price.toInt()}',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: _getTextColor(),
                            height: 1,
                          ),
                        ),
                        if (tier.price > 0) ...[
                          const SizedBox(width: 4),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              '/month',
                              style: TextStyle(
                                fontSize: 16,
                                color: _getTextColor().withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Features
                    ...tier.highlights.map((highlight) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.check,
                              color: _getTextColor(),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              highlight,
                              style: TextStyle(
                                fontSize: 14,
                                color: _getTextColor().withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),

                    if (isCurrent) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Current Plan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getTextColor(),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        // Popular badge
        if (isPopular)
          Positioned(
            top: -5,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                gradient: AppTheme.warningGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.warningColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Text(
                'POPULAR',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Gradient _getCardGradient() {
    if (tier.id == 'free') {
      return const LinearGradient(
        colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (tier.id == 'premium') {
      return AppTheme.successGradient;
    } else {
      return AppTheme.primaryGradient;
    }
  }

  Color _getTextColor() {
    return tier.id == 'free' ? Colors.black87 : Colors.white;
  }
}
