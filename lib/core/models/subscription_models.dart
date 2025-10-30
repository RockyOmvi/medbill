class SubscriptionTier {
  final String id;
  final String name;
  final String displayName;
  final double price;
  final String currency;
  final String billingPeriod;
  final List<String> features;
  final Map<String, int> limits;
  final String description;
  final bool isPopular;
  final List<String> highlights;

  const SubscriptionTier({
    required this.id,
    required this.name,
    required this.displayName,
    required this.price,
    required this.currency,
    required this.billingPeriod,
    required this.features,
    required this.limits,
    required this.description,
    required this.isPopular,
    this.highlights = const [],
  });

  factory SubscriptionTier.fromJson(Map<String, dynamic> json) {
    return SubscriptionTier(
      id: json['id'],
      name: json['name'],
      displayName: json['displayName'],
      price: json['price'].toDouble(),
      currency: json['currency'],
      billingPeriod: json['billingPeriod'],
      features: List<String>.from(json['features']),
      limits: Map<String, int>.from(json['limits']),
      description: json['description'],
      isPopular: json['isPopular'],
      highlights: List<String>.from(json['highlights'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayName': displayName,
      'price': price,
      'currency': currency,
      'billingPeriod': billingPeriod,
      'features': features,
      'limits': limits,
      'description': description,
      'isPopular': isPopular,
      'highlights': highlights,
    };
  }
}

class UserSubscription {
  final String id;
  final String userId;
  final String tierId;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? nextBillingDate;
  final String paymentMethod;
  final String? razorpaySubscriptionId;
  final Map<String, int>? currentUsage;
  final bool autoRenew;

  const UserSubscription({
    required this.id,
    required this.userId,
    required this.tierId,
    required this.status,
    required this.startDate,
    this.endDate,
    this.nextBillingDate,
    required this.paymentMethod,
    this.razorpaySubscriptionId,
    this.currentUsage,
    this.autoRenew = false,
  });

  factory UserSubscription.fromJson(Map<String, dynamic> json) {
    return UserSubscription(
      id: json['id'],
      userId: json['userId'],
      tierId: json['tierId'],
      status: SubscriptionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SubscriptionStatus.inactive,
      ),
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      nextBillingDate: json['nextBillingDate'] != null ? DateTime.parse(json['nextBillingDate']) : null,
      paymentMethod: json['paymentMethod'],
      razorpaySubscriptionId: json['razorpaySubscriptionId'],
      currentUsage: json['currentUsage'] != null ? Map<String, int>.from(json['currentUsage']) : null,
      autoRenew: json['autoRenew'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'tierId': tierId,
      'status': status.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'nextBillingDate': nextBillingDate?.toIso8601String(),
      'paymentMethod': paymentMethod,
      'razorpaySubscriptionId': razorpaySubscriptionId,
      'currentUsage': currentUsage,
      'autoRenew': autoRenew,
    };
  }
}

enum SubscriptionStatus {
  active,
  inactive,
  cancelled,
  expired,
  trial,
  suspended,
}

class PaymentTransaction {
  final String id;
  final String userId;
  final String subscriptionId;
  final double amount;
  final String currency;
  final PaymentStatus status;
  final PaymentMethod method;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? razorpayPaymentId;
  final String? razorpayOrderId;
  final String? failureReason;

  const PaymentTransaction({
    required this.id,
    required this.userId,
    required this.subscriptionId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.method,
    required this.createdAt,
    this.completedAt,
    this.razorpayPaymentId,
    this.razorpayOrderId,
    this.failureReason,
  });

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'],
      userId: json['userId'],
      subscriptionId: json['subscriptionId'],
      amount: json['amount'].toDouble(),
      currency: json['currency'],
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.pending,
      ),
      method: PaymentMethod.values.firstWhere(
        (e) => e.name == json['method'],
        orElse: () => PaymentMethod.upi,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      razorpayPaymentId: json['razorpayPaymentId'],
      razorpayOrderId: json['razorpayOrderId'],
      failureReason: json['failureReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'subscriptionId': subscriptionId,
      'amount': amount,
      'currency': currency,
      'status': status.name,
      'method': method.name,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'razorpayPaymentId': razorpayPaymentId,
      'razorpayOrderId': razorpayOrderId,
      'failureReason': failureReason,
    };
  }
}

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
  cancelled,
}

