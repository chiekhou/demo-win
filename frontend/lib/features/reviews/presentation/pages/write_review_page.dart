import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_text_field.dart';

class WriteReviewPage extends StatefulWidget {
  final String establishmentId;
  final String? establishmentName;

  const WriteReviewPage({
    super.key,
    required this.establishmentId,
    this.establishmentName,
  });

  @override
  State<WriteReviewPage> createState() => _WriteReviewPageState();
}

class _WriteReviewPageState extends State<WriteReviewPage> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  double _rating = 0;
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitReview() {
    if (_formKey.currentState!.validate() && _rating > 0) {
      setState(() => _isLoading = true);
      
      // TODO: Submit review to API
      Future.delayed(const Duration(seconds: 1), () {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Avis envoyé ! Il sera publié après modération.'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      });
    } else if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez donner une note'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.writeReview),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Establishment name
              if (widget.establishmentName != null) ...[
                Text(
                  widget.establishmentName!,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppDimens.paddingL),
              ],

              // Rating
              Text(
                AppStrings.rating,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppDimens.paddingS),
              Center(
                child: RatingBar.builder(
                  initialRating: _rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: false,
                  itemCount: 5,
                  itemSize: 48,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                  itemBuilder: (context, _) => const Icon(
                    Icons.star_rounded,
                    color: AppColors.starFilled,
                  ),
                  unratedColor: AppColors.grey300,
                  onRatingUpdate: (rating) {
                    setState(() => _rating = rating);
                  },
                ),
              ),
              const SizedBox(height: AppDimens.paddingS),
              Center(
                child: Text(
                  _getRatingLabel(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey600,
                      ),
                ),
              ),
              const SizedBox(height: AppDimens.paddingL),

              // Comment
              CustomTextField(
                controller: _commentController,
                label: AppStrings.yourReview,
                hint: AppStrings.reviewHint,
                maxLines: 5,
                maxLength: 2000,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le commentaire est requis';
                  }
                  if (value.length < 10) {
                    return 'Minimum 10 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimens.paddingL),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitReview,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text(AppStrings.submitReview),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRatingLabel() {
    switch (_rating.toInt()) {
      case 1:
        return 'Très mauvais';
      case 2:
        return 'Mauvais';
      case 3:
        return 'Moyen';
      case 4:
        return 'Bon';
      case 5:
        return 'Excellent';
      default:
        return 'Touchez pour noter';
    }
  }
}
