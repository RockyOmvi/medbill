import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/models/subscription_models.dart';
import '../../../core/services/clean_subscription_service.dart';
import '../widgets/subscription_tier_card.dart';
import '../widgets/payment_method_selector.dart';

class TrialSubscriptionScreen extends ConsumerStatefulWidget {
  final String userId;
  final String userEmail;
  final String userPhone;
  final String userName;
  
  const TrialSubscriptionScreen({
    super.key,
    required this.userId,
    required this.userEmail,
    required this.userPhone,
    required this.userName,
  });

  @override
  ConsumerState<TrialSubscriptionScreen> createState() => _TrialSubscriptionScreenState();
}

class _TrialSubscriptionScreenState extends ConsumerState<TrialSubscriptionScreen> {
  String? selectedTierId;
  PaymentMethod selectedPaymentMethod = PaymentMethod.upi;
  bool isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final currentSubscriptionAsync = ref.watch(cleanCurrentSubscriptionProvider(widget.userId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // Modern App Bar with Trial Highlight
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '🎉 FREE TRIAL AVAILABLE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Start Your Journey',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '30 days of premium features, completely FREE!',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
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

                // Trial Offer Highlight
                _buildTrialOfferCard(),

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
                  'Start with 30 days FREE, then continue with the plan that fits your needs',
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
                if (selectedTierId != null && 
                    selectedTierId != 'free' && 
                    selectedTierId != 'trial') ...[
                  const Text(
                    'Payment Method',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose your preferred payment method for after the trial',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PaymentMethodSelector(
                    selectedMethod: selectedPaymentMethod,
                    onMethodSelected: (method) => setState(() => selectedPaymentMethod = method),
                  ),
                  const SizedBox(height: 24),
                ],

                // Action Button
                if (selectedTierId != null) ...[
                  AppButton(
                    label: _getButtonLabel(),
                    gradient: _getButtonGradient(),
                    icon: _getButtonIcon(),
                    isLoading: isProcessing,
                    onPressed: isProcessing ? null : _handleSubscription,
                    width: double.infinity,
                    height: 56,
                  ),
                  const SizedBox(height: 16),
                  _buildSecurityNote(),
                ],

                const SizedBox(height: 32),

                // Trial Benefits
                _buildTrialBenefits(),

                const SizedBox(height: 32),

                // FAQ Section
                _buildFAQSection(),

                const SizedBox(height: 100), // Bottom padding
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSubscriptionCard(UserSubscription subscription) {
    final subscriptionService = ref.read(cleanSubscriptionServiceProvider);
    final tier = SubscriptionTiers.getTierById(subscription.tierId);
    final isInTrial = subscriptionService.isInTrial(subscription);
    final trialDaysRemaining = subscriptionService.getTrialDaysRemaining(subscription);
    
    return AppCard(
      gradient: isInTrial 
          ? AppTheme.successGradient
          : (subscription.tierId == 'free' ? null : AppTheme.primaryGradient),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isInTrial || subscription.tierId != 'free'
                  ? Colors.white.withValues(alpha: 0.2)
                  : AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isInTrial ? Icons.star : (subscription.tierId == 'free' ? Icons.free_breakfast : Icons.diamond),
              color: isInTrial || subscription.tierId != 'free' 
                  ? Colors.white 
                  : AppTheme.primaryBlue,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isInTrial 
                      ? 'Free Trial Active: ${tier.displayName}'
                      : 'Current Plan: ${tier.displayName}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isInTrial || subscription.tierId != 'free' 
                        ? Colors.white 
                        : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isInTrial 
                      ? '$trialDaysRemaining days remaining'
                      : (subscription.tierId == 'free' 
                          ? 'Start your FREE trial now!'
                          : '₹${tier.price}/month • Active'),
                  style: TextStyle(
                    fontSize: 14,
                    color: isInTrial || subscription.tierId != 'free'
                        ? Colors.white.withValues(alpha: 0.8)
                        : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrialOfferCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF11998e).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '🎉 LIMITED TIME OFFER',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '30 Days Completely FREE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Experience all premium features with no commitment.\nCancel anytime during the trial.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTrialFeature('Unlimited AI Scans'),
              _buildTrialFeature('Cloud Sync'),
              _buildTrialFeature('Advanced Reports'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrialFeature(String feature) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.check_circle,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          feature,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTrialBenefits() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Why Start Your Free Trial?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildBenefitItem('🚀', 'Instant Access', 'Start using all premium features immediately'),
          _buildBenefitItem('💰', 'No Payment Required', 'No credit card needed to start your trial'),
          _buildBenefitItem('🔄', 'Cancel Anytime', 'Full control - cancel before trial ends with no charges'),
          _buildBenefitItem('📊', 'Full Experience', 'Test all features to see how they transform your pharmacy'),
          _buildBenefitItem('🎯', 'Perfect Fit', 'Find the right plan for your business needs'),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String emoji, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildFAQItem(
            'What happens after the 30-day trial?',
            'You can choose to continue with a paid plan or downgrade to the free plan. No automatic charges.',
          ),
          _buildFAQItem(
            'Can I cancel during the trial?',
            'Yes! Cancel anytime during the 30 days with no charges. Your data will be preserved.',
          ),
          _buildFAQItem(
            'Do I need to provide payment details?',
            'Only if you want to continue with a paid plan after the trial. Trial starts immediately without payment.',
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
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
              selectedTierId == 'trial' 
                  ? 'Your trial starts immediately. No payment required now.'
                  : 'Secure payment powered by Razorpay. Your data is encrypted and safe.',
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

  String _getButtonLabel() {
    if (selectedTierId == null) return 'Select a Plan';
    
    final tier = SubscriptionTiers.getTierById(selectedTierId!);
    if (tier.id == 'trial') return 'Start 30-Day FREE Trial';
    if (tier.price == 0) return 'Continue with Free Plan';
    
    return 'Start Trial, then ₹${tier.price}/month';
  }

  Gradient _getButtonGradient() {
    if (selectedTierId == 'trial') return AppTheme.successGradient;
    if (selectedTierId == 'free') return AppTheme.primaryGradient;
    if (selectedTierId == 'premium') return AppTheme.successGradient;
    return AppTheme.warningGradient;
  }

  IconData _getButtonIcon() {
    if (selectedTierId == 'trial') return Icons.star;
    if (selectedTierId == 'free') return Icons.free_breakfast;
    return Icons.upgrade;
  }

  Future<void> _handleSubscription() async {
    if (selectedTierId == null) return;

    setState(() => isProcessing = true);

    try {
      final subscriptionService = ref.read(cleanSubscriptionServiceProvider);
      
      bool success = false;
      
      if (selectedTierId == 'trial') {
        // Start free trial (no payment required) - this will be handled by the service automatically
        final currentSub = await subscriptionService.getCurrentSubscription(widget.userId);
        success = currentSub.tierId == 'trial';
      } else {
        // Handle paid subscription or free plan
        success = await subscriptionService.upgradeSubscription(
          widget.userId,
          selectedTierId!,
          selectedPaymentMethod,
          userEmail: widget.userEmail,
          userPhone: widget.userPhone,
          userName: widget.userName,
        );
      }

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                selectedTierId == 'trial' 
                    ? '🎉 Your 30-day free trial has started!'
                    : selectedTierId == 'free' 
                        ? 'Switched to Free Plan'
                        : 'Subscription activated successfully!',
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
              content: Text('Subscription update failed. Please try again.'),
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
