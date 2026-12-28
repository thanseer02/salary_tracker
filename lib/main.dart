import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/design_tokens.dart';
import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/glass_surface.dart';
import 'features/home/view/home_screen.dart';
import 'features/onboarding/view/onboarding_screen.dart';
import 'features/onboarding/view/splash_screen.dart';
import 'features/plan/data/salary_plan_data_source.dart';
import 'features/plan/repository/salary_plan_repository.dart';
import 'features/plan/view/salary_plan_screen.dart';
import 'features/plan/viewmodel/salary_plan_viewmodel.dart';
import 'features/report/repository/report_repository.dart';
import 'features/report/view/report_screen.dart';
import 'features/report/viewmodel/report_viewmodel.dart';
import 'features/tracker/data/tracker_data_source.dart';
import 'features/tracker/repository/tracker_repository.dart';
import 'features/tracker/view/tracker_screen.dart';
import 'features/tracker/viewmodel/tracker_viewmodel.dart';
import 'features/worksheet/data/worksheet_data_source.dart';
import 'features/worksheet/repository/worksheet_repository.dart';
import 'features/worksheet/view/worksheet_screen.dart';
import 'features/worksheet/viewmodel/worksheet_viewmodel.dart';
import 'utils/routes.dart';
import 'widgets/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase();

  runApp(
    SalaryPlannerApp(
      prefs: prefs,
      database: db,
    ),
  );
}

class SalaryPlannerApp extends StatelessWidget {
  const SalaryPlannerApp({
    super.key,
    required this.prefs,
    required this.database,
  });

  final SharedPreferences prefs;
  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(prefs),
        ),
        Provider<SalaryPlanRepository>(
          create: (_) => SalaryPlanRepositoryImpl(
            LocalSalaryPlanDataSource(database),
          ),
        ),
        Provider<TrackerRepository>(
          create: (_) => TrackerRepositoryImpl(
            LocalTrackerDataSource(database),
          ),
        ),
        Provider<WorksheetRepository>(
          create: (_) => WorksheetRepositoryImpl(
            LocalWorksheetDataSource(database),
          ),
        ),
        Provider<ReportRepository>(
          create: (ctx) => ReportRepositoryImpl(
            planRepository: ctx.read<SalaryPlanRepository>(),
            trackerRepository: ctx.read<TrackerRepository>(),
            worksheetRepository: ctx.read<WorksheetRepository>(),
          ),
        ),
        ChangeNotifierProvider<SalaryPlanViewModel>(
          create: (ctx) => SalaryPlanViewModel(
            ctx.read<SalaryPlanRepository>(),
          )..load(),
        ),
        ChangeNotifierProvider<TrackerViewModel>(
          create: (ctx) => TrackerViewModel(
            ctx.read<TrackerRepository>(),
          )..load(),
        ),
        ChangeNotifierProvider<WorksheetViewModel>(
          create: (ctx) => WorksheetViewModel(
            ctx.read<WorksheetRepository>(),
          )..load(),
        ),
        ChangeNotifierProvider<ReportViewModel>(
          create: (ctx) => ReportViewModel(
            ctx.read<ReportRepository>(),
          )..loadPreview(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(428, 926),
        minTextAdapt: true,
        builder: (context, _) {
          final themeProvider = context.watch<ThemeProvider>();
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeProvider.themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const [Locale('en')],
            initialRoute: AppRoutes.home,
            routes: {
              AppRoutes.home: (_) => _AppEntryGate(prefs: prefs),
            },
          );
        },
      ),
    );
  }
}

class _AppEntryGate extends StatefulWidget {
  const _AppEntryGate({required this.prefs});

  final SharedPreferences prefs;

  @override
  State<_AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<_AppEntryGate> {
  static const _onboardingKey = 'onboarding_completed';
  bool _showSplash = true;
  late bool _needsOnboarding;

  @override
  void initState() {
    super.initState();
    _needsOnboarding = !(widget.prefs.getBool(_onboardingKey) ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final Widget current;
    if (_showSplash) {
      current = SplashScreen(
        key: const ValueKey('splash'),
        onFinished: () => setState(() => _showSplash = false),
      );
    } else if (_needsOnboarding) {
      current = OnboardingScreen(
        key: const ValueKey('onboarding'),
        onComplete: () async {
          await widget.prefs.setBool(_onboardingKey, true);
          if (mounted) setState(() => _needsOnboarding = false);
        },
      );
    } else {
      current = const HomeShell(key: ValueKey('home'));
    }

    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppDurations.normal,
      child: current,
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _setTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screens = <Widget>[
      HomeScreen(onNavigateTab: _setTab),
      const SalaryPlanScreen(),
      const TrackerScreen(),
      const WorksheetScreen(),
      const ReportScreen(),
    ];
    final titles = [
      l10n.homeTitle,
      l10n.salaryPlanTitle,
      l10n.trackerTitle,
      l10n.worksheetTitle,
      l10n.reportsTitle,
    ];

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: [
          IconButton(
            tooltip: l10n.toggleThemeTooltip,
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              context
                  .read<ThemeProvider>()
                  .toggleTheme(Theme.of(context).brightness);
            },
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppDurations.fast,
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(
          AppSpacing.md.spMin,
          0,
          AppSpacing.md.spMin,
          AppSpacing.sm.spMin,
        ),
        child: GlassSurface(
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _setTab,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.pie_chart_outline_rounded),
                selectedIcon: const Icon(Icons.pie_chart_rounded),
                label: l10n.navPlan,
              ),
              NavigationDestination(
                icon: const Icon(Icons.calendar_month_outlined),
                selectedIcon: const Icon(Icons.calendar_month_rounded),
                label: l10n.navTracker,
              ),
              NavigationDestination(
                icon: const Icon(Icons.receipt_long_outlined),
                selectedIcon: const Icon(Icons.receipt_long_rounded),
                label: l10n.navWorksheet,
              ),
              NavigationDestination(
                icon: const Icon(Icons.picture_as_pdf_outlined),
                selectedIcon: const Icon(Icons.picture_as_pdf_rounded),
                label: l10n.navReports,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
