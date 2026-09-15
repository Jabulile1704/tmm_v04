import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/job_provider.dart';
import '../utils/app_colors.dart';
import 'brand_widgets.dart';

class SearchFilters extends StatefulWidget {
  const SearchFilters({super.key});

  @override
  State<SearchFilters> createState() => _SearchFiltersState();
}

class _SearchFiltersState extends State<SearchFilters> {
  final _locationController = TextEditingController();
  final _minSalaryController = TextEditingController();
  final _maxSalaryController = TextEditingController();
  String _selectedJobType = '';

  final List<String> _jobTypes = [
    'full-time',
    'part-time',
    'contract',
    'internship',
  ];

  @override
  void initState() {
    super.initState();
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    _locationController.text = jobProvider.locationFilter;
    _selectedJobType = jobProvider.jobTypeFilter;
    if (jobProvider.minSalary != null) {
      _minSalaryController.text = jobProvider.minSalary!.toInt().toString();
    }
    if (jobProvider.maxSalary != null) {
      _maxSalaryController.text = jobProvider.maxSalary!.toInt().toString();
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _minSalaryController.dispose();
    _maxSalaryController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);

    jobProvider.updateSearchFilters(
      locationFilter: _locationController.text,
      jobTypeFilter: _selectedJobType,
      minSalary: _minSalaryController.text.isNotEmpty
          ? double.tryParse(_minSalaryController.text)
          : null,
      maxSalary: _maxSalaryController.text.isNotEmpty
          ? double.tryParse(_maxSalaryController.text)
          : null,
    );

    jobProvider.fetchJobs();
    Navigator.of(context).pop();
  }

  void _clearFilters() {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    jobProvider.clearFilters();
    jobProvider.fetchJobs();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 36,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Text('Filter jobs', style: textTheme.titleLarge),
                const Spacer(),
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear all'),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Location'),
                  TextField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Bloemfontein',
                      prefixIcon: Icon(CupertinoIcons.location),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _sectionLabel('Job type'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _jobTypes.map((type) {
                      final isSelected = _selectedJobType == type;
                      return ChoiceChip(
                        label: Text(
                          type
                              .split('-')
                              .map((word) =>
                                  word[0].toUpperCase() + word.substring(1))
                              .join(' '),
                        ),
                        selected: isSelected,
                        showCheckmark: false,
                        onSelected: (selected) {
                          setState(() {
                            _selectedJobType = selected ? type : '';
                          });
                        },
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.divider,
                        ),
                        shape: const StadiumBorder(),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  _sectionLabel('Salary range'),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _minSalaryController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Min',
                            prefixText: 'R ',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _maxSalaryController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Max',
                            prefixText: 'R ',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: PrimaryButton(
                label: 'Apply filters',
                onPressed: _applyFilters,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
