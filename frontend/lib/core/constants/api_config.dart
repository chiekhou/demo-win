class ApiConfig {
  ApiConfig._();

  // Base URL - Change this for production
  static const String baseUrl = 'http://10.0.2.2:3000/api/v1'; // Android emulator
  // static const String baseUrl = 'http://localhost:3000/api/v1'; // iOS simulator
  // static const String baseUrl = 'https://api.win-dz.com/api/v1'; // Production

  // Timeouts
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int sendTimeout = 30000; // 30 seconds

  // Endpoints
  static const String auth = '/auth';
  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String registerPartner = '$auth/register/partner';
  static const String refreshToken = '$auth/refresh-token';
  static const String forgotPassword = '$auth/forgot-password';
  static const String resetPassword = '$auth/reset-password';
  static const String verifyEmail = '$auth/verify-email';
  static const String resendVerification = '$auth/resend-verification';
  static const String changePassword = '$auth/change-password';
  static const String me = '$auth/me';
  static const String updateProfile = '$auth/update-profile';
  static const String logout = '$auth/logout';

  // Wilayas & Communes
  static const String wilayas = '/wilayas';
  static String wilayaById(String id) => '$wilayas/$id';
  static String wilayaByCode(String code) => '$wilayas/code/$code';
  static String communesByWilaya(String wilayaId) => '$wilayas/$wilayaId/communes';
  static const String searchWilayas = '$wilayas/search';

  // Categories
  static const String categories = '/categories';
  static String categoryById(String id) => '$categories/$id';
  static String categoryBySlug(String slug) => '$categories/slug/$slug';
  static String subcategoriesByCategory(String categoryId) => '$categories/$categoryId/subcategories';
  static const String searchCategories = '$categories/search';

  // Subcategories
  static const String subcategories = '/subcategories';
  static String subcategoryById(String id) => '$subcategories/$id';
  static String subcategoryBySlug(String slug) => '$subcategories/slug/$slug';

  // Establishments
  static const String establishments = '/establishments';
  static String establishmentById(String id) => '$establishments/$id';
  static String establishmentBySlug(String slug) => '$establishments/slug/$slug';
  static const String featuredEstablishments = '$establishments/featured';
  static const String nearbyEstablishments = '$establishments/nearby';
  static String establishmentsByCategory(String categoryId) => '$establishments/category/$categoryId';
  static String establishmentsByWilaya(String wilayaId) => '$establishments/wilaya/$wilayaId';
  static String establishmentReviews(String id) => '$establishments/$id/reviews';
  static String trackPhone(String id) => '$establishments/$id/track/phone';
  static String trackWhatsApp(String id) => '$establishments/$id/track/whatsapp';

  // Favorites
  static const String favorites = '/favorites';
  static const String favoritesCount = '$favorites/count';
  static const String checkMultipleFavorites = '$favorites/check-multiple';
  static String favoriteById(String establishmentId) => '$favorites/$establishmentId';
  static String toggleFavorite(String establishmentId) => '$favorites/$establishmentId/toggle';
  static String checkFavorite(String establishmentId) => '$favorites/$establishmentId/check';

  // Reviews
  static const String reviews = '/reviews';
  static const String myReviews = '$reviews/me';
  static String reviewById(String id) => '$reviews/$id';
  static String markHelpful(String id) => '$reviews/$id/helpful';
  static String reportReview(String id) => '$reviews/$id/report';

  // Upload
  static const String upload = '/upload';
  static const String uploadAvatar = '$upload/avatar';

  // Partner
  static const String partner = '/partner';
  static const String partnerStats = '$partner/stats';
  static const String partnerEstablishments = '$partner/establishments';
  static String partnerEstablishmentById(String id) => '$partner/establishments/$id';
  static String partnerEstablishmentStatus(String id) => '$partner/establishments/$id/status';
  static String partnerEstablishmentLogo(String id) => '$partner/establishments/$id/logo';
  static String partnerEstablishmentCover(String id) => '$partner/establishments/$id/cover';
  static String partnerEstablishmentGallery(String id) => '$partner/establishments/$id/gallery';
  static String partnerReviewReply(String id) => '$partner/reviews/$id/reply';

  // Admin
  static const String admin = '/admin';
  static const String adminDashboard = '$admin/dashboard';
  static const String adminUsers = '$admin/users';
  static const String adminPartners = '$admin/partners';
  static const String adminPendingPartners = '$admin/partners/pending';
  static const String adminEstablishments = '$admin/establishments';
  static const String adminPendingEstablishments = '$admin/establishments/pending';
  static const String adminReviews = '$admin/reviews';
  static const String adminPendingReviews = '$admin/reviews/pending';
  static const String adminReportedReviews = '$admin/reviews/reported';
}
