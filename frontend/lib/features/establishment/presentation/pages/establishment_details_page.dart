import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../app_router.dart';
import '../../../../shared/widgets/loading_overlay.dart';

class EstablishmentDetailsPage extends StatefulWidget {
  final String? establishmentId;
  final String? slug;

  const EstablishmentDetailsPage({
    super.key,
    this.establishmentId,
    this.slug,
  });

  @override
  State<EstablishmentDetailsPage> createState() => _EstablishmentDetailsPageState();
}

class _EstablishmentDetailsPageState extends State<EstablishmentDetailsPage> {
  bool _isLoading = true;
  bool _isFavorite = false;

  // Temporary mock data
  final Map<String, dynamic> _establishment = {
    'id': '1',
    'name': 'Restaurant El Djenina',
    'name_ar': 'مطعم الجنينة',
    'category': 'Restaurant',
    'rating': 4.8,
    'reviews': 234,
    'address': '123 Rue Didouche Mourad, Alger Centre',
    'phone': '0551234567',
    'whatsapp': '0551234567',
    'email': 'contact@eldjenina.dz',
    'website': 'https://eldjenina.dz',
    'description': 'Restaurant traditionnel algérien proposant les meilleures spécialités locales. Couscous, chorba, tajine et bien plus encore dans une ambiance familiale et chaleureuse.',
    'is_verified': true,
    'is_open': true,
    'price_range': '\$\$',
    'images': [
      'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
      'https://images.unsplash.com/photo-1552566626-52f8b828add9?w=800',
      'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800',
    ],
    'services': ['Wifi gratuit', 'Parking', 'Climatisation', 'Terrasse'],
    'opening_hours': {
      'monday': {'open': '11:00', 'close': '23:00'},
      'tuesday': {'open': '11:00', 'close': '23:00'},
      'wednesday': {'open': '11:00', 'close': '23:00'},
      'thursday': {'open': '11:00', 'close': '23:00'},
      'friday': {'open': '14:00', 'close': '23:00'},
      'saturday': {'open': '11:00', 'close': '23:00'},
      'sunday': {'open': '11:00', 'close': '23:00'},
    },
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryGreen),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          _buildSliverAppBar(),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppDimens.paddingL),
                  _buildActionButtons(),
                  const SizedBox(height: AppDimens.paddingL),
                  _buildDescription(),
                  const SizedBox(height: AppDimens.paddingL),
                  _buildServices(),
                  const SizedBox(height: AppDimens.paddingL),
                  _buildOpeningHours(),
                  const SizedBox(height: AppDimens.paddingL),
                  _buildContact(),
                  const SizedBox(height: AppDimens.paddingL),
                  _buildReviewsSection(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomBar(),
    );
  }

  Widget _buildSliverAppBar() {
    final images = _establishment['images'] as List<String>;
    
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: AppColors.white,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(Iconsax.arrow_left, color: AppColors.grey900),
        ),
        onPressed: () => context.pop(),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Iconsax.share, color: AppColors.grey900),
          ),
          onPressed: () {},
        ),
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isFavorite ? Iconsax.heart5 : Iconsax.heart,
              color: _isFavorite ? AppColors.primaryRed : AppColors.grey900,
            ),
          ),
          onPressed: () {
            setState(() => _isFavorite = !_isFavorite);
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: PageView.builder(
          itemCount: images.length,
          itemBuilder: (context, index) {
            return Image.network(
              images[index],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppColors.grey200,
                  child: const Icon(Iconsax.image, size: 48, color: AppColors.grey400),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category & Status
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingS,
                vertical: AppDimens.paddingXS,
              ),
              decoration: BoxDecoration(
                color: AppColors.greenSurface,
                borderRadius: BorderRadius.circular(AppDimens.radiusS),
              ),
              child: Text(
                _establishment['category'],
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(width: AppDimens.paddingS),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingS,
                vertical: AppDimens.paddingXS,
              ),
              decoration: BoxDecoration(
                color: _establishment['is_open'] 
                    ? AppColors.successLight 
                    : AppColors.errorLight,
                borderRadius: BorderRadius.circular(AppDimens.radiusS),
              ),
              child: Text(
                _establishment['is_open'] ? AppStrings.openNow : AppStrings.closedNow,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _establishment['is_open'] 
                          ? AppColors.success 
                          : AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.paddingM),

        // Name
        Row(
          children: [
            Expanded(
              child: Text(
                _establishment['name'],
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            if (_establishment['is_verified'])
              const Icon(Iconsax.verify5, color: AppColors.primaryGreen, size: 24),
          ],
        ),
        const SizedBox(height: AppDimens.paddingS),

        // Address
        Row(
          children: [
            const Icon(Iconsax.location, size: 16, color: AppColors.grey500),
            const SizedBox(width: AppDimens.paddingXS),
            Expanded(
              child: Text(
                _establishment['address'],
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.paddingS),

        // Rating
        Row(
          children: [
            const Icon(Icons.star_rounded, size: 20, color: AppColors.starFilled),
            const SizedBox(width: AppDimens.paddingXS),
            Text(
              _establishment['rating'].toString(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(width: AppDimens.paddingXS),
            Text(
              '(${_establishment['reviews']} avis)',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey500,
                  ),
            ),
            const SizedBox(width: AppDimens.paddingM),
            Text(
              _establishment['price_range'],
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Iconsax.call,
            label: AppStrings.call,
            color: AppColors.primaryGreen,
            onTap: () => _launchPhone(_establishment['phone']),
          ),
        ),
        const SizedBox(width: AppDimens.paddingM),
        Expanded(
          child: _ActionButton(
            icon: Iconsax.message,
            label: AppStrings.whatsapp,
            color: const Color(0xFF25D366),
            onTap: () => _launchWhatsApp(_establishment['whatsapp']),
          ),
        ),
        const SizedBox(width: AppDimens.paddingM),
        Expanded(
          child: _ActionButton(
            icon: Iconsax.location,
            label: AppStrings.directions,
            color: AppColors.info,
            onTap: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.about, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppDimens.paddingS),
        Text(
          _establishment['description'],
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.grey700,
                height: 1.5,
              ),
        ),
      ],
    );
  }

  Widget _buildServices() {
    final services = _establishment['services'] as List<String>;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.services, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppDimens.paddingS),
        Wrap(
          spacing: AppDimens.paddingS,
          runSpacing: AppDimens.paddingS,
          children: services.map((service) {
            return Chip(
              label: Text(service),
              backgroundColor: AppColors.grey100,
              side: BorderSide.none,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOpeningHours() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.openingHours, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppDimens.paddingS),
        Container(
          padding: const EdgeInsets.all(AppDimens.paddingM),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            children: [
              _buildDayRow('Lundi', '11:00 - 23:00'),
              _buildDayRow('Mardi', '11:00 - 23:00'),
              _buildDayRow('Mercredi', '11:00 - 23:00'),
              _buildDayRow('Jeudi', '11:00 - 23:00'),
              _buildDayRow('Vendredi', '14:00 - 23:00'),
              _buildDayRow('Samedi', '11:00 - 23:00'),
              _buildDayRow('Dimanche', '11:00 - 23:00', isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDayRow(String day, String hours, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingS),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(day, style: Theme.of(context).textTheme.bodyMedium),
              Text(hours, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1),
      ],
    );
  }

  Widget _buildContact() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.contact, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppDimens.paddingS),
        _buildContactRow(Iconsax.call, _establishment['phone']),
        _buildContactRow(Iconsax.sms, _establishment['email']),
        _buildContactRow(Iconsax.global, _establishment['website']),
      ],
    );
  }

  Widget _buildContactRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingS),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.grey500),
          const SizedBox(width: AppDimens.paddingM),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStrings.reviews, style: Theme.of(context).textTheme.titleMedium),
            TextButton(
              onPressed: () {},
              child: const Text(AppStrings.seeAll),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.paddingS),
        // Reviews will be loaded here
        Center(
          child: Text(
            'Chargement des avis...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.grey500),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () {
            context.push(
              AppRoutes.writeReview.replaceFirst(':establishmentId', _establishment['id']),
            );
          },
          child: const Text(AppStrings.writeReview),
        ),
      ),
    );
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchWhatsApp(String phone) async {
    final uri = Uri.parse('https://wa.me/213${phone.substring(1)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingM),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppDimens.radiusM),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: AppDimens.paddingXS),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
