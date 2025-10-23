import 'package:flutter/material.dart';

// --- BẢNG MÀU MỚI ĐỘC ĐÁO ---
const Color appPrimaryColor = Color(0xFF008080); // Xanh Teal Đậm
const Color appPrimaryLightColor = Color(0xFF4CAF50); // Một màu xanh lá cây để tương phản nhẹ
const Color appSecondaryColor = Color(0xFFFFA726); // Vàng Cam Nhạt
const Color appBackgroundColor = Color(0xFFFAFAFA); // Xám Rất Nhạt / Trắng Kem
const Color appSurfaceColor = Colors.white;
const Color appOnPrimaryColor = Colors.white; // Chữ/Icon trên nền Primary
const Color appOnSecondaryColor = Colors.black; // Chữ/Icon trên nền Secondary
const Color appOnSurfaceColor = Color(0xFF212121); // Chữ/Icon trên nền Surface (Đen Nhạt)
const Color appOnBackgroundColor = Color(0xFF212121); // Chữ/Icon trên nền Background
const Color appErrorColor = Color(0xFFD32F2F); // Đỏ cho lỗi

// Các màu xám (có thể giữ nguyên hoặc tùy chỉnh)
const Color grey50 = Color(0xFFFAFAFA);
const Color grey100 = Color(0xFFF5F5F5);
const Color grey200 = Color(0xFFEEEEEE);
const Color grey300 = Color(0xFFE0E0E0);
const Color grey400 = Color(0xFFBDBDBD);
const Color grey500 = Color(0xFF9E9E9E);
const Color grey600 = Color(0xFF757575);
const Color grey700 = Color(0xFF616161);
const Color grey800 = Color(0xFF424242);
const Color grey900 = Color(0xFF212121);
// --- KẾT THÚC BẢNG MÀU MỚI ---

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: appPrimaryColor,
      scaffoldBackgroundColor: appBackgroundColor,
      fontFamily: 'Roboto', // Hoặc font bạn chọn

      colorScheme: const ColorScheme.light(
        primary: appPrimaryColor,
        onPrimary: appOnPrimaryColor,
        primaryContainer: appPrimaryLightColor, // Một biến thể của màu chính
        secondary: appSecondaryColor,
        onSecondary: appOnSecondaryColor,
        error: appErrorColor,
        onError: Colors.white,
        background: appBackgroundColor,
        onBackground: appOnBackgroundColor,
        surface: appSurfaceColor,
        onSurface: appOnSurfaceColor,
        surfaceVariant: grey100, // Cho các bề mặt có sắc thái khác
        outline: grey400,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: appPrimaryColor, // AppBar dùng màu chính mới
        foregroundColor: appOnPrimaryColor,
        elevation: 1.0,
        iconTheme: IconThemeData(color: appOnPrimaryColor),
        titleTextStyle: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: appOnPrimaryColor,
          fontFamily: 'Roboto',
        ),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: appSurfaceColor, // Nền trắng cho BottomNav
        selectedItemColor: appPrimaryColor, // Item được chọn dùng màu chính mới
        unselectedItemColor: grey600,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Roboto'),
        unselectedLabelStyle: TextStyle(fontSize: 12, fontFamily: 'Roboto'),
        type: BottomNavigationBarType.fixed,
        elevation: 8.0,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: appSurfaceColor,
        hintStyle: const TextStyle(color: grey500),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: grey300, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: appPrimaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: appErrorColor, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: appErrorColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: appPrimaryColor, // Button dùng màu chính mới
          foregroundColor: appOnPrimaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Roboto'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          elevation: 2.0,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: appPrimaryColor,
          side: const BorderSide(color: appPrimaryColor, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Roboto'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: appPrimaryColor,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Roboto'),
        ),
      ),

      cardTheme: CardThemeData( // Thay CardTheme bằng CardThemeData
        elevation: 1.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
        color: appSurfaceColor,
        margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.bold, color: appOnSurfaceColor, fontFamily: 'Roboto'),
        displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: appOnSurfaceColor, fontFamily: 'Roboto'),
        displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: appOnSurfaceColor, fontFamily: 'Roboto'),

        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: appOnSurfaceColor, fontFamily: 'Roboto'),
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: appOnSurfaceColor, fontFamily: 'Roboto'),
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: appOnSurfaceColor, fontFamily: 'Roboto'),

        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: appOnSurfaceColor, fontFamily: 'Roboto'),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: appOnSurfaceColor, letterSpacing: 0.15, fontFamily: 'Roboto'),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: appOnSurfaceColor, letterSpacing: 0.1, fontFamily: 'Roboto'),

        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: appOnSurfaceColor, letterSpacing: 0.5, fontFamily: 'Roboto'),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: appOnSurfaceColor, letterSpacing: 0.25, fontFamily: 'Roboto'),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: grey700, letterSpacing: 0.4, fontFamily: 'Roboto'),

        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: appOnPrimaryColor, letterSpacing: 0.1, fontFamily: 'Roboto'),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: appOnSurfaceColor, letterSpacing: 0.5, fontFamily: 'Roboto'),
        labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: appOnSurfaceColor, letterSpacing: 0.5, fontFamily: 'Roboto'),
      ),

      iconTheme: const IconThemeData(
        color: grey700,
        size: 24.0,
      ),

      primaryIconTheme: const IconThemeData(
        color: appOnPrimaryColor, // Icon trên AppBar
      ),

      listTileTheme: ListTileThemeData(
        iconColor: appPrimaryColor,
        titleTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: appOnSurfaceColor, fontFamily: 'Roboto'),
        subtitleTextStyle: const TextStyle(fontSize: 14, color: grey700, fontFamily: 'Roboto'),
        dense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      ),

      dividerTheme: const DividerThemeData(
        color: grey300,
        thickness: 1.0,
        space: 1,
      ),
    );
  }
}