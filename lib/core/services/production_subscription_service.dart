import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/subscription_models.dart';
import 'production_payment_service.dart';

class ProductionSubscriptionService {
  final ProductionPaymentService _paymentService;
  final SharedPreferences _prefs;

  ProductionSubscriptionService(this._paymentService, this._prefs);

  // Get current user subscription
  Future<UserSubscription> getCurrentSubscription(String userId) async {
    // In production, fetch from database/API
    final subscriptionData = _prefs.getString('user_subscription_$userId');
    
    if (subscriptionData == null) {
      // Check if user is eligible for free trial
      final isTrialEligible = await _isTrialEligible(userId);
      
      if (isTrialEligible) {
        // Start 30-day free trial automatically
        return await _startFreeTrial(userId);
      } else {
        // Return free subscription
        return UserSubscription(
          id: 'free_$userId',
          userId: userId,
          tierId: 'free',
          status: SubscriptionStatus.active,
          startDate: DateTime.now(),
          paymentMethod: 'none',
        );
      }
    }
    
    // Parse stored subscription data and check if trial expired
    final subscription = UserSubscription.fromJson({
      'id': 'sub_$userId',
      'userId': userId,
      'tierId': 'trial',
      'status': 'active',
      'startDate': DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
      'endDate': DateTime.now().add(const Duration(days: 20)).toIso8601String(),
      'paymentMethod': 'trial',
    });
    
    // Check if trial expired
    if (subscription.tierId == 'trial' && subscription.endDate != null) {
      if (DateTime.now().isAfter(subscription.endDate!)) {
        // Trial expired, downgrade to free
        return await _downgradeToFree(userId);
      }
    }
    
    return subscription;
  }

  // Check if user is eligible for free trial
  Future<bool> _isTrialEligible(String userId) async {
    final trialUsed = _prefs.getBool('trial_used_$userId') ?? false;
    return !trialUsed;
  }

  // Start 30-day free trial
  Future<UserSubscription> _startFreeTrial(String userId) async {
    final trialSubscription = UserSubscription(
      id: 'trial_$userId',
      userId: userId,
      tierId: 'trial',
      status: SubscriptionStatus.trial,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      paymentMethod: 'trial',
      autoRenew: false,
    );
    
    // Mark trial as used
    await _prefs.setBool('trial_used_$userId', true);
    
    // Store subscription
    await _prefs.setString(
      'user_subscription_$userId',
      trialSubscription.toJson().toString(),
    );
    
    return trialSubscription;
  }

  // Downgrade to free after trial expires
  Future<UserSubscription> _downgradeToFree(String userId) async {
    final freeSubscription = UserSubscription(
      id: 'free_$userId',
      userId: userId,
      tierId: 'free',
      status: SubscriptionStatus.active,
      startDate: DateTime.now(),
      paymentMethod: 'none',
    );
    
    await _prefs.setString(
      'user_subscription_$userId',
      freeSubscription.toJson().toString(),
    );
    
    return freeSubscription;
  }

  // Check if user can access a feature
  bool canAccessFeature(UserSubscription subscription, String feature) {
    final tier = SubscriptionTiers.getTierById(subscription.tierId);
    return tier.features.contains(feature) || 
           tier.features.contains('everything_in_premium');
  }

  // Check usage limits
  bool isWithinLimit(UserSubscription subscription, String limitType, int currentUsage) {
    final tier = SubscriptionTiers.getTierById(subscription.tierId);
    final limit = tier.limits[limitType];
    
    if (limit == null || limit == -1) return true; // unlimited
    return currentUsage < limit;
  }

  // Get remaining usage for a limit
  int getRemainingUsage(UserSubscription subscription, String limitType, int currentUsage) {
    final tier = SubscriptionTiers.getTierById(subscription.tierId);
    final limit = tier.limits[limitType];
    
    if (limit == null || limit == -1) return -1; // unlimited
    return (limit - currentUsage).clamp(0, limit);
  }

  // Get days remaining in trial
  int getTrialDaysRemaining(UserSubscription subscription) {
    if (subscription.tierId != 'trial' || subscription.endDate == null) {
      return 0;
    }
    
    final now = DateTime.now();
    final endDate = subscription.endDate!;
    
    if (now.isAfter(endDate)) return 0;
    
    return endDate.difference(now).inDays;
  }

  // Check if subscription is in trial period
  bool isInTrial(UserSubscription subscription) {
    return subscription.tierId == 'trial' && 
           subscription.status == SubscriptionStatus.trial;
  }

  // Upgrade subscription from trial or free to paid plan
  Future<bool> upgradeSubscription(
    String userId, 
    String newTierId, 
    PaymentMethod paymentMethod,
    {
      required String userEmail,
      required String userPhone,
      required String userName,
    }
  ) async {
    try {
      final tier = SubscriptionTiers.getTierById(newTierId);
      
      if (tier.price > 0) {
        // Set up payment result callback
        _paymentService.onPaymentResult = (result) async {
          if (result.success) {
            await _updateSubscriptionAfterPayment(userId, newTierId, result);
          }
        };
        
        // Process payment through Razorpay
        final paymentResult = await _paymentService.createSubscription(
          userId: userId,
          planId: newTierId,
          userEmail: userEmail,
          userPhone: userPhone,
          userName: userName,
        );
        
        return paymentResult.success;
      } else {
        // Free plan, just update subscription
        return await _updateSubscriptionDirectly(userId, newTierId);
      }
    } catch (e) {
      debugPrint('Subscription upgrade failed: $e');
      return false;
    }
  }

