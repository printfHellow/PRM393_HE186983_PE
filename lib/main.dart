import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'di.dart';
import 'domain/entities/feast.dart';
import 'domain/entities/recipe.dart';
import 'viewmodels/profile/profile_viewmodel.dart';
import 'views/splash/splash_screen.dart';
import 'views/onboarding/onboarding_screen.dart';
import 'views/main_shell/main_shell.dart';
import 'views/cooking_mode/cooking_mode_screen.dart';
import 'views/recipe_detail/recipe_detail_screen.dart';
import 'views/notes/personal_notes_screen.dart';
import 'views/feasts/create_feast_screen.dart';
import 'views/recipes/create_recipe_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final profileVM = buildProfileVM();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProfileViewModel>.value(value: profileVM),
        ChangeNotifierProvider(create: (_) => buildFeastListVM(profileVM)),
        ChangeNotifierProvider(create: (_) => buildRecipeVM()),
        ChangeNotifierProvider(create: (_) => buildShoppingVM()),
      ],
      child: Consumer<ProfileViewModel>(
        builder: (context, profileVM, _) {
          return MaterialApp(
            title: 'Sổ tay Mâm cỗ',
            debugShowCheckedModeBanner: false,
            themeMode: profileVM.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFE67E22),
                brightness: Brightness.light),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFE67E22),
                brightness: Brightness.dark),
            ),
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/onboarding': (context) => const OnboardingScreen(),
              '/main': (context) => const MainShell(),
            },
            onGenerateRoute: (settings) {
              switch (settings.name) {

                case '/recipe_detail':
                  final feast = settings.arguments as Feast;
                  return MaterialPageRoute(
                    builder: (_) => RecipeDetailScreen(feast: feast));

                case '/cooking_mode':
                  final feast = settings.arguments as Feast;
                  return MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => buildCookingVM(feast),
                      child: CookingModeScreen(feast: feast)));

                case '/personal_notes':
                  final feast = settings.arguments as Feast;
                  return MaterialPageRoute(
                    builder: (ctx) => ChangeNotifierProvider(
                      create: (c) => buildPersonalNoteVM(
                          feast.id, c.read<ProfileViewModel>()),
                      child: PersonalNotesScreen(feast: feast)));

                // ── Màn hình tạo/sửa mâm cỗ ──
                case '/create_feast':
                  final feast = settings.arguments as Feast?;
                  return MaterialPageRoute(
                    builder: (_) => CreateFeastScreen(feast: feast));

                // ── Màn hình tạo/sửa món ăn ──
                case '/create_recipe':
                  final recipe = settings.arguments as Recipe?;
                  return MaterialPageRoute(
                    builder: (_) => CreateRecipeScreen(recipe: recipe));

                default:
                  return null;
              }
            },
          );
        },
      ),
    );
  }
}
