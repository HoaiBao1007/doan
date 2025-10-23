// File: lib/data/models/user.dart
import 'dart:convert'; // Cần cho jsonEncode nếu bạn dùng toJsonString

// --- DTO cho API Response chung của backend ---
class BackendApiResponse<T> {
  final int code;
  final T? result;
  final String? message;

  BackendApiResponse({required this.code, this.result, this.message});

  factory BackendApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic jsonResult)? fromJsonT) {
    return BackendApiResponse(
      code: json['code'] as int? ?? 0,
      result: json['result'] != null && fromJsonT != null
          ? fromJsonT(json['result'])
          : (json['result'] == null && fromJsonT == null ? null : json['result'] as T?),
      message: json['message'] as String?,
    );
  }
}

// --- DTO cho Đăng nhập ---
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}

class LoginResult {
  final String token;
  final bool authenticated;
  // Bạn có thể thêm UserProfile ở đây nếu API login trả về thông tin user
  // final UserProfile? userProfile;

  LoginResult({required this.token, required this.authenticated /*, this.userProfile */});

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    return LoginResult(
      token: json['token'] as String? ?? '',
      authenticated: json['authenticated'] as bool? ?? false,
      // userProfile: json['user'] != null ? UserProfile.fromJson(json['user']) : null,
    );
  }
}

// --- DTO cho Đăng ký ---
class RegisterRequest {
  final String username;
  final String password;
  final String name;
  final String email;
  final String dob; // Ngày sinh, định dạng "YYYY-MM-DD"

  RegisterRequest({
    required this.username,
    required this.password,
    required this.name,
    required this.email,
    required this.dob,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'name': name,
      'email': email,
      'dob': dob,
    };
  }
}

// DTO cho UserProfile
class UserProfile {
  final String id;
  final String username;
  final String? name;
  final String email;
  final String? dob;
  final List<String> roles;
  // Thêm các trường khác nếu API trả về, ví dụ: avatarUrl
  final String? avatarUrl;


  UserProfile({
    required this.id,
    required this.username,
    this.name,
    required this.email,
    this.dob,
    required this.roles,
    this.avatarUrl, // Thêm vào constructor
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    List<String> parsedRoles = [];
    if (json['role'] != null) {
      if (json['role'] is List) {
        parsedRoles = List<String>.from(json['role'].map((item) => item.toString()));
      } else if (json['role'] is String && (json['role'] as String).isNotEmpty) {
        parsedRoles = [json['role'] as String];
      }
    } else if (json['roles'] != null && json['roles'] is List) { // Kiểm tra thêm key 'roles'
      parsedRoles = List<String>.from(json['roles'].map((item) => item.toString()));
    }


    return UserProfile(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? 'N/A',
      name: json['name'] as String?,
      email: json['email'] as String? ?? 'N/A',
      dob: json['dob'] as String?,
      roles: parsedRoles,
      avatarUrl: json['avatarUrl'] as String?, // Parse avatarUrl
    );
  }

  // THÊM PHƯƠNG THỨC toJson() Ở ĐÂY
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'email': email,
      'dob': dob,
      'role': roles, // API của bạn có thể mong đợi 'role' hoặc 'roles' khi lưu/gửi
      // 'roles': roles, // Cân nhắc dùng key này nếu API nhất quán hơn
      'avatarUrl': avatarUrl, // Thêm vào toJson
    };
  }

  String get displayName {
    return name ?? username;
  }
}

// --- DTO cho Token Introspection ---
class TokenIntrospectResult {
  final bool valid;

  TokenIntrospectResult({required this.valid});

  factory TokenIntrospectResult.fromJson(Map<String, dynamic> json) {
    return TokenIntrospectResult(
      valid: json['valid'] as bool? ?? false,
    );
  }
}
