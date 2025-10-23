// File: lib/data/repositories/auth_repository.dart
import '../models/user.dart';
import '../datasources/remote/user_api_service.dart';
import '../datasources/local/auth_local_datasource.dart';

class AuthRepository {
  final UserApiService _userApiService;
  final AuthLocalDataSource _authLocalDataSource;

  AuthRepository({
    UserApiService? userApiService,
    AuthLocalDataSource? authLocalDataSource,
  })  : _userApiService = userApiService ?? UserApiService(),
        _authLocalDataSource = authLocalDataSource ?? AuthLocalDataSource();

  // ... (login, register, fetchAndSaveUserProfile, isTokenValid, getCurrentToken, getCurrentUserId giữ nguyên) ...
  // Phương thức login, register, fetchAndSaveUserProfile đã được cập nhật ở các lượt trước
  // để phù hợp với cấu trúc API của bạn.

  Future<LoginResult> login(LoginRequest loginRequest) async {
    try {
      final loginResult = await _userApiService.login(loginRequest);
      if (loginResult.authenticated && loginResult.token.isNotEmpty) {
        await _authLocalDataSource.saveToken(loginResult.token);
      }
      return loginResult;
    } catch (e) {
      print('AuthRepository: Lỗi đăng nhập - $e');
      rethrow;
    }
  }

  Future<UserProfile> register(RegisterRequest registerRequest) async {
    try {
      final userProfile = await _userApiService.register(registerRequest);
      return userProfile;
    } catch (e) {
      print('AuthRepository: Lỗi đăng ký - $e');
      rethrow;
    }
  }

  Future<UserProfile> fetchAndSaveUserProfile(String token) async {
    try {
      final userProfile = await _userApiService.getUserProfile(token);
      await _authLocalDataSource.saveUserId(userProfile.id);
      await _authLocalDataSource.saveUserEmail(userProfile.email);
      await _authLocalDataSource.saveUserRoles(userProfile.roles);
      return userProfile;
    } catch (e) {
      print('AuthRepository: Lỗi lấy và lưu user profile - $e');
      await _authLocalDataSource.clearAuthData();
      rethrow;
    }
  }

  Future<bool> isTokenValid(String token) async {
    try {
      final introspectResult = await _userApiService.introspectToken(token);
      return introspectResult.valid;
    } catch (e) {
      print('AuthRepository: Lỗi khi kiểm tra token - $e');
      return false;
    }
  }


  // --- CẬP NHẬT PHƯƠNG THỨC NÀY ---
  Future<void> logout() async {
    String? token = await _authLocalDataSource.getToken(); // Lấy token hiện tại trước khi xóa

    try {
      // Bước 1: Xóa dữ liệu xác thực cục bộ (luôn thực hiện)
      await _authLocalDataSource.clearAuthData();
      print('AuthRepository: Đã xóa dữ liệu xác thực cục bộ.');

      // Bước 2: (Tùy chọn nhưng khuyến nghị) Gọi API backend để vô hiệu hóa token
      if (token != null && token.isNotEmpty) {
        try {
          await _userApiService.logoutUser(token);
          print('AuthRepository: Đã gửi yêu cầu đăng xuất token đến server.');
        } catch (e) {
          // Lỗi khi gọi API logout của server không nên ngăn cản việc logout ở client
          print('AuthRepository: Lỗi khi gọi API đăng xuất server: $e. Logout ở client vẫn được thực hiện.');
        }
      } else {
        print('AuthRepository: Không có token để gửi yêu cầu đăng xuất server.');
      }
    } catch (e) {
      // Lỗi khi xóa dữ liệu cục bộ (ít khả năng xảy ra với SharedPreferences)
      print('AuthRepository: Lỗi nghiêm trọng khi xóa dữ liệu cục bộ lúc đăng xuất: $e');
      // Dù có lỗi này, việc logout ở client vẫn nên được coi là đã xảy ra ở mức độ nào đó
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await _authLocalDataSource.getToken();
    if (token == null || token.isEmpty) return false;
    // return await isTokenValid(token); // Có thể kích hoạt lại nếu muốn kiểm tra mỗi lần
    return true;
  }

  Future<String?> getCurrentToken() async {
    return await _authLocalDataSource.getToken();
  }

  Future<String?> getCurrentUserId() async {
    return await _authLocalDataSource.getUserId();
  }
}
