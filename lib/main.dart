import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

// Core
import 'core/theme/theme.dart';

// Providers
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/product_provider.dart';
import 'presentation/providers/cart_provider.dart';
import 'presentation/providers/category_provider.dart';
import 'presentation/providers/order_provider.dart';
import 'presentation/providers/notification_provider.dart';
import 'presentation/providers/chat_provider.dart';

// Screens
import 'presentation/screens/main_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/product_detail_screen.dart';
import 'presentation/screens/chat_screen.dart'; // Đảm bảo file này tồn tại

// Repositories
import 'data/repositories/auth_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/cart_repository.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/chat_repository.dart';

// DataSources
import 'data/datasources/local/auth_local_datasource.dart';
import 'data/datasources/remote/user_api_service.dart';
import 'data/datasources/remote/product_api_service.dart';
import 'data/datasources/remote/cart_api_service.dart';
import 'data/datasources/remote/category_api_service.dart';
import 'data/datasources/remote/notification_api_service.dart';
import 'data/datasources/remote/chat_api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi_VN', null);

  // Khởi tạo các data sources
  final authLocalDs = AuthLocalDataSource();
  final userApiService = UserApiService();
  final productApiService = ProductApiService();
  final cartApiService = CartApiService();
  final categoryApiService = CategoryApiService();
  final notificationApiService = NotificationApiService();
  final chatApiService = ChatApiService();

  // Khởi tạo các repository
  final authRepository = AuthRepository(
    userApiService: userApiService,
    authLocalDataSource: authLocalDs,
  );
  final productRepository = ProductRepository(apiService: productApiService);
  final cartRepository = CartRepository(cartApiService: cartApiService);
  final categoryRepository = CategoryRepository(categoryApiService: categoryApiService);
  final orderRepository = OrderApiRepository();
  final notificationRepository = NotificationRepository(apiService: notificationApiService);
  final chatRepository = ChatRepository(chatApiService: chatApiService);

  runApp(
    MyApp(
      authRepository: authRepository,
      productRepository: productRepository,
      cartRepository: cartRepository,
      categoryRepository: categoryRepository,
      orderRepository: orderRepository,
      notificationRepository: notificationRepository,
      chatRepository: chatRepository,
      authLocalDataSource: authLocalDs,
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final ProductRepository productRepository;
  final CartRepository cartRepository;
  final CategoryRepository categoryRepository;
  final OrderApiRepository orderRepository;
  final NotificationRepository notificationRepository;
  final ChatRepository chatRepository;
  final AuthLocalDataSource authLocalDataSource;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.productRepository,
    required this.cartRepository,
    required this.categoryRepository,
    required this.orderRepository,
    required this.notificationRepository,
    required this.chatRepository,
    required this.authLocalDataSource,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider(productRepository: productRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CategoryProvider(categoryRepository: categoryRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(notificationRepository: notificationRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider(
            cartRepository: cartRepository,
            authLocalDataSource: authLocalDataSource,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(
            authRepository: authRepository,
            cartProvider: context.read<CartProvider>(),
            authLocalDataSource: authLocalDataSource,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderProvider(orderRepository: orderRepository),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ChatProvider>(
          create: (context) => ChatProvider(
            chatRepository: chatRepository,
            authProvider: context.read<AuthProvider>(),
          ),
          update: (context, auth, previousChatProvider) {
            if (previousChatProvider != null) {
              previousChatProvider.authProviderUpdated();
              return previousChatProvider;
            }
            return ChatProvider(chatRepository: chatRepository, authProvider: auth);
          },
        ),
      ],
      child: MaterialApp(
        title: 'HyperBuy App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // Loại bỏ initialRoute và dùng home để điều hướng
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            print("MyApp build - AuthStatus: ${auth.authStatus} at ${DateTime.now()}");
            switch (auth.authStatus) {
              case AuthStatus.unknown:
              case AuthStatus.checking:
              case AuthStatus.authenticating:
                return const SplashScreen();
              case AuthStatus.authenticated:
                return const MainScreen();
              case AuthStatus.unauthenticated:
              case AuthStatus.error:
              default:
                return const LoginScreen();
            }
          },
        ),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/main': (context) => const MainScreen(),
          '/product-detail': (context) => ProductDetailScreen(
            productId: ModalRoute.of(context)!.settings.arguments as int,
          ),
          '/chat': (context) => const ChatScreen(),
        },
      ),
    );
  }
}