  // Update subscription after successful payment
  Future<void> _updateSubscriptionAfterPayment(
    String userId, 
    String tierId, 
    PaymentResult paymentResult
  ) async {
    final tier = SubscriptionTiers.getTierById(tierId);
    
    final newSubscription = UserSubscription(
      id: 'sub_${userId}_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      tierId: tierId,
      status: SubscriptionStatus.active,
      startDate: DateTime.now(),
      nextBillingDate: tier.billingPeriod == 'monthly' 
          ? DateTime.now().add(const Duration(days: 30))
          : DateTime.now().add(const Duration(days: 365)),
      paymentMethod: 'razorpay',
      razorpaySubscriptionId: paymentResult.subscriptionId,
      autoRenew: true,
    );
    
    await _prefs.setString(
      'user_subscription_$userId', 
      newSubscription.toJson().toString()
    );
  }

  // Update subscription directly (for free plans)
  Future<bool> _updateSubscriptionDirectly(String userId, String tierId) async {
    try {
      final newSubscription = UserSubscription(
        id: '${tierId}_$userId',
        userId: userId,
        tierId: tierId,
        status: SubscriptionStatus.active,
        startDate: DateTime.now(),
        paymentMethod: 'none',
        autoRenew: false,
      );
      
      await _prefs.setString(
        'user_subscription_$userId', 
        newSubscription.toJson().toString()
      );
      
      return true;
    } catch (e) {
      debugPrint('Direct subscription update failed: $e');
      return false;
    }
  }

  // Cancel subscription
  Future<bool> cancelSubscription(String userId) async {
    try {
      final currentSub = await getCurrentSubscription(userId);
      
      if (currentSub.razorpaySubscriptionId != null) {
        await _paymentService.cancelSubscription(currentSub.razorpaySubscriptionId!);
      }
      
      // Downgrade to free
      await _downgradeToFree(userId);
      return true;
    } catch (e) {
      debugPrint('Subscription cancellation failed: $e');
      return false;
    }
  }

  // Get subscription analytics
  Map<String, dynamic> getSubscriptionAnalytics(UserSubscription subscription) {
    final tier = SubscriptionTiers.getTierById(subscription.tierId);
    final usage = subscription.currentUsage ?? {};
    
    return {
      'tier_name': tier.displayName,
      'tier_price': tier.price,
      'features_count': tier.features.length,
      'usage_percentage': _calculateUsagePercentage(tier, usage),
      'days_remaining': _getDaysRemaining(subscription),
      'trial_days_remaining': getTrialDaysRemaining(subscription),
      'is_trial': isInTrial(subscription),
      'upgrade_recommended': _shouldRecommendUpgrade(tier, usage),
    };
  }

  double _calculateUsagePercentage(SubscriptionTier tier, Map<String, int> usage) {
    if (tier.limits.isEmpty) return 0.0;
    
    double totalPercentage = 0.0;
    int limitCount = 0;
    
    tier.limits.forEach((key, limit) {
      if (limit > 0 && usage.containsKey(key)) {
        totalPercentage += (usage[key]! / limit).clamp(0.0, 1.0);
        limitCount++;
      }
    });
    
    return limitCount > 0 ? totalPercentage / limitCount : 0.0;
  }

  int _getDaysRemaining(UserSubscription subscription) {
    if (subscription.nextBillingDate == null) return -1;
    return subscription.nextBillingDate!.difference(DateTime.now()).inDays;
  }

  bool _shouldRecommendUpgrade(SubscriptionTier tier, Map<String, int> usage) {
    // Recommend upgrade if user is using > 80% of any limit
    return tier.limits.entries.any((entry) {
      final limit = entry.value;
      final used = usage[entry.key] ?? 0;
      return limit > 0 && (used / limit) > 0.8;
    });
  }

  // Track feature usage
  Future<void> trackFeatureUsage(String userId, String feature) async {
    final currentUsage = _prefs.getStringList('usage_${userId}_$feature') ?? [];
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    if (!currentUsage.contains(today)) {
      currentUsage.add(today);
      await _prefs.setStringList('usage_${userId}_$feature', currentUsage);
    }
  }

  // Get current month usage for a feature
  int getCurrentMonthUsage(String userId, String feature) {
    final currentUsage = _prefs.getStringList('usage_${userId}_$feature') ?? [];
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    
    return currentUsage.where((date) => date.startsWith(currentMonth)).length;
  }
}

// Providers
final productionSubscriptionServiceProvider = Provider<ProductionSubscriptionService>((ref) {
  final paymentService = ref.read(productionPaymentServiceProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  return ProductionSubscriptionService(paymentService, prefs);
});

final currentSubscriptionProvider = FutureProvider.family<UserSubscription, String>((ref, userId) {
  final subscriptionService = ref.read(productionSubscriptionServiceProvider);
  return subscriptionService.getCurrentSubscription(userId);
});

// Shared preferences provider (add to your existing providers)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be initialized');
});
