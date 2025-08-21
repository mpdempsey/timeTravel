import 'package:flutter/material.dart';
import '../../core/models/cost_code.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class CostCodeDetailsScreen extends StatefulWidget {
  final CostCode costCode;

  const CostCodeDetailsScreen({
    super.key,
    required this.costCode,
  });

  @override
  State<CostCodeDetailsScreen> createState() => _CostCodeDetailsScreenState();
}

class _CostCodeDetailsScreenState extends State<CostCodeDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Cost Code Details',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCostCodeHeader(),
            const SizedBox(height: AppSpacing.lg),
            _buildFinancialOverview(),
            const SizedBox(height: AppSpacing.lg),
            _buildProjectInfo(),
            const SizedBox(height: AppSpacing.lg),
            _buildProgressSection(),
            const SizedBox(height: AppSpacing.lg),
            _buildTimestamps(),
            const SizedBox(height: AppSpacing.lg),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCostCodeHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Text(
                  widget.costCode.code,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: widget.costCode.isActive ? AppColors.success.withOpacity(0.1) : AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: widget.costCode.isActive ? AppColors.success.withOpacity(0.3) : AppColors.danger.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  widget.costCode.isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    color: widget.costCode.isActive ? AppColors.success : AppColors.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.costCode.description,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.costCode.category != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Category: ${widget.costCode.category}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
          if (widget.costCode.phase != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Phase: ${widget.costCode.phase}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFinancialOverview() {
    final budgetAmount = widget.costCode.budgetAmount ?? 0.0;
    final actualAmount = widget.costCode.actualAmount ?? 0.0;
    final remainingAmount = widget.costCode.effectiveRemainingAmount;
    final percentSpent = widget.costCode.percentUsed;
    final budgetVariance = widget.costCode.budgetVariance;
    final cpi = widget.costCode.costPerformanceIndex;

    return Column(
      children: [
        // Main Financial Overview
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance_wallet, color: AppColors.primary, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Financial Overview',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              
              // Primary Financial Metrics
              Row(
                children: [
                  Expanded(
                    child: _buildFinancialCard(
                      'Budget',
                      _formatCurrency(budgetAmount),
                      AppColors.info,
                      Icons.account_balance_wallet,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _buildFinancialCard(
                      'Actual',
                      _formatCurrency(actualAmount),
                      _getSpentColor(percentSpent),
                      Icons.trending_up,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _buildFinancialCard(
                      'Remaining',
                      _formatCurrency(remainingAmount),
                      remainingAmount >= 0 ? AppColors.success : AppColors.danger,
                      Icons.savings,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _buildFinancialCard(
                      'Spent',
                      '${percentSpent.toStringAsFixed(1)}%',
                      _getSpentColor(percentSpent),
                      Icons.percent,
                    ),
                  ),
                ],
              ),
              
              if (budgetAmount > 0) ...[
                const SizedBox(height: AppSpacing.md),
                _buildProgressIndicator('Budget Progress', percentSpent),
              ],
            ],
          ),
        ),
        
        const SizedBox(height: AppSpacing.md),
        
        // Budget Variance Analysis
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    widget.costCode.isOverBudget ? Icons.trending_up : Icons.trending_down,
                    color: widget.costCode.isOverBudget ? AppColors.danger : AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Budget Variance Analysis',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              
              Row(
                children: [
                  Expanded(
                    child: _buildVarianceCard(
                      'Variance Amount',
                      budgetVariance >= 0 ? '+${_formatCurrency(budgetVariance.abs())}' : '-${_formatCurrency(budgetVariance.abs())}',
                      budgetVariance >= 0 ? AppColors.danger : AppColors.success,
                      budgetVariance >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _buildVarianceCard(
                      'Variance %',
                      '${widget.costCode.budgetVariancePercent.toStringAsFixed(1)}%',
                      widget.costCode.budgetVariancePercent >= 0 ? AppColors.danger : AppColors.success,
                      Icons.percent,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.md),
              _buildFinancialHealthIndicator(),
            ],
          ),
        ),
        
        const SizedBox(height: AppSpacing.md),
        
        // Performance Metrics
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.analytics, color: AppColors.primary, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Performance Metrics',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              
              _buildMetricRow('Cost Performance Index (CPI)', cpi, _getCPIColor(cpi)),
              _buildMetricRow('Budget Utilization', '${percentSpent.toStringAsFixed(1)}%', _getSpentColor(percentSpent)),
              _buildMetricRow('Financial Health', widget.costCode.financialHealthStatus, _getHealthColor(widget.costCode.financialHealthStatus)),
              
              if (widget.costCode.unit != null) 
                _buildMetricRow('Unit of Measure', widget.costCode.unit!, AppColors.textSecondary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVarianceCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(String label, double percent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${percent.toStringAsFixed(1)}%',
              style: TextStyle(
                color: _getSpentColor(percent),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (percent / 100).clamp(0.0, 1.0),
            backgroundColor: AppColors.borderLight,
            valueColor: AlwaysStoppedAnimation<Color>(_getSpentColor(percent)),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialHealthIndicator() {
    final healthStatus = widget.costCode.financialHealthStatus;
    final healthColor = _getHealthColor(healthStatus);
    
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: healthColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: healthColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(_getHealthIcon(healthStatus), color: healthColor, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Financial Health',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  healthStatus,
                  style: TextStyle(
                    color: healthColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCPIColor(String cpi) {
    if (cpi == 'N/A') return AppColors.textSecondary;
    final value = double.tryParse(cpi) ?? 0.0;
    if (value >= 1.0) return AppColors.success;
    if (value >= 0.9) return AppColors.warning;
    return AppColors.danger;
  }

  Color _getHealthColor(String healthStatus) {
    if (healthStatus.contains('Critical') || healthStatus.contains('Over Budget')) return AppColors.danger;
    if (healthStatus.contains('At Risk') || healthStatus.contains('Caution')) return AppColors.warning;
    if (healthStatus.contains('On Track') || healthStatus.contains('Good')) return AppColors.success;
    if (healthStatus.contains('Minimal')) return AppColors.info;
    return AppColors.textSecondary;
  }

  IconData _getHealthIcon(String healthStatus) {
    if (healthStatus.contains('Critical')) return Icons.error;
    if (healthStatus.contains('Over Budget')) return Icons.trending_up;
    if (healthStatus.contains('At Risk')) return Icons.warning;
    if (healthStatus.contains('Caution')) return Icons.info;
    if (healthStatus.contains('On Track')) return Icons.check_circle;
    if (healthStatus.contains('Good')) return Icons.thumb_up;
    return Icons.help_outline;
  }

  Widget _buildProjectInfo() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Project Information',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (widget.costCode.jobNumber != null)
            _buildInfoRow('Job Number', widget.costCode.jobNumber!),
          if (widget.costCode.unit != null)
            _buildInfoRow('Unit', widget.costCode.unit!),
          _buildInfoRow('Cost Code ID', widget.costCode.id),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    final budgetAmount = widget.costCode.budgetAmount ?? 0.0;
    final actualAmount = widget.costCode.actualAmount ?? 0.0;
    final percentSpent = budgetAmount > 0 ? (actualAmount / budgetAmount) * 100 : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cost Performance',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(
                _getPerformanceIcon(percentSpent),
                color: _getSpentColor(percentSpent),
                size: 24,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getPerformanceText(percentSpent),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _getPerformanceDescription(percentSpent),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimestamps() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timestamps',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (widget.costCode.createdDate != null)
            _buildInfoRow('Created', _formatDate(widget.costCode.createdDate!)),
          if (widget.costCode.lastModified != null)
            _buildInfoRow('Last Modified', _formatDate(widget.costCode.lastModified!)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              // TODO: Implement edit functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit functionality coming soon')),
              );
            },
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // TODO: Implement export functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Export functionality coming soon')),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('Export'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getSpentColor(double percentSpent) {
    if (percentSpent > 100) return AppColors.danger;
    if (percentSpent > 90) return AppColors.warning;
    if (percentSpent > 75) return AppColors.info;
    return AppColors.success;
  }

  IconData _getPerformanceIcon(double percentSpent) {
    if (percentSpent > 100) return Icons.warning;
    if (percentSpent > 90) return Icons.trending_up;
    if (percentSpent > 75) return Icons.timeline;
    return Icons.check_circle;
  }

  String _getPerformanceText(double percentSpent) {
    if (percentSpent > 100) return 'Over Budget';
    if (percentSpent > 90) return 'Near Budget Limit';
    if (percentSpent > 75) return 'On Track';
    return 'Under Budget';
  }

  String _getPerformanceDescription(double percentSpent) {
    if (percentSpent > 100) return 'Costs have exceeded the allocated budget';
    if (percentSpent > 90) return 'Approaching budget limit, monitor carefully';
    if (percentSpent > 75) return 'Spending is progressing as expected';
    return 'Well within budget parameters';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }
} 