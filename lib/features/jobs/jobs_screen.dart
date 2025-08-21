import 'package:flutter/material.dart';
import '../../core/models/job.dart';
import '../../core/services/jobs_service.dart';
import '../../core/services/api_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import 'job_details_screen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  late JobsService _jobsService;
  List<Job> _jobs = [];
  List<Job> _filteredJobs = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  String _searchQuery = '';
  String _selectedStatus = 'All';
  
  // Pagination
  int _currentLimit = 50; // Start with 50 jobs
  int _totalJobs = 0;
  bool _hasMoreJobs = true;
  
  final TextEditingController _searchController = TextEditingController();
  
  final List<String> _statusOptions = [
    'All',
    'Active',
    'Complete',
    'On Hold',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _jobsService = JobsService(ApiService(AuthService()));
    _loadJobs();
    
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
        _filterJobs();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadJobs({bool reset = true}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _error = null;
        _currentLimit = 50;
        _hasMoreJobs = true;
      });
    }

    try {
      print('Loading jobs with limit: $_currentLimit');
      
      // Use a high limit to get more jobs and check if there are more available
      final jobs = await _jobsService.getAllJobs(limit: _currentLimit);
      
      setState(() {
        _jobs = jobs;
        _totalJobs = jobs.length;
        
        // If we got exactly the limit, there might be more
        _hasMoreJobs = jobs.length >= _currentLimit;
        
        _filterJobs();
        _isLoading = false;
        _isLoadingMore = false;
      });
      
      print('Loaded ${jobs.length} jobs. Has more: $_hasMoreJobs');
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
      print('Error loading jobs: $e');
    }
  }

  Future<void> _loadMoreJobs() async {
    if (_isLoadingMore || !_hasMoreJobs) return;
    
    setState(() {
      _isLoadingMore = true;
    });
    
    final newLimit = _currentLimit + 50; // Load 50 more jobs
    print('Loading more jobs. New limit: $newLimit');
    
    try {
      final jobs = await _jobsService.getAllJobs(limit: newLimit);
      
      setState(() {
        _jobs = jobs;
        _totalJobs = jobs.length;
        _currentLimit = newLimit;
        
        // If we got exactly the new limit, there might be more
        _hasMoreJobs = jobs.length >= newLimit;
        
        _filterJobs();
        _isLoadingMore = false;
      });
      
      print('Loaded ${jobs.length} total jobs. Has more: $_hasMoreJobs');
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoadingMore = false;
      });
      print('Error loading more jobs: $e');
    }
  }

  void _filterJobs() {
    _filteredJobs = _jobs.where((job) {
      final matchesSearch = _searchQuery.isEmpty ||
          job.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          job.jobNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (job.customerName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      
      final matchesStatus = _selectedStatus == 'All' ||
          job.displayStatus == _selectedStatus;
      
      return matchesSearch && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Jobs'),
            if (_totalJobs > 0)
              Text(
                'Showing ${_filteredJobs.length} of $_totalJobs jobs',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadJobs(reset: true),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search jobs by name, number, or customer...',
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.borderLight),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.primary),
                    ),
                    filled: true,
                    fillColor: AppColors.backgroundSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                // Status Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _statusOptions.map((status) {
                      final isSelected = _selectedStatus == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            status,
                            style: TextStyle(
                              color: isSelected ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedStatus = status;
                              _filterJobs();
                            });
                          },
                          backgroundColor: AppColors.backgroundSecondary,
                          selectedColor: AppColors.primary.withOpacity(0.2),
                          checkmarkColor: AppColors.primary,
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : AppColors.borderLight,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          
          // Jobs List
          Expanded(
            child: _buildJobsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.danger,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading jobs',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadJobs(reset: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_filteredJobs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.work_off,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty && _selectedStatus == 'All'
                  ? 'No jobs found'
                  : 'No jobs match your search',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isEmpty && _selectedStatus == 'All'
                  ? 'There are no jobs in the system'
                  : 'Try adjusting your search criteria',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadJobs(reset: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredJobs.length + (_hasMoreJobs ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _filteredJobs.length) {
            // Load More button
            return _buildLoadMoreButton();
          }
          
          final job = _filteredJobs[index];
          return _buildJobCard(job);
        },
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          if (_isLoadingMore)
            const CircularProgressIndicator()
          else
            ElevatedButton.icon(
              onPressed: _loadMoreJobs,
              icon: const Icon(Icons.expand_more),
              label: Text('Load More Jobs (${_totalJobs} loaded)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Tip: Look for jobs with budget data to check cost codes',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(Job job) {
    // Highlight jobs that have budget information
    final hasBudgetInfo = job.budgetAmount != null && job.budgetAmount! > 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: hasBudgetInfo ? AppColors.success.withOpacity(0.3) : AppColors.borderLight,
          width: hasBudgetInfo ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => JobDetailsScreen(job: job),
            ),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                job.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (hasBudgetInfo) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.attach_money,
                                size: 16,
                                color: AppColors.success,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Job #${job.jobNumber}',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(job.displayStatus),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Details
              if (job.customerName != null) ...[
                _buildDetailRow(Icons.person, 'Customer', job.customerName!),
                const SizedBox(height: 8),
              ],
              
              if (job.location != null) ...[
                _buildDetailRow(Icons.location_on, 'Location', job.location!),
                const SizedBox(height: 8),
              ],
              
              if (job.projectManager != null) ...[
                _buildDetailRow(Icons.engineering, 'Manager', job.projectManager!),
                const SizedBox(height: 8),
              ],
              
              if (job.budgetAmount != null) ...[
                _buildDetailRow(
                  Icons.attach_money,
                  'Budget',
                  '\$${job.budgetAmount!.toStringAsFixed(2)}',
                  valueColor: AppColors.success,
                ),
                const SizedBox(height: 8),
              ],
              
              // Progress bar (if percentComplete is available)
              if (job.percentComplete != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.timeline,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: job.percentComplete! / 100,
                        backgroundColor: AppColors.borderLight,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${job.percentComplete!.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: valueColor != null ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    switch (status.toLowerCase()) {
      case 'active':
        chipColor = AppColors.success;
        break;
      case 'complete':
        chipColor = AppColors.primary;
        break;
      case 'on hold':
        chipColor = AppColors.warning;
        break;
      case 'cancelled':
        chipColor = AppColors.danger;
        break;
      default:
        chipColor = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          color: chipColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
} 