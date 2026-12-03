import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'dashboard/dashboard_screen.dart';
import 'dashboard/run_import_screen.dart';
import 'gym/gym_screen.dart';
import 'profile/profile_screen.dart';
import 'sleep/sleep_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  StreamSubscription<List<SharedMediaFile>>? _intentSub;

  final _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  @override
  void initState() {
    super.initState();
    _initSharingIntent();
  }

  void _initSharingIntent() {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    try {
      _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen(
        _handleSharedMedia,
        onError: (err) => debugPrint('[SharingIntent] stream error: $err'),
      );
      ReceiveSharingIntent.instance.getInitialMedia().then((files) {
        if (files.isNotEmpty) {
          _handleSharedMedia(files);
        }
      }).catchError((err) {
        debugPrint('[SharingIntent] initial media error: $err');
      });
    } catch (e) {
      debugPrint('[SharingIntent] init error: $e');
    }
  }

  void _handleSharedMedia(List<SharedMediaFile> files) {
    final imageFile = files.where(
      (f) => f.type == SharedMediaType.image && f.path.isNotEmpty,
    ).firstOrNull;
    if (imageFile == null) return;

    ReceiveSharingIntent.instance.reset();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RunImportScreen(sharedImage: File(imageFile.path)),
        ),
      );
    });
  }

  @override
  void dispose() {
    _intentSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final navigator = _navigatorKeys[_currentIndex].currentState;
        if (navigator != null && await navigator.maybePop()) {
          return;
        }

        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
        } else {
          // At the root of tab 0, exit app.
          await SystemChannels.platform.invokeMethod('SystemNavigator.pop');
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _buildNavigator(0, const DashboardScreen()),
            _buildNavigator(1, const GymScreen()),
            _buildNavigator(2, const SleepScreen()),
            _buildNavigator(3, const ProfileScreen()),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            _navigatorKeys[index].currentState?.popUntil(
              (route) => route.isFirst,
            );
            setState(() => _currentIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center),
              label: 'Gym',
            ),
            NavigationDestination(
              icon: Icon(Icons.bedtime_outlined),
              selectedIcon: Icon(Icons.bedtime),
              label: 'Sleep',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outlined),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigator(int index, Widget child) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(builder: (_) => child, settings: settings);
      },
    );
  }
}
