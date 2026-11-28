// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:client/app/routes/app_router.dart';
import 'package:client/app/theme/app_theme.dart';
import 'package:client/core/constants/app_constants.dart';
import 'package:client/features/settings/providers/theme_provider.dart';

/// Root widget of the application.
///
/// Wraps the entire app with [MultiProvider] and configures [GoRouter] for
/// navigation and Material 3 theming.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return ScreenUtilInit(
      designSize: Size(width, height),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp.router(
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: themeProvider.themeMode,
      ),
    );
  }
}
