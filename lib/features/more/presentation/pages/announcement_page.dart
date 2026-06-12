import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class AnnouncementPage extends StatefulWidget {
  const AnnouncementPage({super.key});

  @override
  State<AnnouncementPage> createState() => _AnnouncementPageState();
}

class _AnnouncementPageState extends State<AnnouncementPage> {
  final List<Announcement> _announcements = List.from(MockDatabase.announcements);

  void _addAnnouncement(String title, String content, String audience, String status) {
    final newAnn = Announcement(
      id: 'ann_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      content: content,
      publishDate: DateTime.now(),
      targetAudience: audience,
      status: status,
    );
    setState(() {
      _announcements.insert(0, newAnn);
      MockDatabase.announcements.insert(0, newAnn);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(status == 'Published'
            ? 'Broadcasted announcement to $audience successfully.'
            : 'Scheduled announcement broadcast for later.'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcement Center'),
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
                  'Active Broadcast Notices',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                PrimaryButton(
                  text: 'Broadcast Notice',
                  icon: Icons.campaign,
                  onPressed: _showCreateAnnouncementDialog,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),

            if (_announcements.isEmpty)
              const EmptyStateWidget(
                title: 'No Broadcast Notices',
                message: 'Publish announcements to notify staff members.',
                icon: Icons.campaign_outlined,
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _announcements.length,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final ann = _announcements[index];
                  final formattedDate = '${ann.publishDate.day}/${ann.publishDate.month}/${ann.publishDate.year}';

                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ann.title,
                              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: ann.status == 'Published'
                                    ? AppColors.secondaryContainer.withOpacity(0.2)
                                    : AppColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                              child: Text(
                                ann.status,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                  color: ann.status == 'Published'
                                      ? AppColors.onSecondaryContainer
                                      : AppColors.outline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          'Target: ${ann.targetAudience}  •  Posted on $formattedDate',
                          style: TextStyle(fontSize: 11.sp, color: AppColors.outline, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          ann.content,
                          style: TextStyle(fontSize: 13.sp, color: AppColors.textOnSurfaceVariant, height: 1.4),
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

  void _showCreateAnnouncementDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String audience = 'All Staff';
    String status = 'Published';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Text('Compose Broadcast Notice'),
          content: SizedBox(
            width: 420.w,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    labelText: 'Notice Title',
                    hintText: 'e.g. Bio-Attendance Policy Modification',
                    controller: titleController,
                  ),
                  SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    labelText: 'Message Content',
                    hintText: 'Write announcement details here...',
                    controller: contentController,
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: AppDropdown<String>(
                          labelText: 'Target Audience',
                          value: audience,
                          items: const [
                            DropdownMenuItem(value: 'All Staff', child: Text('All Staff')),
                            DropdownMenuItem(value: 'Teachers', child: Text('Teachers Only')),
                            DropdownMenuItem(value: 'Admin', child: Text('Admin Only')),
                          ],
                          onChanged: (val) => setDlgState(() => audience = val!),
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppDropdown<String>(
                          labelText: 'Publish Mode',
                          value: status,
                          items: const [
                            DropdownMenuItem(value: 'Published', child: Text('Publish Now')),
                            DropdownMenuItem(value: 'Scheduled', child: Text('Schedule Later')),
                          ],
                          onChanged: (val) => setDlgState(() => status = val!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty && contentController.text.isNotEmpty) {
                  _addAnnouncement(titleController.text, contentController.text, audience, status);
                  Navigator.pop(context);
                }
              },
              child: const Text('Broadcast'),
            ),
          ],
        ),
      ),
    );
  }
}
