import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/models/subscription_models.dart';
import '../../../core/services/subscription_service.dart';
import '../widgets/subscription_tier_card.dart';
import '../widgets/payment_method_selector.dart';

class SubscriptionPlansScreen extends ConsumerStatefulWidget {
  final String userId;
  
  const SubscriptionPlansScreen({
    super.key,
    required this.userId,
  });

  @override
  ConsumerState<SubscriptionPlansScreen> createState() => _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends ConsumerState<SubscriptionPlansScreen> {
  String? selectedTierId;
  PaymentMethod selectedPaymentMethod = PaymentMethod.upi;
  bool isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final currentSubscriptionAsync = ref.watch(currentSubscriptionProvider(widget.userId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Choose Your Plan',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Upgrade MedBill',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Current Subscription Status
                currentSubscriptionAsync.when(
                  data: (subscription) => _buildCurrentSubscriptionCard(subscription),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const SizedBox(),
                ),

                const SizedBox(height: 24),

                // Subscription Tiers
                const Text(
                  'Choose Your Plan',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Select the perfect plan for your pharmacy',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),

                // Tier Cards
                ...SubscriptionTiers.allTiers.map((tier) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: SubscriptionTierCard(
                    tier: tier,
                    isSelected: selectedTierId == tier.id,
                    onTap: () => setState(() => selectedTierId = tier.id),
                    currentTierId: currentSubscriptionAsync.value?.tierId,
                  ),
                )),

                const SizedBox(height: 24),

                // Payment Method Selection (only for paid plans)
                if (selectedTierId != null && selectedTierId != 'free') ...[
                  const Text(
                    'Payment Method',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PaymentMethodSelector(
                    selectedMethod: selectedPaymentMethod,
                    onMethodSelected: (method) => setState(() => selectedPaymentMethod = method),
                  ),
                  const SizedBox(height: 24),
                ],

                // Upgrade Button
                if (selectedTierId != null) ...[
                  AppButton(
                    label: _getButtonLabel(),
                    gradient: _getButtonGradient(),
                    icon: _getButtonIcon(),
                    isLoading: isProcessing,
                    onPressed: isProcessing ? null : _handleUpgrade,
                    width: double.infinity,
                    height: 56,
                  ),
                  const SizedBox(height: 16),
                  _buildSecurityNote(),
                ],

                const SizedBox(height: 32),

                // Features Comparison
                _buildFeaturesComparison(),

                const SizedBox(height: 100), // Bottom padding
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSubscriptionCard(UserSubscription subscription) {
    final tier = SubscriptionTiers.getTierById(subscription.tierId);
    
    return AppCard(
      gradient: subscription.tierId == 'free' 
          ? null 
          : AppTheme.successGradient,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: subscription.tierId == 'free'
                  ? AppTheme.primaryBlue.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              subscription.tierId == 'free' ? Icons.free_breakfast : Icons.star,
              color: subscription.tierId == 'free' 
                  ? AppTheme.primaryBlue 
                  : Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Plan: ${tier.displayName}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: subscription.tierId == 'free' 
                        ? Colors.black87 
                        : Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subscription.tierId == 'free' 
                      ? 'Upgrade to unlock premium features'
                      : '₹${tier.price}/month • Active',
                  style: TextStyle(
                    fontSize: 14,
                    color: subscription.tierId == 'free'
                        ? Colors.grey[600]
                        : Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.security, color: Colors.green.shade600, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Secure payment powered by Razorpay. Your data is encrypted and safe.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.green.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesComparison() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Feature Comparison',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildFeatureRow('Inventory Management', true, true, true),
          _buildFeatureRow('Bill Creation', true, true, true),
          _buildFeatureRow('AI-Powered Scanning', false, true, true),
          _buildFeatureRow('Cloud Sync', false, true, true),
          _buildFeatureRow('Advanced Reports', false, true, true),
          _buildFeatureRow('Multi-Store Support', false, false, true),
          _buildFeatureRow('Priority Support', false, false, true),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String feature, bool free, bool premium, bool enterprise) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              feature,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: Icon(
              free ? Icons.check : Icons.close,
              color: free ? Colors.green : Colors.grey,
              size: 20,
            ),
          ),
          Expanded(
            child: Icon(
              premium ? Icons.check : Icons.close,
              color: premium ? Colors.green : Colors.grey,
              size: 20,
            ),
          ),
          Expanded(
            child: Icon(
              enterprise ? Icons.check : Icons.close,
              color: enterprise ? Colors.green : Colors.grey,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  String _getButtonLabel() {
    if (selectedTierId == null) return 'Select a Plan';
    
    final tier = SubscriptionTiers.getTierById(selectedTierId!);
    if (tier.price == 0) return 'Continue with Free Plan';
    
    return 'Upgrade to ${tier.displayName} - ₹${tier.price}/month';
  }

  Gradient _getButtonGradient() {
    if (selectedTierId == 'free') return AppTheme.primaryGradient;
    if (selectedTierId == 'premium') return AppTheme.successGradient;
    return AppTheme.warningGradient;
  }

  IconData _getButtonIcon() {
    if (selectedTierId == 'free') return Icons.free_breakfast;
    return Icons.upgrade;
  }

  Future<void> _handleUpgrade() async {
    if (selectedTierId == null) return;

    setState(() => isProcessing = true);

    try {
      final subscriptionService = ref.read(subscriptionServiceProvider);
      final success = await subscriptionService.upgradeSubscription(
        widget.userId,
        selectedTierId!,
        selectedPaymentMethod,
      );

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                selectedTierId == 'free' 
                    ? 'Switched to Free Plan'
                    : 'Subscription upgraded successfully!',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Upgrade failed. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }
}
