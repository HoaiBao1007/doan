// File: lib/presentation/screens/splash_screen.dart
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Bạn có thể lấy màu từ theme của ứng dụng
    // final theme = Theme.of(context);

    return Scaffold(
      // backgroundColor: theme.primaryColor, // Ví dụ màu nền
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Ví dụ: Thêm logo của bạn ở đây
            // Image.asset('assets/images/logo.png', width: 150, height: 150),
            // SizedBox(height: 24),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white), // Ví dụ màu cho loading
            ),
            SizedBox(height: 20),
            Text(
              'Đang tải ứng dụng...',
              style: TextStyle(
                fontSize: 16,
                // color: Colors.white, // Ví dụ màu chữ
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
