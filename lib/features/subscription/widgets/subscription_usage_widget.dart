import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/models/subscription_models.dart';
import '../../../core/services/subscription_service.dart';

class SubscriptionUsageWidget extends ConsumerWidget {
  final String userId;
  final bool showUpgradePrompt;

  const SubscriptionUsageWidget({
    super.key,
    required this.userId,
    this.showUpgradePrompt = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionAsync = ref.watch(currentSubscriptionProvider(userId));

    return subscriptionAsync.when(
      data: (subscription) => _buildUsageCard(context, subscription),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildUsageCard(BuildContext context, UserSubscription subscription) {
    final tier = SubscriptionTiers.getTierById(subscription.tierId);
    final usage = subscription.currentUsage ?? {};

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tier.displayName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  if (tier.price > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      '₹${tier.price}/month',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
              if (subscription.tierId == 'free' && showUpgradePrompt)
                TextButton(
                  onPressed: () => _showUpgradeDialog(context),
                  child: const Text('Upgrade'),
                ),
            ],
          ),

          const SizedBox(height: 20),

          // Usage indicators
          ...tier.limits.entries.where((entry) => entry.value > 0).map((entry) {
            final limitType = entry.key;
            final limit = entry.value;
            final used = usage[limitType] ?? 0;
            final percentage = (used / limit).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildUsageIndicator(
                _getLimitDisplayName(limitType),
                used,
                limit,
                percentage,
              ),
            );
          }),

          // Unlimited features
          if (tier.limits.values.any((limit) => limit == -1)) ...[
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.all_inclusive,
                  color: Colors.green[600],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Unlimited usage available',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUsageIndicator(String label, int used, int limit, double percentage) {
    final isNearLimit = percentage > 0.8;
    final color = isNearLimit ? Colors.orange : AppTheme.primaryBlue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            Text(
              '$used / $limit',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
        if (isNearLimit) ...[
          const SizedBox(height: 4),
          Text(
            'Approaching limit - Consider upgrading',
            style: TextStyle(
              fontSize: 11,
              color: Colors.orange[700],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  String _getLimitDisplayName(String limitType) {
    switch (limitType) {
      case 'medicines':
        return 'Medicines';
      case 'bills_per_month':
        return 'Bills this month';
      case 'users':
        return 'User accounts';
      case 'ai_scans':
        return 'AI scans this month';
      case 'stores':
        return 'Store locations';
      default:
        return limitType;
    }
  }

  void _showUpgradeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Upgrade Your Plan'),
        content: const Text(
          'Unlock unlimited features and boost your pharmacy management with our premium plans.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to subscription plans
              // Navigator.push(context, MaterialPageRoute(
              //   builder: (_) => SubscriptionPlansScreen(userId: userId),
              // ));
            },
            child: const Text('View Plans'),
          ),
        ],
      ),
    );
  }
}
