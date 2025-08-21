import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job.dart';
import 'api_service.dart';

class JobsService {
  final ApiService _apiService;
  
  JobsService(this._apiService);
  
  /// Get current active jobs from HCSS
  Future<List<Job>> getCurrentJobs({
    String? businessUnitId,
    String? status = 'active',
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
        'includeInactive': 'false',
      };
      
      if (businessUnitId != null) {
        queryParams['businessUnitId'] = businessUnitId;
      }
      
      if (status != null) {
        queryParams['status'] = status;
      }
      
      print('JobsService: Requesting current jobs with limit: $limit');
      
      final response = await _apiService.get<Map<String, dynamic>>('/hcss/jobs', queryParams: queryParams);
      
      if (response.isSuccess && response.data != null) {
        final responseData = response.data!;
        final jobsData = responseData['results'] ?? responseData['data'] ?? responseData;
        if (jobsData is List) {
          final jobs = jobsData.map((job) => Job.fromJson(job)).toList();
          
          // Sort jobs by date, most recent first (to show jobs with budget data first)
          jobs.sort((a, b) => _getJobSortDate(b).compareTo(_getJobSortDate(a)));
          
          print('JobsService: Retrieved ${jobs.length} current jobs (sorted by most recent first)');
          return jobs;
        }
      }
      
      throw Exception('Failed to fetch jobs: ${response.error ?? 'Unknown error'}');
    } catch (e) {
      print('JobsService error: $e');
      throw Exception('Error fetching jobs: $e');
    }
  }
  
  /// Get all jobs (including inactive)
  Future<List<Job>> getAllJobs({
    String? businessUnitId,
    String? status,
    int limit = 200,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
        'includeInactive': 'true',
      };
      
      if (businessUnitId != null) {
        queryParams['businessUnitId'] = businessUnitId;
      }
      
      if (status != null) {
        queryParams['status'] = status;
      }
      
      print('JobsService: Requesting jobs with limit: $limit');
      
      final response = await _apiService.get<Map<String, dynamic>>('/hcss/jobs', queryParams: queryParams);
      
      if (response.isSuccess && response.data != null) {
        final responseData = response.data!;
        final jobsData = responseData['results'] ?? responseData['data'] ?? responseData;
        if (jobsData is List) {
          final jobs = jobsData.map((job) => Job.fromJson(job)).toList();
          
          // Sort jobs by date, most recent first (to show jobs with budget data first)
          jobs.sort((a, b) => _getJobSortDate(b).compareTo(_getJobSortDate(a)));
          
          print('JobsService: Retrieved ${jobs.length} jobs (sorted by most recent first)');
          return jobs;
        }
      }
      
      throw Exception('Failed to fetch all jobs: ${response.error ?? 'Unknown error'}');
    } catch (e) {
      print('JobsService error: $e');
      throw Exception('Error fetching all jobs: $e');
    }
  }
  
  /// Get jobs by status
  Future<List<Job>> getJobsByStatus(String status) async {
    return await getCurrentJobs(status: status);
  }
  
  /// Test the jobs API connection
  Future<Map<String, dynamic>> testJobsAPI() async {
    try {
      final response = await _apiService.get<Map<String, dynamic>>('/hcss/test-jobs');
      if (response.isSuccess && response.data != null) {
        return response.data!;
      } else {
        throw Exception('API test failed: ${response.error}');
      }
    } catch (e) {
      throw Exception('Error testing jobs API: $e');
    }
  }
  
  /// Get job statistics
  Future<Map<String, int>> getJobStatistics() async {
    try {
      final allJobs = await getAllJobs();
      
      final stats = <String, int>{
        'total': allJobs.length,
        'active': 0,
        'complete': 0,
        'onHold': 0,
        'cancelled': 0,
      };
      
      for (final job in allJobs) {
        switch (job.status.toLowerCase()) {
          case 'active':
          case 'in progress':
            stats['active'] = (stats['active'] ?? 0) + 1;
            break;
          case 'complete':
          case 'completed':
            stats['complete'] = (stats['complete'] ?? 0) + 1;
            break;
          case 'on hold':
            stats['onHold'] = (stats['onHold'] ?? 0) + 1;
            break;
          case 'cancelled':
            stats['cancelled'] = (stats['cancelled'] ?? 0) + 1;
            break;
        }
      }
      
      return stats;
    } catch (e) {
      throw Exception('Error getting job statistics: $e');
    }
  }
  
  /// Search jobs by name or job number
  Future<List<Job>> searchJobs(String query) async {
    try {
      final allJobs = await getAllJobs();
      
      if (query.isEmpty) return allJobs;
      
      final lowerQuery = query.toLowerCase();
      final filteredJobs = allJobs.where((job) {
        return job.name.toLowerCase().contains(lowerQuery) ||
               job.jobNumber.toLowerCase().contains(lowerQuery) ||
               (job.customerName?.toLowerCase().contains(lowerQuery) ?? false) ||
               (job.location?.toLowerCase().contains(lowerQuery) ?? false);
      }).toList();
      
      // Sort search results by date as well, most recent first
      filteredJobs.sort((a, b) => _getJobSortDate(b).compareTo(_getJobSortDate(a)));
      
      return filteredJobs;
    } catch (e) {
      throw Exception('Error searching jobs: $e');
    }
  }
  
  /// Helper method to get the most relevant date for sorting jobs
  /// Prioritizes newer dates to show recent jobs (with budget data) first
  DateTime _getJobSortDate(Job job) {
    // Use the most recent date available for sorting
    final dates = <DateTime>[];
    
    if (job.startDate != null) dates.add(job.startDate!);
    if (job.endDate != null) dates.add(job.endDate!);
    
    if (dates.isEmpty) {
      // If no dates available, use a very old date to put these jobs at the bottom
      return DateTime(1900);
    }
    
    // Return the most recent date (start or end date)
    dates.sort((a, b) => b.compareTo(a));
    return dates.first;
  }
} 