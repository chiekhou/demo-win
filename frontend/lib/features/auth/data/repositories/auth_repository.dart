import '../../../../core/network/api_client.dart';
import '../../../../core/network/token_manager.dart';
import '../../../../core/constants/api_config.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient.instance;
  final TokenManager _tokenManager = TokenManager();

  // Login
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    final data = response.data['data'];
    
    // Save tokens
    await _tokenManager.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );

    // Save user ID
    final user = User.fromJson(data['user']);
    await _tokenManager.saveUserId(user.id);

    return user;
  }

  // Register
  Future<User> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.register,
      data: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        'password_confirmation': password,
        if (phone != null) 'phone': phone,
      },
    );

    final data = response.data['data'];
    
    // Save tokens
    await _tokenManager.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );

    // Save user ID
    final user = User.fromJson(data['user']);
    await _tokenManager.saveUserId(user.id);

    return user;
  }

  // Register Partner
  Future<User> registerPartner({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String companyName,
    String? phone,
    String? registrationNumber,
    String? taxId,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.registerPartner,
      data: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'company_name': companyName,
        if (phone != null) 'phone': phone,
        if (registrationNumber != null) 'registration_number': registrationNumber,
        if (taxId != null) 'tax_id': taxId,
      },
    );

    final data = response.data['data'];
    
    await _tokenManager.saveTokens(
      accessToken: data['access_token'],
      refreshToken: data['refresh_token'],
    );

    final user = User.fromJson(data['user']);
    await _tokenManager.saveUserId(user.id);

    return user;
  }

  // Get Current User
  Future<User?> getCurrentUser() async {
    final isLoggedIn = await _tokenManager.isLoggedIn();
    if (!isLoggedIn) return null;

    try {
      final response = await _apiClient.get(ApiConfig.me);
      return User.fromJson(response.data['data']);
    } catch (e) {
      return null;
    }
  }

  // Update Profile
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? wilayaId,
    String? language,
  }) async {
    final response = await _apiClient.put(
      ApiConfig.updateProfile,
      data: {
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (phone != null) 'phone': phone,
        if (wilayaId != null) 'wilaya_id': wilayaId,
        if (language != null) 'language': language,
      },
    );

    return User.fromJson(response.data['data']);
  }

  // Forgot Password
  Future<void> forgotPassword({required String email}) async {
    await _apiClient.post(
      ApiConfig.forgotPassword,
      data: {'email': email},
    );
  }

  // Reset Password
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await _apiClient.post(
      ApiConfig.resetPassword,
      data: {
        'token': token,
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  // Change Password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _apiClient.post(
      ApiConfig.changePassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPassword,
      },
    );
  }

  // Logout
  Future<void> logout() async {
    try {
      await _apiClient.post(ApiConfig.logout);
    } finally {
      await _tokenManager.clearTokens();
    }
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    return await _tokenManager.isLoggedIn();
  }
}
