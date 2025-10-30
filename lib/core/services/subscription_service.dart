import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/subscription_models.dart';
import 'production_payment_service.dart';

class SubscriptionService {
  final ProductionPaymentService _paymentService;
  final SharedPreferences _prefs;

  SubscriptionService(this._paymentService, this._prefs);

  // Get current user subscription
  Future<UserSubscription> getCurrentSubscription(String userId) async {
    // In production, fetch from database/API
    final subscriptionData = _prefs.getString('user_subscription_$userId');
    
    if (subscriptionData == null) {
      // Return default free subscription
      return UserSubscription(
        id: 'free_$userId',
        userId: userId,
        tierId: 'free',
        status: SubscriptionStatus.active,
        startDate: DateTime.now(),
        paymentMethod: 'none',
      );
    }
    
    // Parse stored subscription data
    // In production, use proper JSON parsing
    return UserSubscription.fromJson({
      'id': 'sub_$userId',
      'userId': userId,
      'tierId': 'free',
      'status': 'active',
      'startDate': DateTime.now().toIso8601String(),
      'paymentMethod': 'none',
    });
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

  // Upgrade subscription
  Future<bool> upgradeSubscription(
    String userId, 
    String newTierId, 
    PaymentMethod paymentMethod
  ) async {
    try {
      final tier = SubscriptionTiers.getTierById(newTierId);
      
      if (tier.price > 0) {
        // Process payment through Razorpay
        final paymentResult = await _paymentService.createSubscription(
          userId: userId,
          planId: tier.id,
          userEmail: 'user@example.com', // Get from user profile in production
          userPhone: '9999999999', // Get from user profile in production
          userName: 'User Name', // Get from user profile in production
        );
        
        if (!paymentResult.success) {
          return false;
        }
      }
      
      // Update subscription
      final newSubscription = UserSubscription(
        id: 'sub_${userId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        tierId: newTierId,
        status: SubscriptionStatus.active,
        startDate: DateTime.now(),
        nextBillingDate: tier.billingPeriod == 'monthly' 
            ? DateTime.now().add(const Duration(days: 30))
            : null,
        paymentMethod: paymentMethod.name,
        autoRenew: tier.price > 0,
      );
      
      // Store subscription (in production, save to database)
      await _prefs.setString(
        'user_subscription_$userId', 
        newSubscription.toJson().toString()
      );
      
      return true;
    } catch (e) {
      debugPrint('Subscription upgrade failed: $e');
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
      
      // Update to free tier
      final freeSub = UserSubscription(
        id: 'free_$userId',
        userId: userId,
        tierId: 'free',
        status: SubscriptionStatus.active,
        startDate: DateTime.now(),
        paymentMethod: 'none',
      );
      
      await _prefs.setString(
        'user_subscription_$userId', 
        freeSub.toJson().toString()
      );
      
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
}

// Providers
final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  final paymentService = ref.read(productionPaymentServiceProvider);
  final prefs = ref.read(sharedPreferencesProvider);
  return SubscriptionService(paymentService, prefs);
});

final currentSubscriptionProvider = FutureProvider.family<UserSubscription, String>((ref, userId) {
  final subscriptionService = ref.read(subscriptionServiceProvider);
  return subscriptionService.getCurrentSubscription(userId);
});

// Shared preferences provider (add to your existing providers)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be initialized');
});
