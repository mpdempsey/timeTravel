class CostCode {
  final String id;
  final String code;
  final String description;
  final String? jobId;
  final String? jobNumber;
  final String? category;
  final String? phase;
  final double? budgetAmount;
  final double? actualAmount;
  final double? remainingAmount;
  final String? unit;
  final bool isActive;
  final DateTime? createdDate;
  final DateTime? lastModified;

  CostCode({
    required this.id,
    required this.code,
    required this.description,
    this.jobId,
    this.jobNumber,
    this.category,
    this.phase,
    this.budgetAmount,
    this.actualAmount,
    this.remainingAmount,
    this.unit,
    this.isActive = true,
    this.createdDate,
    this.lastModified,
  });

  factory CostCode.fromJson(Map<String, dynamic> json) {
    return CostCode(
      id: _parseString(json['id'] ?? json['costCodeId'] ?? json['ID'] ?? ''),
      code: _parseString(json['code'] ?? json['costCode'] ?? json['Code'] ?? ''),
      description: _parseString(json['description'] ?? json['Description'] ?? json['name'] ?? json['Name'] ?? ''),
      jobId: _parseStringOrNull(json['jobId'] ?? json['JobId']),
      jobNumber: _parseStringOrNull(json['jobNumber'] ?? json['JobNumber'] ?? json['jobNo']),
      category: _parseStringOrNull(json['category'] ?? json['Category'] ?? json['type']),
      phase: _parseStringOrNull(json['phase'] ?? json['Phase'] ?? json['phaseCode']),
      budgetAmount: _parseDoubleOrNull(json['budgetAmount'] ?? json['BudgetAmount'] ?? json['budget']),
      actualAmount: _parseDoubleOrNull(json['actualAmount'] ?? json['ActualAmount'] ?? json['actual']),
      remainingAmount: _parseDoubleOrNull(json['remainingAmount'] ?? json['RemainingAmount'] ?? json['remaining']),
      unit: _parseStringOrNull(json['unit'] ?? json['Unit'] ?? json['uom']),
      isActive: _parseBool(json['isActive'] ?? json['IsActive'] ?? json['active'] ?? json['Active']),
      createdDate: _parseDateTimeOrNull(json['createdDate'] ?? json['CreatedDate'] ?? json['dateCreated']),
      lastModified: _parseDateTimeOrNull(json['lastModified'] ?? json['LastModified'] ?? json['dateModified']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'description': description,
      'jobId': jobId,
      'jobNumber': jobNumber,
      'category': category,
      'phase': phase,
      'budgetAmount': budgetAmount,
      'actualAmount': actualAmount,
      'remainingAmount': remainingAmount,
      'unit': unit,
      'isActive': isActive,
      'createdDate': createdDate?.toIso8601String(),
      'lastModified': lastModified?.toIso8601String(),
    };
  }

  // Helper methods for parsing different data types
  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static String? _parseStringOrNull(dynamic value) {
    if (value == null || value.toString().isEmpty) return null;
    return value.toString();
  }

  static double? _parseDoubleOrNull(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return true; // Default to active
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1' || value.toLowerCase() == 'active';
    }
    if (value is int) return value == 1;
    return true;
  }

  static DateTime? _parseDateTimeOrNull(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Computed properties
  double get percentUsed {
    if (budgetAmount == null || budgetAmount == 0) return 0.0;
    if (actualAmount == null) return 0.0;
    return (actualAmount! / budgetAmount!) * 100;
  }

  double get percentComplete {
    // Calculate based on actual vs budget spending
    if (budgetAmount == null || budgetAmount == 0) return 0.0;
    if (actualAmount == null) return 0.0;
    final percent = (actualAmount! / budgetAmount!) * 100;
    return percent > 100 ? 100.0 : percent;
  }

  double get calculatedRemainingAmount {
    if (budgetAmount == null || actualAmount == null) return 0.0;
    return budgetAmount! - actualAmount!;
  }

  double get effectiveRemainingAmount {
    return remainingAmount ?? calculatedRemainingAmount;
  }

  double get budgetVariance {
    if (budgetAmount == null || actualAmount == null) return 0.0;
    return actualAmount! - budgetAmount!;
  }

  double get budgetVariancePercent {
    if (budgetAmount == null || budgetAmount == 0) return 0.0;
    return (budgetVariance / budgetAmount!) * 100;
  }

  bool get isOverBudget {
    return budgetVariance > 0;
  }

  bool get isNearBudgetLimit {
    return percentUsed > 90 && percentUsed <= 100;
  }

  bool get isWellWithinBudget {
    return percentUsed <= 75;
  }

  String get costPerformanceIndex {
    if (budgetAmount == null || actualAmount == null || actualAmount == 0) return 'N/A';
    final cpi = budgetAmount! / actualAmount!;
    return cpi.toStringAsFixed(2);
  }

  String get financialHealthStatus {
    if (budgetAmount == null || actualAmount == null) return 'Unknown';
    
    final percent = percentUsed;
    if (percent > 110) return 'Critical - Severely Over Budget';
    if (percent > 100) return 'Over Budget';
    if (percent > 95) return 'At Risk - Near Budget Limit';
    if (percent > 85) return 'Caution - Approaching Budget';
    if (percent > 60) return 'On Track';
    if (percent > 25) return 'Good Progress';
    return 'Minimal Usage';
  }

  String get status {
    if (!isActive) return 'Inactive';
    if (budgetAmount == null || actualAmount == null) return 'Active';
    
    final percent = percentUsed;
    if (percent > 100) return 'Over Budget';
    if (percent > 90) return 'Near Budget';
    if (percent > 50) return 'In Progress';
    return 'Active';
  }

  String get displayCode {
    if (code.isEmpty) return id;
    return code;
  }

  String get fullDescription {
    final parts = <String>[];
    if (code.isNotEmpty) parts.add(code);
    if (description.isNotEmpty) parts.add(description);
    if (category != null && category!.isNotEmpty) parts.add('($category)');
    return parts.join(' - ');
  }

  // Financial efficiency metrics
  Map<String, dynamic> get financialMetrics {
    return {
      'budgetUtilization': percentUsed,
      'budgetVariance': budgetVariance,
      'budgetVariancePercent': budgetVariancePercent,
      'costPerformanceIndex': costPerformanceIndex,
      'remainingBudget': effectiveRemainingAmount,
      'isOverBudget': isOverBudget,
      'financialHealth': financialHealthStatus,
    };
  }

  @override
  String toString() {
    return 'CostCode{id: $id, code: $code, description: $description, jobId: $jobId}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CostCode &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
} 