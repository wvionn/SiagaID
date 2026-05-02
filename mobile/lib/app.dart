import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siagaid/core/di/injection.dart';
import 'package:siagaid/features/earthquake/presentation/bloc/earthquake_list/earthquake_list_bloc.dart';
import 'package:siagaid/features/earthquake/presentation/pages/earthquake_list_page.dart';
import 'package:siagaid/features/evacuation/presentation/bloc/evacuation_bloc.dart';
import 'package:siagaid/features/evacuation/presentation/pages/evacuation_map_page.dart';
import 'package:siagaid/features/map/presentation/bloc/map_bloc.dart';
import 'package:siagaid/features/map/presentation/pages/map_page.dart';
import 'package:siagaid/shared/theme/app_colors.dart';
import 'package:siagaid/shared/theme/app_theme.dart';

class SiagaIDApp extends StatelessWidget {
  const SiagaIDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<EarthquakeListBloc>()..add(LoadEarthquakesEvent()),
        ),
        BlocProvider(create: (_) => sl<MapBloc>()..add(LoadMapEvent())),
        BlocProvider(create: (_) => sl<EvacuationBloc>()),
      ],
      child: MaterialApp(
        title: 'SiagaID',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const _MainNavigation(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class _MainNavigation extends StatefulWidget {
  const _MainNavigation();

  @override
  State<_MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<_MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    EarthquakeListPage(),
    MapPage(),
    EvacuationMapPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.waves_outlined),
              activeIcon: Icon(Icons.waves),
              label: 'Gempa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              activeIcon: Icon(Icons.map),
              label: 'Peta',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_hospital_outlined),
              activeIcon: Icon(Icons.local_hospital),
              label: 'Evakuasi',
            ),
          ],
        ),
      ),
    );
  }
}
