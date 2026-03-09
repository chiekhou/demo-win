import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../home/presentation/widgets/search_bar_widget.dart';

class SearchPage extends StatefulWidget {
  final String? initialQuery;
  final String? categoryId;
  final String? wilayaId;

  const SearchPage({
    super.key,
    this.initialQuery,
    this.categoryId,
    this.wilayaId,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      _search(widget.initialQuery!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    // TODO: Implement actual search
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isLoading = false;
        _results = []; // Will be filled with API data
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text(AppStrings.search),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppDimens.paddingM),
            child: SearchBarWidget(
              controller: _searchController,
              autofocus: widget.initialQuery == null,
              onSubmitted: _search,
            ),
          ),

          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM),
            child: Row(
              children: [
                _FilterChip(label: 'Catégorie', onTap: () {}),
                const SizedBox(width: AppDimens.paddingS),
                _FilterChip(label: 'Wilaya', onTap: () {}),
                const SizedBox(width: AppDimens.paddingS),
                _FilterChip(label: 'Note', onTap: () {}),
                const SizedBox(width: AppDimens.paddingS),
                _FilterChip(label: 'Prix', onTap: () {}),
              ],
            ),
          ),

          const SizedBox(height: AppDimens.paddingM),

          // Results
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGreen,
                    ),
                  )
                : _results.isEmpty
                    ? _buildEmptyState()
                    : _buildResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.search_normal_1,
            size: 64,
            color: AppColors.grey400,
          ),
          const SizedBox(height: AppDimens.paddingM),
          Text(
            'Recherchez un établissement',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.grey600,
                ),
          ),
          const SizedBox(height: AppDimens.paddingS),
          Text(
            'Restaurant, hôtel, pharmacie...',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.grey500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        return const SizedBox(); // Will be replaced with actual cards
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  const _FilterChip({
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.paddingM,
          vertical: AppDimens.paddingS,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGreen : AppColors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusRound),
          border: Border.all(
            color: isSelected ? AppColors.primaryGreen : AppColors.grey300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected ? AppColors.white : AppColors.grey700,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(width: AppDimens.paddingXS),
            Icon(
              Iconsax.arrow_down_1,
              size: 14,
              color: isSelected ? AppColors.white : AppColors.grey500,
            ),
          ],
        ),
      ),
    );
  }
}
