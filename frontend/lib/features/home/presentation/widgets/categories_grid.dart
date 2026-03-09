import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../app_router.dart';
import '../../data/models/category_model.dart';

class CategoriesGrid extends StatelessWidget {
  final List<Category>? categories;
  const CategoriesGrid({super.key, this.categories});

  static final List<Map<String, dynamic>> _defaultCategories = [
    {'id': '1', 'name': 'Restaurants', 'icon': Iconsax.coffee, 'color': AppColors.categoryColors[0]},
    {'id': '2', 'name': 'Hôtels', 'icon': Iconsax.building_4, 'color': AppColors.categoryColors[1]},
    {'id': '3', 'name': 'Santé', 'icon': Iconsax.health, 'color': AppColors.categoryColors[2]},
    {'id': '4', 'name': 'Shopping', 'icon': Iconsax.shop, 'color': AppColors.categoryColors[3]},
    {'id': '5', 'name': 'Services', 'icon': Iconsax.setting_2, 'color': AppColors.categoryColors[4]},
    {'id': '6', 'name': 'Éducation', 'icon': Iconsax.book_1, 'color': AppColors.categoryColors[5]},
    {'id': '7', 'name': 'Sport', 'icon': Iconsax.weight, 'color': AppColors.categoryColors[6]},
    {'id': '8', 'name': 'Plus', 'icon': Iconsax.more, 'color': AppColors.grey600},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170, // Reduced height
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM, vertical: AppDimens.paddingS),
        scrollDirection: Axis.horizontal,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppDimens.paddingS,
          crossAxisSpacing: AppDimens.paddingS,
          childAspectRatio: 1.1, // Slightly wider
        ),
        itemCount: categories?.length ?? _defaultCategories.length,
        itemBuilder: (context, index) {
          if (categories != null && categories!.isNotEmpty && index < categories!.length) {
            final cat = categories![index];
            return _CategoryItem(name: cat.name, icon: Iconsax.category, color: AppColors.categoryColors[index % AppColors.categoryColors.length], onTap: () => context.push('${AppRoutes.category.replaceFirst(':id', cat.id)}?name=${cat.name}'));
          }
          final cat = _defaultCategories[index];
          return _CategoryItem(name: cat['name'], icon: cat['icon'], color: cat['color'], onTap: () => context.push('${AppRoutes.category.replaceFirst(':id', cat['id'])}?name=${cat['name']}'));
        },
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CategoryItem({required this.name, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusM),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppDimens.categoryIconSize,
              height: AppDimens.categoryIconSize,
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(AppDimens.radiusS)),
              child: Icon(icon, color: color, size: AppDimens.iconM),
            ),
            const SizedBox(height: AppDimens.paddingS),
            Text(name, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 11), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