enum PaymentMethod {
  upi,
  card,
  netbanking,
  wallet,
  bankTransfer,
}

// Predefined subscription tiers for Indian market
class SubscriptionTiers {
  static const trial = SubscriptionTier(
    id: 'trial',
    name: 'trial',
    displayName: 'MedBill Free Trial',
    price: 0,
    currency: 'INR',
    billingPeriod: '30_days',
    features: [
      'unlimited_inventory',
      'cloud_sync',
      'ai_scanning',
      'advanced_reports',
      'pdf_export',
      'excel_export',
      'gst_compliance',
      'multi_store',
      'unlimited_users',
      'unlimited_ai_scans',
      'priority_support',
    ],
    limits: {
      'medicines': -1, // unlimited
      'bills_per_month': -1,
      'users': -1,
      'ai_scans': -1,
      'stores': -1,
    },
    description: '30-day free trial with all premium features',
    isPopular: true,
    highlights: [
      '30 days completely FREE',
      'All premium features included',
      'Unlimited everything',
      'AI-powered bill scanning',
      'Cloud sync & backup',
      'Priority support',
    ],
  );

  static const free = SubscriptionTier(
    id: 'free',
    name: 'starter',
    displayName: 'MedBill Starter',
    price: 0,
    currency: 'INR',
    billingPeriod: 'lifetime',
    features: [
      'basic_inventory',
      'local_storage',
      'basic_billing',
      'basic_reports',
    ],
    limits: {
      'medicines': 100,
      'bills_per_month': 50,
      'users': 1,
      'ai_scans': 0,
    },
    description: 'Perfect for small pharmacies getting started',
    isPopular: false,
    highlights: [
      'Up to 100 medicines',
      '50 bills per month',
      'Basic reporting',
      'Local data storage',
    ],
  );

  static const premium = SubscriptionTier(
    id: 'premium',
    name: 'professional',
    displayName: 'MedBill Professional',
    price: 999,
    currency: 'INR',
    billingPeriod: 'monthly',
    features: [
      'unlimited_inventory',
      'cloud_sync',
      'ai_scanning',
      'advanced_reports',
      'pdf_export',
      'excel_export',
      'gst_compliance',
    ],
    limits: {
      'medicines': -1, // unlimited
      'bills_per_month': -1,
      'users': 3,
      'ai_scans': 100,
    },
    description: 'Ideal for growing pharmacies with modern features',
    isPopular: true,
    highlights: [
      'Unlimited medicines & bills',
      '100 AI scans per month',
      'Cloud sync across devices',
      'Advanced analytics',
      'GST compliance reports',
    ],
  );

  static const enterprise = SubscriptionTier(
    id: 'enterprise',
    name: 'enterprise',
    displayName: 'MedBill Enterprise',
    price: 2499,
    currency: 'INR',
    billingPeriod: 'monthly',
    features: [
      'everything_in_premium',
      'multi_store',
      'unlimited_users',
      'unlimited_ai_scans',
      'custom_branding',
      'api_access',
      'priority_support',
      'custom_integrations',
    ],
    limits: {
      'medicines': -1,
      'bills_per_month': -1,
      'users': -1,
      'ai_scans': -1,
      'stores': 10,
    },
    description: 'Complete solution for pharmacy chains and large businesses',
    isPopular: false,
    highlights: [
      'Everything unlimited',
      'Multi-store management',
      'Custom branding',
      'API access',
      'Priority phone support',
    ],
  );

  static List<SubscriptionTier> get allTiers => [trial, free, premium, enterprise];
  
  static List<SubscriptionTier> get paidTiers => [premium, enterprise];
  
  static SubscriptionTier getTierById(String id) {
    return allTiers.firstWhere((tier) => tier.id == id);
  }
}
