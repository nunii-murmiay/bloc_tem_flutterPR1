import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/settings_bloc.dart';
import 'settings_repository.dart';
import 'settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final SettingsRepository settingsRepository = SettingsRepository();

  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          SettingsBloc(settingsRepository)..add(LoadSettings()),
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'Темку клик-клик',
            theme: ThemeData.light().copyWith(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
              useMaterial3: true,
            ),
            darkTheme: ThemeData.dark().copyWith(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blueAccent,
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: Colors.black,
              cardColor: Colors.grey[900],
              dialogBackgroundColor: Colors.grey[850],
              dividerColor: Colors.grey[700],
              textTheme: TextTheme(
                bodyLarge: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                bodyMedium: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                ),
                labelLarge: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey[600]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey[600]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blueAccent),
                  borderRadius: BorderRadius.circular(8),
                ),
                hintStyle: TextStyle(color: Colors.grey[400]),
                labelStyle: TextStyle(color: Colors.white),
              ),
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.grey[900],
                foregroundColor: Colors.white,
                elevation: 2,
              ),
              switchTheme: SwitchThemeData(
                thumbColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.blueAccent;
                    }
                    return Colors.grey[400]!;
                  },
                ),
                trackColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.blueAccent.withOpacity(0.5);
                    }
                    return Colors.grey[600]!;
                  },
                ),
              ),
              useMaterial3: true,
            ),
            themeMode: state.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
            home: const SettingsPage(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
