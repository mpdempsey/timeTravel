class Job {
  final String id;
  final String name;
  final String jobNumber;
  final String status;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? location;
  final double? budgetAmount;
  final String? customerName;
  final String? businessUnitId;
  final String? projectManager;
  final double? percentComplete;
  
  Job({
    required this.id,
    required this.name,
    required this.jobNumber,
    required this.status,
    this.description,
    this.startDate,
    this.endDate,
    this.location,
    this.budgetAmount,
    this.customerName,
    this.businessUnitId,
    this.projectManager,
    this.percentComplete,
  });
  
  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id']?.toString() ?? json['jobId']?.toString() ?? '',
      name: json['name'] ?? json['jobName'] ?? json['description'] ?? '',
      jobNumber: json['jobNumber'] ?? json['number'] ?? json['jobNo'] ?? '',
      status: json['status'] ?? json['jobStatus'] ?? 'unknown',
      description: json['description'] ?? json['jobDescription'],
      startDate: json['startDate'] != null ? _parseDate(json['startDate']) : null,
      endDate: json['endDate'] != null ? _parseDate(json['endDate']) : null,
      location: json['location'] ?? json['jobLocation'] ?? json['address'],
      budgetAmount: _parseDouble(json['budgetAmount'] ?? json['contractAmount'] ?? json['totalBudget']),
      customerName: json['customerName'] ?? json['customer'] ?? json['clientName'],
      businessUnitId: json['businessUnitId']?.toString(),
      projectManager: json['projectManager'] ?? json['foreman'] ?? json['supervisor'],
      percentComplete: _parseDouble(json['percentComplete'] ?? json['completion']),
    );
  }
  
  static DateTime? _parseDate(dynamic date) {
    if (date == null) return null;
    try {
      if (date is String) {
        return DateTime.parse(date);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    try {
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.parse(value);
      return null;
    } catch (e) {
      return null;
    }
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'jobNumber': jobNumber,
      'status': status,
      'description': description,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'location': location,
      'budgetAmount': budgetAmount,
      'customerName': customerName,
      'businessUnitId': businessUnitId,
      'projectManager': projectManager,
      'percentComplete': percentComplete,
    };
  }
  
  bool get isActive => status.toLowerCase() == 'active' || status.toLowerCase() == 'in progress';
  bool get isComplete => status.toLowerCase() == 'complete' || status.toLowerCase() == 'completed';
  
  String get displayStatus {
    switch (status.toLowerCase()) {
      case 'active':
      case 'in progress':
        return 'Active';
      case 'complete':
      case 'completed':
        return 'Complete';
      case 'on hold':
        return 'On Hold';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }
  
  @override
  String toString() {
    return 'Job(id: $id, name: $name, jobNumber: $jobNumber, status: $status)';
  }
} 