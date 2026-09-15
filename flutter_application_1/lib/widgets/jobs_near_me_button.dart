import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../providers/job_provider.dart';
import '../utils/app_colors.dart';

class JobsNearMeButton extends StatefulWidget {
  const JobsNearMeButton({super.key});

  @override
  State<JobsNearMeButton> createState() => _JobsNearMeButtonState();
}

class _JobsNearMeButtonState extends State<JobsNearMeButton> {
  bool _isLoading = false;

  Future<void> _findJobsNearMe() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      // Check and request location permission
      bool hasPermission =
          await LocationService.handleLocationPermission(context);

      if (!hasPermission) {
        setState(() => _isLoading = false);
        return;
      }

      // Get current location
      Position? position = await LocationService.getCurrentLocation();

      if (position == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to get your location. Please try again.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Update job provider with user location
      if (mounted) {
        final jobProvider = context.read<JobProvider>();
        await jobProvider.setUserLocation(
          position.latitude,
          position.longitude,
        );

        // Fetch jobs with location filtering
        await jobProvider.fetchJobs();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Found ${jobProvider.jobs.length} jobs near you',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error finding jobs near me: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _isLoading ? null : _findJobsNearMe,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.limeSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.limeDark,
                        ),
                      )
                    : const Icon(
                        CupertinoIcons.location_fill,
                        color: AppColors.limeDark,
                        size: 22,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLoading ? 'Finding jobs near you…' : 'Jobs near me',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Use your location to find nearby work',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                CupertinoIcons.chevron_right,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
