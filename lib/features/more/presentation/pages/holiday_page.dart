import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class HolidayPage extends StatefulWidget {
  const HolidayPage({super.key});

  @override
  State<HolidayPage> createState() => _HolidayPageState();
}

class _HolidayPageState extends State<HolidayPage> {
  final List<Holiday> _holidays = List.from(MockDatabase.holidays);

  void _addHoliday(String name, DateTime date, String type) {
    final newHoliday = Holiday(
      id: 'hol_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      date: date,
      type: type,
    );
    setState(() {
      _holidays.add(newHoliday);
      MockDatabase.holidays.add(newHoliday);
    });
  }

  void _deleteHoliday(String id) {
    setState(() {
      _holidays.removeWhere((h) => h.id == id);
      MockDatabase.holidays.removeWhere((h) => h.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    // Sort by date closest to today
    _holidays.sort((a, b) => a.date.compareTo(b.date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Holiday Management'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/more'),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Academic Calendar Breaks',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                PrimaryButton(
                  text: 'Add Holiday',
                  icon: Icons.add,
                  onPressed: _showAddHolidayDialog,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),

            if (_holidays.isEmpty)
              const EmptyStateWidget(
                title: 'No Holidays Configured',
                message: 'Click Add Holiday to insert custom calendar breaks.',
                icon: Icons.beach_access,
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _holidays.length,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final hol = _holidays[index];
                  final formattedDate = '${hol.date.day}/${hol.date.month}/${hol.date.year}';

                  return AppCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                color: hol.type == 'National'
                                    ? AppColors.errorContainer.withOpacity(0.3)
                                    : AppColors.secondaryContainer.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.beach_access,
                                color: hol.type == 'National' ? AppColors.error : AppColors.onSecondaryContainer,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: AppSpacing.md),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hol.name,
                                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                                Text(
                                  '${hol.type} Holiday  •  $formattedDate',
                                  style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.error),
                          onPressed: () => _deleteHoliday(hol.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAddHolidayDialog() {
    final nameController = TextEditingController();
    DateTime date = DateTime.now();
    String type = 'Academic';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Text('Add Custom Holiday'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                labelText: 'Holiday Name',
                hintText: 'e.g. Winter Break',
                controller: nameController,
              ),
              SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Select Date:', style: TextStyle(fontWeight: FontWeight.bold)),
                  OutlinedButton(
                    onPressed: () async {
                      final selected = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (selected != null) setDlgState(() => date = selected);
                    },
                    child: Text('${date.day}/${date.month}/${date.year}'),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              AppDropdown<String>(
                labelText: 'Holiday Type',
                value: type,
                items: const [
                  DropdownMenuItem(value: 'Academic', child: Text('Academic Break')),
                  DropdownMenuItem(value: 'National', child: Text('National Holiday')),
                  DropdownMenuItem(value: 'Custom', child: Text('Custom Break')),
                ],
                onChanged: (val) => setDlgState(() => type = val!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  _addHoliday(nameController.text, date, type);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
