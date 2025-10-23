// File: lib/presentation/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/datasources/local/auth_local_datasource.dart';
import 'cart_provider.dart';

enum AuthStatus { unknown, unauthenticated, authenticating, authenticated, error, checking }

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;
  final CartProvider _cartProvider;
  final AuthLocalDataSource _authLocalDataSource;

  bool _isAuthenticated = false;

  AuthProvider({
    required AuthRepository authRepository,
    required CartProvider cartProvider,
    required AuthLocalDataSource authLocalDataSource,
  })  : _authRepository = authRepository,
        _cartProvider = cartProvider,
        _authLocalDataSource = authLocalDataSource {
    tryAutoLogin();
  }

  AuthStatus _authStatus = AuthStatus.unknown;
  UserProfile? _userProfile;
  String? _authToken;
  String? _authErrorMessage;

  AuthStatus get authStatus => _authStatus;
  UserProfile? get userProfile => _userProfile;
  String? get authToken => _authToken;
  String? get userId => _userProfile?.id;
  String? get authErrorMessage => _authErrorMessage;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> _clearStateOnLogoutOrError({bool notify = true, String? errorMessage}) async {
    _authToken = null;
    _userProfile = null;
    _isAuthenticated = false;
    _authStatus = AuthStatus.unauthenticated;
    _authErrorMessage = errorMessage;

    await _authLocalDataSource.clearToken();
    await _authLocalDataSource.clearUserProfile();

    await _cartProvider.clearCartOnLogout();
    if (notify) {
      notifyListeners();
    }
  }

  Future<void> tryAutoLogin() async {
    _authStatus = AuthStatus.checking;
    notifyListeners();

    final savedToken = await _authLocalDataSource.getToken();

    if (savedToken != null && savedToken.isNotEmpty) {
      print("AuthProvider (tryAutoLogin): Tìm thấy token đã lưu: $savedToken");
      bool tokenIsValid = true; // Giả định token hợp lệ
      // TODO: Xác thực token với server ở đây
      if (tokenIsValid) {
        _authToken = savedToken;
        try {
          _userProfile = await _authLocalDataSource.getUserProfile();
          if (_userProfile == null) {
            print("AuthProvider (tryAutoLogin): Không có profile local, đang fetch từ server...");
            _userProfile = await _authRepository.fetchAndSaveUserProfile(savedToken);
          }

          if (_userProfile != null) {
            _isAuthenticated = true;
            _authStatus = AuthStatus.authenticated;
            _authErrorMessage = null;
            print("AuthProvider (tryAutoLogin): Token hợp lệ. Đã xác thực, User: ${_userProfile?.username}, ID: ${_userProfile?.id}");
            if (_authToken != null) {
              await _cartProvider.ensureCartInitialized(_authToken!);
            }
          } else {
            print("AuthProvider (tryAutoLogin): Token hợp lệ nhưng không lấy được profile.");
            await _clearStateOnLogoutOrError(notify: false, errorMessage: "Không thể lấy thông tin người dùng. Vui lòng đăng nhập lại.");
            _authStatus = AuthStatus.unauthenticated;
          }
        } catch (e) {
          print("AuthProvider (tryAutoLogin): Lỗi khi fetch/load profile với token đã lưu: $e");
          await _clearStateOnLogoutOrError(notify: false, errorMessage: "Phiên đăng nhập có vấn đề. Vui lòng đăng nhập lại.");
          _authStatus = AuthStatus.unauthenticated;
        }
      } else {
        print("AuthProvider (tryAutoLogin): Token đã lưu không hợp lệ. Đang logout.");
        await _clearStateOnLogoutOrError(notify: false, errorMessage: "Phiên đăng nhập đã hết hạn.");
      }
    } else {
      _isAuthenticated = false;
      _authToken = null;
      _userProfile = null;
      _authStatus = AuthStatus.unauthenticated;
      print("AuthProvider (tryAutoLogin): Không có token, người dùng chưa đăng nhập.");
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _authStatus = AuthStatus.authenticating;
    _authErrorMessage = null; // Xóa lỗi cũ trước khi thử đăng nhập
    notifyListeners();
    try {
      final loginRequest = LoginRequest(username: username, password: password);
      final loginResult = await _authRepository.login(loginRequest);

      if (loginResult.authenticated && loginResult.token.isNotEmpty) {
        _authToken = loginResult.token;
        final fetchedProfile = await _authRepository.fetchAndSaveUserProfile(loginResult.token);
        _userProfile = fetchedProfile;

        if (_userProfile != null) {
          _isAuthenticated = true;
          _authStatus = AuthStatus.authenticated;
          _authErrorMessage = null;
          print("AuthProvider (login): Đăng nhập thành công, User: ${_userProfile?.username}, ID: ${_userProfile?.id}");
          if (_authToken != null) {
            await _cartProvider.ensureCartInitialized(_authToken!);
          }
          notifyListeners();
          return true;
        } else {
          throw Exception("Không thể lấy thông tin người dùng sau khi đăng nhập.");
        }
      } else {
        _authErrorMessage = "Tên đăng nhập hoặc mật khẩu không chính xác."; // Thông báo lỗi mặc định
        _authStatus = AuthStatus.error;
        _isAuthenticated = false;
        print("AuthProvider (login): Đăng nhập thất bại từ API.");
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('AuthProvider (login): Lỗi đăng nhập - $e');
      _authErrorMessage = "Lỗi đăng nhập: ${e.toString()}";
      _authStatus = AuthStatus.error;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchUserProfile() async {
    if (_authToken == null || _authToken!.isEmpty) {
      print("AuthProvider (fetchUserProfile): Không có token để fetch profile.");
      if (_authStatus != AuthStatus.unauthenticated) {
        await _clearStateOnLogoutOrError(errorMessage: "Không có token để lấy thông tin người dùng.");
      }
      return;
    }
    try {
      print("AuthProvider (fetchUserProfile): Đang fetch user profile với token: $_authToken");
      final fetchedProfile = await _authRepository.fetchAndSaveUserProfile(_authToken!);
      _userProfile = fetchedProfile;
      if (_userProfile != null) {
        _isAuthenticated = true;
        _authStatus = AuthStatus.authenticated;
      } else {
        throw Exception("Không thể lấy thông tin người dùng với token hiện tại.");
      }
      _authErrorMessage = null;
      print("AuthProvider (fetchUserProfile): Fetch profile thành công, User: ${_userProfile?.username}");
      notifyListeners();
    } catch (e) {
      print("AuthProvider (fetchUserProfile): Lỗi khi fetch user profile: $e");
      _authErrorMessage = "Không thể tải thông tin người dùng: ${e.toString()}";
      if (e.toString().toLowerCase().contains("unauthorized") || e.toString().contains("401")) {
        print("AuthProvider (fetchUserProfile): Token không hợp lệ hoặc hết hạn khi fetch profile. Đang đăng xuất.");
        await _clearStateOnLogoutOrError(errorMessage: "Phiên làm việc hết hạn. Vui lòng đăng nhập lại.");
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> logout() async {
    final tokenToInvalidate = _authToken;
    await _clearStateOnLogoutOrError(errorMessage: null, notify: true);
    print("AuthProvider (logout): Người dùng đã đăng xuất ở client.");

    if (tokenToInvalidate != null) {
      try {
        print("AuthProvider (logout): (Đã comment out) Gọi API logout server.");
      } catch (e) {
        print("AuthProvider (logout): Lỗi khi gọi API logout server: $e");
      }
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    required String name,
    required String email,
    required String dob,
  }) async {
    _authStatus = AuthStatus.authenticating;
    _authErrorMessage = null;
    notifyListeners();
    try {
      final registerRequest = RegisterRequest(
        username: username, password: password, name: name, email: email, dob: dob,
      );
      UserProfile newUserProfile = await _authRepository.register(registerRequest);
      _authStatus = AuthStatus.unauthenticated;
      _authErrorMessage = "Đăng ký tài khoản '${newUserProfile.username}' thành công! Vui lòng đăng nhập.";
      print("AuthProvider (register): Đăng ký thành công cho user: ${newUserProfile.username}");
      notifyListeners();
      return true;
    } catch (e) {
      print('AuthProvider (register): Lỗi đăng ký - $e');
      _authErrorMessage = e.toString();
      _authStatus = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }
}