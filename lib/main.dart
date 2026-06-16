import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/api_service.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/core/services/notification_service.dart';
import 'package:carwash/app/core/services/storage_service.dart';
import 'package:carwash/app/core/services/stripe_service.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/core/theme/app_theme.dart';
import 'package:carwash/app/routes/app_pages.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_viewport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Boots the application and preloads its core services.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: AppStrings.envFileName, isOptional: true);
  await initServices();
  runApp(const MyApp());
}

/// Registers the singleton services used across the app.
Future<void> initServices() async {
  await Get.putAsync<StorageService>(() => StorageService().init());
  await Get.putAsync<SupabaseService>(() => SupabaseService().init());
  await Get.putAsync<StripeService>(() => StripeService().init());
  await Get.putAsync<ApiService>(() => ApiService().init());
  await Get.putAsync<AuthService>(() => AuthService().init());
  await Get.putAsync<NotificationService>(() => NotificationService().init());
  await Get.putAsync<LocationService>(() => LocationService().init());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Builds the root application widget tree.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        return GetMaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          initialRoute: AppRoutes.splash,
          getPages: AppPages.pages,
          defaultTransition: Transition.fadeIn,
          builder: (BuildContext context, Widget? appChild) {
            final NotificationService notificationService =
                Get.find<NotificationService>();
            if (!notificationService.isAppReady) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                notificationService.markAppReady();
              });
            }
            return AppViewport(child: appChild ?? const SizedBox.shrink());
          },
        );
      },
    );
  }
}
