import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'data/core_api_client.dart';
import 'data/profiles_api_client.dart';
import 'state/auth_state.dart';
import 'state/bookings_state.dart';
import 'state/companions_state.dart';
import 'ui/home_screen.dart';
import 'ui/login_screen.dart';

void main() {
  final core = CoreApiClient(baseUrl: AppConfig.coreUrl);
  final profiles = ProfilesApiClient(baseUrl: AppConfig.profilesUrl);
  final auth = AuthState(core);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider(create: (_) => CompanionsState(profiles, auth)),
        ChangeNotifierProvider(create: (_) => BookingsState(core, auth)),
      ],
      child: const RentAFriendApp(),
    ),
  );
}

class RentAFriendApp extends StatelessWidget {
  const RentAFriendApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select<AuthState, bool>((a) => a.isLoggedIn);
    return MaterialApp(
      key: ValueKey(loggedIn),
      title: 'Rent a Friend',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      ),
      home: loggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
