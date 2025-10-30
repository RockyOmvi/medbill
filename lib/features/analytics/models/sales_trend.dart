class SalesTrend {
  final DateTime date;
  final double amount;

  SalesTrend({
    required this.date,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'amount': amount,
    };
  }

  factory SalesTrend.fromJson(Map<String, dynamic> json) {
    return SalesTrend(
      date: DateTime.parse(json['date'] as String),
      amount: json['amount'] as double,
    );
  }

  // Helper methods for trend analysis
  bool isIncreasing(SalesTrend previous) => amount > previous.amount;
  double percentageChange(SalesTrend previous) {
    if (previous.amount == 0) return 0;
    return ((amount - previous.amount) / previous.amount) * 100;
  }

  // Format amount for display
  String get formattedAmount => '₹${amount.toStringAsFixed(2)}';
  
  // Get day name
  String get dayName {
    switch (date.weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return '';
    }
  }
  
  // Get month name
  String get monthName {
    switch (date.month) {
      case 1:
        return 'January';
      case 2:
        return 'February';
      case 3:
        return 'March';
      case 4:
        return 'April';
      case 5:
        return 'May';
      case 6:
        return 'June';
      case 7:
        return 'July';
      case 8:
        return 'August';
      case 9:
        return 'September';
      case 10:
        return 'October';
      case 11:
        return 'November';
      case 12:
        return 'December';
      default:
        return '';
    }
  }
}