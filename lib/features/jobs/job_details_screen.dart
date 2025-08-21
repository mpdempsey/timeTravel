import 'package:flutter/material.dart';
import '../../core/models/job.dart';
import '../../core/models/cost_code.dart';
import '../../core/models/api_response.dart';
import '../../core/services/cost_codes_service.dart';
import '../../core/services/voice_note_service.dart';
import '../../core/config/realtime_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'cost_code_details_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final Job job;

  const JobDetailsScreen({
    super.key,
    required this.job,
  });

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  List<CostCode> costCodes = [];
  bool isLoadingCostCodes = false;
  String? costCodesError;
  
  // Voice recording state
  bool isRecording = false;
  bool isTranscribing = false;
  String? recordingFilePath;
  
  // Real-time transcription state
  String realtimeTranscription = '';
  String validationFeedback = '';

  @override
  void initState() {
    super.initState();
    _loadCostCodes();
  }

  Future<void> _loadCostCodes() async {
    setState(() {
      isLoadingCostCodes = true;
      costCodesError = null;
    });

    try {
      // The service now automatically tries current job first, then falls back to jobs with budget data
      final response = await CostCodesService.getCostCodes(widget.job.id);
      
      if (response.isSuccess) {
        setState(() {
          costCodes = response.data ?? [];
          isLoadingCostCodes = false;
        });
        
        // Show informative message about budget data
        if (costCodes.isNotEmpty) {
          final totalBudget = costCodes.fold<double>(0, (sum, cc) => sum + (cc.budgetAmount ?? 0));
          final totalActual = costCodes.fold<double>(0, (sum, cc) => sum + (cc.actualAmount ?? 0));
          
          if (totalBudget > 0) {
            final message = response.message?.isNotEmpty == true 
              ? response.message! // Fallback message if using different job
              : 'Loaded ${costCodes.length} cost codes with \$${totalBudget.toStringAsFixed(0)} budget vs \$${totalActual.toStringAsFixed(0)} actual';
              
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: response.message?.isNotEmpty == true ? AppColors.warning : AppColors.success,
                duration: Duration(seconds: response.message?.isNotEmpty == true ? 4 : 2),
              ),
            );
          }
        }
      } else {
        setState(() {
          costCodesError = response.error;
          isLoadingCostCodes = false;
        });
      }
    } catch (e) {
      setState(() {
        costCodesError = 'Error loading cost codes: $e';
        isLoadingCostCodes = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.job.name),
        backgroundColor: AppColors.backgroundSecondary,
        foregroundColor: AppColors.textPrimary,
      ),
      backgroundColor: AppColors.backgroundPrimary,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.job.name,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(widget.job.status),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.job.status.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Job #${widget.job.jobNumber}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.job.description != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        widget.job.description!,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Project Information
            _buildInfoSection(
              context,
              title: 'Project Information',
              items: [
                if (widget.job.customerName != null) 
                  _InfoItem('Customer', widget.job.customerName!),
                if (widget.job.location != null) 
                  _InfoItem('Location', widget.job.location!),
                if (widget.job.projectManager != null) 
                  _InfoItem('Project Manager', widget.job.projectManager!),
                if (widget.job.businessUnitId != null) 
                  _InfoItem('Business Unit', widget.job.businessUnitId!),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Timeline & Budget
            _buildInfoSection(
              context,
              title: 'Timeline & Budget',
              items: [
                if (widget.job.startDate != null)
                  _InfoItem('Start Date', _formatDate(widget.job.startDate!)),
                if (widget.job.endDate != null)
                  _InfoItem('End Date', _formatDate(widget.job.endDate!)),
                if (widget.job.budgetAmount != null)
                  _InfoItem('Budget', _formatCurrency(widget.job.budgetAmount!)),
                if (widget.job.percentComplete != null)
                  _InfoItem('Progress', '${widget.job.percentComplete!.toStringAsFixed(1)}%'),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Progress Indicator
            if (widget.job.percentComplete != null) ...[
              Card(
                color: AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Project Progress',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: widget.job.percentComplete! / 100,
                          backgroundColor: AppColors.backgroundTertiary,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getProgressColor(widget.job.percentComplete!),
                          ),
                          minHeight: 12,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${widget.job.percentComplete!.toStringAsFixed(1)}% Complete',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Voice Notes Feature
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Voice Job Notes',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Record voice notes using AI transcription. Perfect for quick updates on safety, progress, materials, or equipment.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildVoiceNoteButton(context),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Cost Codes Section
            _buildCostCodesSection(context),

            const SizedBox(height: AppSpacing.lg),

            // Official HCSS Job Costs API
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Official HCSS Job Costs API',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Access the official HCSS Cost API for detailed budget vs actual data: Labor Hours/Cost, Equipment Hours/Cost, Material Cost, etc.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildOfficialJobCostsButton(context, widget.job.id),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Add timecard functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Timecard functionality coming soon!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.access_time),
                    label: const Text('View Timecards'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Add equipment functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Equipment tracking coming soon!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.construction),
                    label: const Text('Equipment'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    BuildContext context, {
    required String title,
    required List<_InfoItem> items,
  }) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      item.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'in progress':
        return AppColors.success;
      case 'complete':
      case 'completed':
        return AppColors.primary;
      case 'on hold':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getProgressColor(double progress) {
    if (progress >= 90) return AppColors.success;
    if (progress >= 75) return AppColors.primary;
    if (progress >= 50) return AppColors.info;
    if (progress >= 25) return AppColors.warning;
    return AppColors.danger;
  }

  Color _getCostCodeStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'in progress':
        return AppColors.success;
      case 'complete':
      case 'completed':
        return AppColors.primary;
      case 'on hold':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getPercentageColor(double percent) {
    if (percent > 100) return AppColors.danger;
    if (percent >= 90) return AppColors.warning;
    if (percent >= 75) return AppColors.success;
    if (percent >= 50) return AppColors.info;
    return AppColors.primary;
  }

  Widget _buildCostCodesSection(BuildContext context) {
    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cost Codes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isLoadingCostCodes)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  )
                else
                  IconButton(
                    onPressed: _loadCostCodes,
                    icon: const Icon(Icons.refresh),
                    color: AppColors.primary,
                    iconSize: 20,
                    tooltip: 'Refresh cost codes (automatically loads budget data)',
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            
            if (costCodesError != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.danger, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        costCodesError!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (costCodes.isEmpty && !isLoadingCostCodes) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.code,
                      color: AppColors.info,
                      size: 32,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'No cost codes found for this job',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Column(
                children: costCodes.map((costCode) => _buildCostCodeItem(context, costCode)).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCostCodeItem(BuildContext context, CostCode costCode) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CostCodeDetailsScreen(costCode: costCode),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.backgroundTertiary),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    costCode.displayCode,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getCostCodeStatusColor(costCode.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    costCode.status,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ],
            ),
            if (costCode.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                costCode.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
            if (costCode.category != null || costCode.phase != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  if (costCode.category != null) ...[
                    Icon(Icons.category, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      costCode.category!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (costCode.category != null && costCode.phase != null)
                    const Text(' • ', style: TextStyle(color: AppColors.textSecondary)),
                  if (costCode.phase != null) ...[
                    Icon(Icons.timeline, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      costCode.phase!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (costCode.budgetAmount != null || costCode.actualAmount != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (costCode.budgetAmount != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Budget',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          _formatCurrency(costCode.budgetAmount!),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  if (costCode.actualAmount != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Actual',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          _formatCurrency(costCode.actualAmount!),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  if (costCode.budgetAmount != null && costCode.actualAmount != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Used',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          '${costCode.percentUsed.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getPercentageColor(costCode.percentUsed),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  Widget _buildOfficialJobCostsButton(BuildContext context, String jobId) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Loading official HCSS job costs...'),
              backgroundColor: AppColors.info,
            ),
          );
          
          try {
            final response = await CostCodesService.getJobCosts(jobId);
            
            if (response.isSuccess && mounted) {
              final data = response.data;
              final totalCost = data?['totalCost'] ?? 0;
              final costCodeCosts = data?['costCodeCosts'] ?? [];
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Found ${costCodeCosts.length} cost codes with total cost: \$${totalCost.toStringAsFixed(2)}'),
                  backgroundColor: AppColors.success,
                  duration: const Duration(seconds: 4),
                ),
              );
              
              // Show detailed breakdown in console/debug
              print('=== OFFICIAL HCSS JOB COSTS ===');
              print('Job ID: $jobId');
              print('Total Cost: \$${totalCost.toStringAsFixed(2)}');
              print('Cost Codes: ${costCodeCosts.length}');
              
              for (var i = 0; i < costCodeCosts.length && i < 5; i++) {
                final cc = costCodeCosts[i];
                print('Cost Code ${i + 1}:');
                print('  - Labor Cost: \$${cc['laborCost'] ?? 0}');
                print('  - Labor Hours: ${cc['laborHours'] ?? 0}');
                print('  - Equipment Cost: \$${cc['equipmentCost'] ?? 0}');
                print('  - Equipment Hours: ${cc['equipmentHours'] ?? 0}');
                print('  - Material Cost: \$${cc['materialCost'] ?? 0}');
              }
              
            } else if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(response.error ?? 'Failed to load official HCSS job costs'),
                  backgroundColor: AppColors.danger,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: AppColors.danger,
                ),
              );
            }
          }
        },
        icon: const Icon(Icons.account_balance),
        label: const Text('Load Official HCSS Job Costs'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        ),
      ),
    );
  }

  Widget _buildVoiceNoteButton(BuildContext context) {
    if (isTranscribing) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: null, // Disabled while transcribing
          icon: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.textSecondary),
            ),
          ),
          label: const Text('Transcribing...'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.backgroundSecondary,
            foregroundColor: AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          ),
        ),
      );
    }

    if (isRecording) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _stopRecording,
              icon: const Icon(Icons.stop, color: Colors.white),
              label: const Text('Stop Recording'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          OutlinedButton(
            onPressed: _cancelRecording,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
            child: const Icon(Icons.close),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          ElevatedButton.icon(
            onPressed: _startRecording,
            icon: const Icon(Icons.mic),
            label: const Text('Record Voice Note'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: null, // Test microphone functionality removed
            icon: const Icon(Icons.mic_external_on, size: 18),
            label: const Text('Test Microphone'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              side: BorderSide(color: AppColors.textSecondary.withOpacity(0.3)),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startRecording() async {
    try {
      setState(() {
        isRecording = true;
      });

      // Initialize OpenAI Realtime API if not already connected
      if (!VoiceNoteService.isConnected) {
        final initResult = await VoiceNoteService.initializeRealtimeAPI(
          model: RealtimeConfig.model,
          instructions: {
            'prompt': RealtimeConfig.defaultInstructions,
          },
        );
        
        if (!initResult.isSuccess && mounted) {
          setState(() {
            isRecording = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(initResult.error ?? 'Failed to initialize Realtime API'),
              backgroundColor: AppColors.danger,
            ),
          );
          return;
        }
      }

      // Start real-time recording
      final result = await VoiceNoteService.startRealtimeRecording(
        jobId: widget.job.id,
        noteType: 'general',
        prompt: 'This is a construction job site note about work progress, safety, materials, or equipment.',
      );
      
      if (result.isSuccess && mounted) {
        // Setup streams for real-time updates
        _setupRealtimeStreams();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎤 Real-time recording started - speak now!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      } else if (mounted) {
        setState(() {
          isRecording = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Failed to start recording'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isRecording = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      setState(() {
        isRecording = false;
        isTranscribing = true;
      });

      final result = await VoiceNoteService.stopRealtimeRecording();
      
      if (result.isSuccess && mounted) {
        final finalTranscription = result.data!;
        
        setState(() {
          isTranscribing = false;
        });
        
        // Show final transcription
        if (finalTranscription.isNotEmpty) {
          _showTranscriptionDialog(finalTranscription);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No speech detected. Please try again.'),
              backgroundColor: AppColors.warning,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else if (mounted) {
        setState(() {
          isRecording = false;
          isTranscribing = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Failed to stop recording'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isRecording = false;
          isTranscribing = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _cancelRecording() async {
    try {
      if (VoiceNoteService.isRecording) {
        await VoiceNoteService.stopRealtimeRecording();
      }
      
      setState(() {
        isRecording = false;
        recordingFilePath = null;
        realtimeTranscription = '';
        validationFeedback = '';
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recording cancelled'),
          backgroundColor: AppColors.warning,
        ),
      );
    } catch (e) {
      print('Error cancelling recording: $e');
    }
  }

  /// Setup streams for real-time transcription and validation feedback
  void _setupRealtimeStreams() {
    // Listen for real-time transcription updates
    VoiceNoteService.transcriptionStream.listen((transcription) {
      if (mounted) {
        setState(() {
          realtimeTranscription = transcription;
        });
        
        // Run validation on the transcription
        VoiceNoteService.validateTranscription(transcription);
      }
    });

    // Listen for validation feedback
    VoiceNoteService.validationStream.listen((feedback) {
      if (mounted) {
        setState(() {
          validationFeedback = feedback;
        });
      }
    });

    // Listen for recording state changes
    VoiceNoteService.isRecordingStream.listen((recording) {
      if (mounted && recording != isRecording) {
        setState(() {
          isRecording = recording;
        });
      }
    });
  }

  void _showTranscriptionDialog(String transcription) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Voice Note Transcribed',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Transcription text
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    transcription,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                
                // Real-time validation feedback
                if (validationFeedback.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.info.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: AppColors.info, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            validationFeedback,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                
                // Metadata
                Row(
                  children: [
                    Icon(Icons.mic, color: AppColors.primary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Real-time transcription via OpenAI',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${transcription.split(' ').length} words • Real-time processing',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // TODO: Save the note to the job
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Voice note saved! (Feature coming soon)'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save Note'),
            ),
          ],
        );
      },
    );
  }
}

class _InfoItem {
  final String label;
  final String value;

  _InfoItem(this.label, this.value);
} 