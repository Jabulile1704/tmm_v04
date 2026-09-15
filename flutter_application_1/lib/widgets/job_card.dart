import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/job_model.dart';
import '../utils/app_colors.dart';

class JobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback? onTap;
  final bool showSaveButton;
  final double? userLatitude;
  final double? userLongitude;

  const JobCard({
    super.key,
    required this.job,
    this.onTap,
    this.showSaveButton = true,
    this.userLatitude,
    this.userLongitude,
  });

  @override
  Widget build(BuildContext context) {
    final distance = userLatitude != null && userLongitude != null
        ? job.distanceFromLocation(userLatitude, userLongitude)
        : null;
    final deadline = job.applicationDeadline;
    final deadlineSoon = deadline != null && _isDeadlineSoon(deadline);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CompanyLogo(url: job.companyLogo),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (job.companyName != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  job.companyName!,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (job.isEmployerVerified == true)
                                const Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Tooltip(
                                    message: 'Verified Employer',
                                    child: Icon(
                                      CupertinoIcons.checkmark_seal_fill,
                                      size: 15,
                                      color: AppColors.limeDark,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (showSaveButton)
                    IconButton(
                      tooltip: 'Save job',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        CupertinoIcons.bookmark,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        // TODO: Implement save functionality
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _DetailChip(
                    icon: CupertinoIcons.location,
                    label: job.location,
                  ),
                  _DetailChip(
                    icon: CupertinoIcons.briefcase,
                    label: job.formattedJobType,
                  ),
                  if (distance != null)
                    _DetailChip(
                      icon: CupertinoIcons.location_fill,
                      label: '${distance.toStringAsFixed(1)} km',
                      background: AppColors.limeSoft,
                      foreground: AppColors.limeDark,
                    ),
                ],
              ),
              if (job.salaryMin != null || job.salaryMax != null) ...[
                const SizedBox(height: 12),
                Text(
                  job.salaryRange,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                job.description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    CupertinoIcons.clock,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Posted ${_getTimeAgo(job.createdAt)}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  if (deadline != null) ...[
                    Icon(
                      CupertinoIcons.calendar,
                      size: 13,
                      color:
                          deadlineSoon ? AppColors.error : AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Closes ${DateFormat('MMM dd').format(deadline)}',
                      style: TextStyle(
                        color: deadlineSoon
                            ? AppColors.error
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight:
                            deadlineSoon ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else {
      return 'just now';
    }
  }

  static bool _isDeadlineSoon(DateTime deadline) {
    return deadline.difference(DateTime.now()).inDays <= 3;
  }
}

class _CompanyLogo extends StatelessWidget {
  const _CompanyLogo({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const placeholder = Icon(
      CupertinoIcons.building_2_fill,
      color: AppColors.primary,
      size: 22,
    );

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: url != null
          ? Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => placeholder,
            )
          : placeholder,
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    this.background = AppColors.background,
    this.foreground = AppColors.textSecondary,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
