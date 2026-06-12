import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _storage = const FlutterSecureStorage();
  String _currentRole = 'Super Admin';
  late final TextEditingController _overtimeController;
  late final TextEditingController _latePenaltyController;
  late final TextEditingController _leaveDeductionController;

  @override
  void initState() {
    super.initState();
    _loadCurrentRole();
    _overtimeController = TextEditingController(text: MockDatabase.overtimeRate.toString());
    _latePenaltyController = TextEditingController(text: MockDatabase.latePenalty.toString());
    _leaveDeductionController = TextEditingController(text: MockDatabase.leaveDeductionRate.toString());
  }

  void _loadCurrentRole() async {
    final role = await _storage.read(key: 'auth_role') ?? 'Super Admin';
    setState(() => _currentRole = role);
  }

  void _changeRole(String newRole) async {
    await _storage.write(key: 'auth_role', value: newRole);
    setState(() => _currentRole = newRole);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Simulating role: $newRole'),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  void _saveGlobalRules() {
    final ovRate = double.tryParse(_overtimeController.text);
    final penalty = double.tryParse(_latePenaltyController.text);
    final deduction = double.tryParse(_leaveDeductionController.text);

    if (ovRate != null && penalty != null && deduction != null) {
      setState(() {
        MockDatabase.overtimeRate = ovRate;
        MockDatabase.latePenalty = penalty;
        MockDatabase.leaveDeductionRate = deduction;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Global rules updated successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/more'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
          ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'System Settings',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'Configure global parameters, rules, and simulate security roles.',
              style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
            ),
            SizedBox(height: AppSpacing.lg),

            ResponsiveLayout(
              mobile: Column(
                children: [
                  _buildRoleSwitcher(context),
                  SizedBox(height: AppSpacing.lg),
                  _buildRulesConfig(context),
                ],
              ),
              desktop: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: _buildRoleSwitcher(context),
                  ),
                  SizedBox(width: AppSpacing.gutter),
                  Expanded(
                    flex: 6,
                    child: _buildRulesConfig(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildRoleSwitcher(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.admin_panel_settings_outlined, color: AppColors.secondary, size: 28.sp),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Role-Based Access Control',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Select a security role to simulate page restrict policies.',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
          ),
          SizedBox(height: AppSpacing.lg),
          _buildRoleRadio('Super Admin', 'Full systemic configuration and CRUD access across all multi-branch units.'),
          const Divider(),
          _buildRoleRadio('Admin', 'Primary branch operations, leave processing, announcements, and payroll review.'),
          const Divider(),
          _buildRoleRadio('HR', 'Directory logs audits, attendance adjustments, and leaves overview.'),
          const Divider(),
          _buildRoleRadio('Branch Manager', 'Single campus operations, shifts management, and clock records inspection.'),
        ],
      ),
    );
  }

  Widget _buildRoleRadio(String role, String description) {
    final isSelected = _currentRole == role;

    return InkWell(
      onTap: () => _changeRole(role),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio<String>(
              value: role,
              groupValue: _currentRole,
              activeColor: AppColors.secondary,
              onChanged: (val) {
                if (val != null) _changeRole(val);
              },
            ),
            SizedBox(width: AppSpacing.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.secondary : AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRulesConfig(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rule_folder_outlined, color: AppColors.secondary, size: 28.sp),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Global Calculation Rules',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Enforce institutional thresholds for payroll allowances and penalties.',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
          ),
          SizedBox(height: AppSpacing.lg),
          AppTextField(
            labelText: 'Overtime Rate Multiplier',
            controller: _overtimeController,
            hintText: 'e.g. 1.5',
            prefixIcon: Icons.timer_outlined,
          ),
          SizedBox(height: AppSpacing.sm),
          AppTextField(
            labelText: 'Late Clock In Penalty (Flat Amount \$)',
            controller: _latePenaltyController,
            hintText: 'e.g. 15.00',
            prefixIcon: Icons.money_off_csred_outlined,
          ),
          SizedBox(height: AppSpacing.sm),
          AppTextField(
            labelText: 'Unpaid Leave Daily Deduction (Flat Amount \$)',
            controller: _leaveDeductionController,
            hintText: 'e.g. 50.00',
            prefixIcon: Icons.no_accounts_outlined,
          ),
          SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              text: 'Save Global Rules',
              onPressed: _saveGlobalRules,
            ),
          ),
        ],
      ),
    );
  }
}
