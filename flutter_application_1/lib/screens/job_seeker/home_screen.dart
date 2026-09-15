import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../providers/application_provider.dart';
import '../../models/application_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/brand_tab_bar.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/job_card.dart';
import '../../widgets/search_filters.dart';
import '../../widgets/email_verification_banner.dart';
import '../../widgets/jobs_near_me_button.dart';
import '../../services/notification_service.dart';
import 'interview_prep_screen.dart';

/// Space kept free at the bottom of each tab so content clears the tab bar.
const double _tabBarClearance = 120;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final jobProvider = Provider.of<JobProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      jobProvider.fetchJobs();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: Column(
        children: [
          const EmailVerificationBanner(),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                _HomeTab(searchController: _searchController),
                const _SavedJobsTab(),
                const _ApplicationsTab(),
                const _ProfileTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BrandTabBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BrandTabItem(
            icon: CupertinoIcons.house,
            activeIcon: CupertinoIcons.house_fill,
            label: 'Home',
          ),
          BrandTabItem(
            icon: CupertinoIcons.bookmark,
            activeIcon: CupertinoIcons.bookmark_fill,
            label: 'Saved',
          ),
          BrandTabItem(
            icon: CupertinoIcons.doc_text,
            activeIcon: CupertinoIcons.doc_text_fill,
            label: 'Applications',
          ),
          BrandTabItem(
            icon: CupertinoIcons.person,
            activeIcon: CupertinoIcons.person_fill,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  final TextEditingController searchController;

  const _HomeTab({required this.searchController});

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  // Each tab owns its controller so IndexedStack siblings don't share one
  final _scrollController = ScrollController();

  void _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    jobProvider.updateSearchFilters(searchQuery: query);
    jobProvider.fetchJobs();
  }

  void _showSearchFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SearchFilters(),
    );
  }

  @override
  void dispose() {
    // The search controller is owned by the parent
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            final name =
                                authProvider.currentUser?.fullName ?? 'there';
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${name.split(' ').first} 👋',
                                  style: textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Find your next job in Mangaung',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      const _NotificationBell(),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: widget.searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: _performSearch,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search jobs, companies…',
                            prefixIcon: const Icon(CupertinoIcons.search),
                            suffixIcon: widget.searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(
                                      CupertinoIcons.clear_circled_solid,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      widget.searchController.clear();
                                      setState(() {});
                                    },
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: IconButton.filled(
                          tooltip: 'Filters',
                          onPressed: _showSearchFilters,
                          icon: const Icon(CupertinoIcons.slider_horizontal_3),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const JobsNearMeButton(),
                  const SizedBox(height: 28),
                  Consumer<JobProvider>(
                    builder: (context, jobProvider, child) {
                      return Row(
                        children: [
                          Text('Recent jobs', style: textTheme.titleLarge),
                          const Spacer(),
                          if (!jobProvider.isLoading &&
                              jobProvider.jobs.isNotEmpty)
                            Text(
                              '${jobProvider.jobs.length} open',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
        Consumer<JobProvider>(
          builder: (context, jobProvider, child) {
            if (jobProvider.isLoading) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            if (jobProvider.error != null) {
              return SliverToBoxAdapter(
                child: EmptyState(
                  icon: CupertinoIcons.wifi_exclamationmark,
                  title: 'Could not load jobs',
                  message: 'Check your connection and try again.',
                  action: ElevatedButton(
                    onPressed: () => jobProvider.fetchJobs(),
                    child: const Text('Retry'),
                  ),
                ),
              );
            }

            if (jobProvider.jobs.isEmpty) {
              return const SliverToBoxAdapter(
                child: EmptyState(
                  icon: CupertinoIcons.briefcase,
                  title: 'No jobs found',
                  message: 'Try a different search or clear your filters.',
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: jobProvider.jobs.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final job = jobProvider.jobs[index];
                  return JobCard(
                    job: job,
                    onTap: () => context.go('/job/${job.id}'),
                    userLatitude: jobProvider.userLatitude,
                    userLongitude: jobProvider.userLongitude,
                  );
                },
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: _tabBarClearance)),
      ],
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;

    Widget bell(int unreadCount) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.go('/notifications'),
            icon: const Icon(CupertinoIcons.bell),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.textPrimary,
              fixedSize: const Size(48, 48),
              side: const BorderSide(color: AppColors.divider),
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: Text(
                  unreadCount > 9 ? '9+' : '$unreadCount',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    if (user == null) return bell(0);

    return StreamBuilder<int>(
      stream: NotificationService.getUnreadCount(user.id),
      builder: (context, snapshot) => bell(snapshot.data ?? 0),
    );
  }
}

class _SavedJobsTab extends StatefulWidget {
  const _SavedJobsTab();

  @override
  State<_SavedJobsTab> createState() => _SavedJobsTabState();
}

class _SavedJobsTabState extends State<_SavedJobsTab> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jobProvider = Provider.of<JobProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        jobProvider.fetchSavedJobs(authProvider.currentUser!.id);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        const SliverAppBar.large(title: Text('Saved Jobs')),
        Consumer<JobProvider>(
          builder: (context, jobProvider, child) {
            if (jobProvider.isLoading) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (jobProvider.savedJobs.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(bottom: _tabBarClearance),
                  child: EmptyState(
                    icon: CupertinoIcons.bookmark,
                    title: 'No saved jobs yet',
                    message:
                        "Save jobs you're interested in to view them here",
                  ),
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: jobProvider.savedJobs.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final job = jobProvider.savedJobs[index];
                  return JobCard(
                    job: job,
                    onTap: () => context.go('/job/${job.id}'),
                  );
                },
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: _tabBarClearance)),
      ],
    );
  }
}

class _ApplicationsTab extends StatefulWidget {
  const _ApplicationsTab();

  @override
  State<_ApplicationsTab> createState() => _ApplicationsTabState();
}

class _ApplicationsTabState extends State<_ApplicationsTab> {
  final _scrollController = ScrollController();

  String _selectedStatus = 'all'; // Filter state

  static const _statusFilters = {
    'all': 'All',
    'pending': 'Pending',
    'shortlisted': 'Shortlisted',
    'rejected': 'Rejected',
    'hired': 'Hired',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final applicationProvider =
          Provider.of<ApplicationProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        applicationProvider.fetchMyApplications(authProvider.currentUser!.id);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<ApplicationModel> _filterApplications(
      List<ApplicationModel> applications) {
    if (_selectedStatus == 'all') {
      return applications;
    }
    return applications.where((app) => app.status == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        const SliverAppBar.large(title: Text('My Applications')),
        Consumer<ApplicationProvider>(
          builder: (context, applicationProvider, child) {
            if (applicationProvider.isLoading) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (applicationProvider.myApplications.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(bottom: _tabBarClearance),
                  child: EmptyState(
                    icon: CupertinoIcons.doc_text,
                    title: 'No applications yet',
                    message:
                        'Start applying to jobs to see your applications here',
                  ),
                ),
              );
            }

            final filteredApplications =
                _filterApplications(applicationProvider.myApplications);

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _statusFilters.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final entry =
                                _statusFilters.entries.elementAt(index);
                            final selected = _selectedStatus == entry.key;
                            return ChoiceChip(
                              label: Text(entry.value),
                              selected: selected,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _selectedStatus = entry.key),
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                              selectedColor: AppColors.primary,
                              backgroundColor: AppColors.surface,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.divider,
                              ),
                              shape: const StadiumBorder(),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                        child: Text(
                          '${filteredApplications.length} ${filteredApplications.length == 1 ? 'application' : 'applications'}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (filteredApplications.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: _tabBarClearance),
                      child: EmptyState(
                        icon: CupertinoIcons.search,
                        title:
                            'No ${_selectedStatus == 'all' ? '' : '$_selectedStatus '}applications found',
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.separated(
                      itemCount: filteredApplications.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final application = filteredApplications[index];
                        return _ApplicationCard(
                          application: application,
                          onTap: () =>
                              context.push('/application/${application.id}'),
                          onWithdraw: () => _showWithdrawDialog(application),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: _tabBarClearance)),
      ],
    );
  }

  void _showWithdrawDialog(ApplicationModel application) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Withdraw application'),
        content: const Text(
          'Are you sure you want to withdraw this application? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              // Read everything from the tab's context before awaiting,
              // since the dialog's context is gone once it closes
              final applicationProvider =
                  Provider.of<ApplicationProvider>(context, listen: false);
              final authProvider =
                  Provider.of<AuthProvider>(context, listen: false);
              final messenger = ScaffoldMessenger.of(context);

              final error = await applicationProvider.withdrawApplication(
                application.id,
              );
              if (error != null) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(error),
                    backgroundColor: AppColors.error,
                  ),
                );
              } else if (authProvider.currentUser != null) {
                applicationProvider
                    .fetchMyApplications(authProvider.currentUser!.id);
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.application,
    required this.onTap,
    required this.onWithdraw,
  });

  final ApplicationModel application;
  final VoidCallback onTap;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final color = application.statusColor;
    final canWithdraw = application.status == 'pending' ||
        application.status == 'shortlisted';

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_statusIcon(application.status),
                    color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.jobTitle ?? 'Job Application',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (application.companyName != null)
                      Text(
                        application.companyName!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            application.statusDisplayName,
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          CupertinoIcons.calendar,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM dd').format(application.appliedAt),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (canWithdraw)
                IconButton(
                  tooltip: 'Withdraw application',
                  onPressed: onWithdraw,
                  icon: const Icon(
                    CupertinoIcons.xmark_circle,
                    color: AppColors.error,
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(
                    CupertinoIcons.chevron_right,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _statusIcon(String status) {
    switch (status) {
      case 'pending':
        return CupertinoIcons.clock;
      case 'shortlisted':
        return CupertinoIcons.star_fill;
      case 'rejected':
        return CupertinoIcons.xmark;
      case 'hired':
        return CupertinoIcons.checkmark_seal_fill;
      default:
        return CupertinoIcons.info;
    }
  }
}

class _ProfileTab extends StatefulWidget {
  const _ProfileTab();

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverAppBar.large(
          title: const Text('Profile'),
          actions: [
            IconButton(
              tooltip: 'Edit profile',
              onPressed: () => context.go('/profile'),
              icon: const Icon(CupertinoIcons.pencil),
            ),
            const SizedBox(width: 8),
          ],
        ),
        Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            final user = authProvider.currentUser;
            if (user == null) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('No user data')),
              );
            }

            final textTheme = Theme.of(context).textTheme;

            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.list(
                children: [
                  BrandCard(
                    child: Row(
                      children: [
                        _Avatar(
                          name: user.fullName,
                          imageUrl: user.profilePictureUrl,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: textTheme.titleLarge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.limeSoft,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Job Seeker',
                                  style: TextStyle(
                                    color: AppColors.limeDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user.bio != null && user.bio!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    BrandCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('About', style: textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(
                            user.bio!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (user.skills != null && user.skills!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    BrandCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Skills', style: textTheme.titleMedium),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: user.skills!
                                .map(
                                  (skill) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      skill,
                                      style: const TextStyle(
                                        color: AppColors.primaryDark,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _SettingsGroup(
                    children: [
                      _SettingsRow(
                        icon: CupertinoIcons.person_crop_circle,
                        label: 'Edit profile',
                        onTap: () => context.go('/profile'),
                      ),
                      _SettingsRow(
                        icon: CupertinoIcons.book,
                        label: 'Interview preparation',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const InterviewPrepScreen(),
                          ),
                        ),
                      ),
                      _SettingsRow(
                        icon: CupertinoIcons.bell,
                        label: 'Notifications',
                        onTap: () => context.go('/notifications'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsGroup(
                    children: [
                      _SettingsRow(
                        icon: CupertinoIcons.square_arrow_right,
                        label: 'Sign out',
                        destructive: true,
                        onTap: () async {
                          await authProvider.signOut();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: _tabBarClearance)),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.imageUrl});

  final String name;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.lime],
        ),
      ),
      child: CircleAvatar(
        radius: 34,
        backgroundColor: AppColors.surface,
        child: CircleAvatar(
          radius: 31,
          backgroundColor: AppColors.primarySoft,
          backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
          child: imageUrl == null
              ? Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// iOS-style grouped list of rows.
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 60),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final accent = destructive ? AppColors.error : AppColors.primary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: destructive ? AppColors.error : AppColors.textPrimary,
                ),
              ),
            ),
            if (!destructive)
              const Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}
