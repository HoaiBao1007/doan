Hyper Buy – E-commerce Mobile Application
Hyper Buy là ứng dụng thương mại điện tử được phát triển bằng Flutter.
Ứng dụng cho phép người dùng tìm kiếm sản phẩm, quản lý giỏ hàng, đặt hàng, theo dõi đơn hàng và trò chuyện trực tiếp với hệ thống hỗ trợ.
Ứng dụng được xây dựng với kiến trúc phân lớp rõ ràng, sử dụng REST API để kết nối với backend.
- Features
- Authentication
Đăng ký tài khoản
Đăng nhập / đăng xuất
Lưu trạng thái đăng nhập
Xác thực người dùng bằng token
- Product Management
Xem danh sách sản phẩm
Xem chi tiết sản phẩm
Tìm kiếm sản phẩm
Lọc sản phẩm theo danh mục
- Shopping Cart
Thêm sản phẩm vào giỏ hàng
Cập nhật số lượng sản phẩm
Xóa sản phẩm khỏi giỏ hàng
- Checkout & Orders
Thanh toán đơn hàng
Xem lịch sử đơn hàng
Xem chi tiết đơn hàng
- Notifications
Nhận thông báo từ hệ thống
Xem danh sách thông báo
- Chat System
Danh sách cuộc trò chuyện
Nhắn tin với hệ thống hỗ trợ
Cập nhật tin nhắn theo thời gian thực
- User Profile
Xem thông tin người dùng
Cập nhật thông tin cá nhân
- Technologies Used
Programming Language
Dart
Framework
Flutter
State Management
Provider
Networking
REST API (HTTP)
Local Storage
SharedPreferences
Realtime Communication
WebSocket
Additional Packages
| Package              | Description          |
| -------------------- | -------------------- |
| http                 | Gửi request REST API |
| provider             | Quản lý state        |
| cached_network_image | Cache hình ảnh       |
| intl                 | Định dạng ngày tháng |
| shared_preferences   | Lưu dữ liệu cục bộ   |
| web_socket_channel   | Giao tiếp WebSocket  |
- Project Architecture
Dự án được tổ chức theo kiến trúc phân lớp giúp dễ bảo trì và mở rộng.
lib
│
├── config
│   └── env.dart
│
├── core
│   └── theme
│
├── data
│   ├── datasources
│   ├── models
│   └── repositories
│
├── di
│   └── dependency_injection.dart
│
├── presentation
│   ├── providers
│   ├── screens
│   └── widgets
│
├── services
│
└── main.dart
Layer Description
| Layer        | Responsibility                 |
| ------------ | ------------------------------ |
| config       | Cấu hình môi trường            |
| core         | Theme và các tiện ích chung    |
| data         | Models, repository, datasource |
| di           | Dependency Injection           |
| presentation | UI và State Management         |
| services     | API services                   |
api
 Main Screens
| Screen          | Description                   |
| --------------- | ----------------------------- |
| Splash Screen   | Kiểm tra trạng thái đăng nhập |
| Login Screen    | Đăng nhập người dùng          |
| Register Screen | Đăng ký tài khoản             |
| Product List    | Danh sách sản phẩm            |
| Product Detail  | Chi tiết sản phẩm             |
| Cart            | Giỏ hàng                      |
| Checkout        | Thanh toán                    |
| Order History   | Lịch sử đơn hàng              |
| Notification    | Thông báo                     |
| Profile         | Hồ sơ người dùng              |
| Chat            | Nhắn tin hỗ trợ               |
 Future Improvements
Thanh toán online (VNPay / Stripe)
Quản lý địa chỉ giao hàng
Wishlist sản phẩm
Push Notification
Admin dashboard
License
This project is developed for learning and academic purposes.
