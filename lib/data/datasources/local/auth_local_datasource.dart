// File: lib/data/datasources/local/auth_local_datasource.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // Để mã hóa và giải mã JSON

// QUAN TRỌNG: Đảm bảo bạn đã import UserProfile model
// Đường dẫn này có thể cần điều chỉnh tùy theo vị trí file user_profile.dart hoặc user.dart của bạn
import '../../models/user.dart'; // Giả sử UserProfile được định nghĩa trong user.dart
// Hoặc import '../../models/user_profile.dart'; // Nếu bạn có file user_profile.dart riêng

class AuthLocalDataSource {
  static const String _tokenKey = 'auth_token';
  static const String _userProfileKey = 'userProfileData';
  static const String _cartIdKey = 'user_cart_id';

  // Các key mới cho thông tin user chi tiết
  static const String _userIdKey = 'auth_user_id';
  static const String _userEmailKey = 'auth_user_email';
  static const String _userRolesKey = 'auth_user_roles';


  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    print("AuthLocalDataSource: Token đã lưu: $token");
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    // print("AuthLocalDataSource: Token lấy ra: $token"); // Bỏ bớt log để đỡ rối
    return token;
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    print("AuthLocalDataSource: Token đã xóa");
  }

  Future<UserProfile?> getUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userProfileString = prefs.getString(_userProfileKey);
      if (userProfileString != null && userProfileString.isNotEmpty) {
        // Đảm bảo UserProfile có factory UserProfile.fromJson
        return UserProfile.fromJson(jsonDecode(userProfileString) as Map<String, dynamic>);
      }
      // print("AuthLocalDataSource: Không tìm thấy UserProfile đã lưu.");
      return null;
    } catch (e) {
      print("Lỗi khi lấy UserProfile từ SharedPreferences: $e");
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile userProfile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Đảm bảo UserProfile có phương thức toJson()
      final userProfileString = jsonEncode(userProfile.toJson());
      await prefs.setString(_userProfileKey, userProfileString);
      print("AuthLocalDataSource: UserProfile đã được lưu.");
    } catch (e) {
      print("Lỗi khi lưu UserProfile vào SharedPreferences: $e");
    }
  }

  Future<void> clearUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userProfileKey);
      print("AuthLocalDataSource: UserProfile đã được xóa.");
    } catch (e) {
      print("Lỗi khi xóa UserProfile khỏi SharedPreferences: $e");
    }
  }

  // CÁC PHƯƠNG THỨC CẦN THIẾT MÀ AuthRepository ĐANG GỌI
  Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
    print("AuthLocalDataSource: UserId đã lưu: $userId");
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(_userIdKey);
    print("AuthLocalDataSource: UserId lấy ra: $userId");
    return userId;
  }

  Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userEmailKey, email);
    print("AuthLocalDataSource: Email đã lưu: $email");
  }

  // Phương thức getUserEmail (nếu AuthRepository cần)
  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }


  Future<void> saveUserRoles(List<String> roles) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_userRolesKey, roles);
    print("AuthLocalDataSource: Roles đã lưu: $roles");
  }

  // Phương thức getUserRoles (nếu AuthRepository cần)
  Future<List<String>?> getUserRoles() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_userRolesKey);
  }
  // KẾT THÚC PHẦN THÊM

  Future<void> saveCartId(String cartId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cartIdKey, cartId);
    print("AuthLocalDataSource: CartId đã lưu: $cartId");
  }

  Future<String?> getCartId() async {
    final prefs = await SharedPreferences.getInstance();
    final cartId = prefs.getString(_cartIdKey);
    // print("AuthLocalDataSource: CartId lấy ra: $cartId");
    return cartId;
  }

  Future<void> clearCartId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartIdKey);
    print("AuthLocalDataSource: CartId đã xóa");
  }

  Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userProfileKey);
    await prefs.remove(_userIdKey); // Xóa UserId
    await prefs.remove(_userEmailKey); // Xóa UserEmail
    await prefs.remove(_userRolesKey); // Xóa UserRoles
    await prefs.remove(_cartIdKey);
    print("AuthLocalDataSource: Tất cả dữ liệu xác thực, profile chi tiết và cartId đã được xóa");
  }
}
