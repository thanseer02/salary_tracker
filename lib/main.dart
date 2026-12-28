import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/design_tokens.dart';
import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/emerald_blob_background.dart';
import 'core/widgets/glass_nav_bar.dart';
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
import 'features/settings/data/settings_data_source.dart';
import 'features/settings/repository/settings_repository.dart';
import 'features/settings/view/settings_screen.dart';
import 'features/settings/viewmodel/theme_viewmodel.dart';
import 'features/tracker/data/tracker_data_source.dart';
import 'features/tracker/repository/tracker_repository.dart';
import 'features/tracker/view/tracker_screen.dart';
import 'features/tracker/viewmodel/tracker_viewmodel.dart';
import 'features/worksheet/data/worksheet_data_source.dart';
import 'features/worksheet/repository/worksheet_repository.dart';
import 'features/worksheet/view/worksheet_screen.dart';
import 'features/worksheet/viewmodel/worksheet_viewmodel.dart';
import 'utils/routes.dart';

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
        Provider<SettingsRepository>(
          create: (_) => SettingsRepositoryImpl(
            SharedPreferencesSettingsDataSource(prefs),
          ),
        ),
        ChangeNotifierProvider<ThemeViewModel>(
          create: (ctx) => ThemeViewModel(ctx.read<SettingsRepository>()),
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
          final themeVm = context.watch<ThemeViewModel>();
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
            theme: AppTheme.light(themeVm.accent),
            darkTheme: AppTheme.dark(themeVm.accent),
            themeMode: themeVm.themeMode,
            themeAnimationDuration: AppDurations.normal,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const [Locale('en')],
            initialRoute: AppRoutes.home,
            routes: {
              AppRoutes.home: (_) => _AppEntryGate(prefs: prefs),
              AppRoutes.settings: (_) => const SettingsScreen(),
              AppRoutes.reports: (_) => const _ReportsRoutePage(),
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
    ];
    final titles = [
      l10n.homeTitle,
      l10n.salaryPlanTitle,
      l10n.trackerTitle,
      l10n.worksheetTitle,
    ];

    return EmeraldBlobBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          title: titles[_currentIndex],
          actions: [
            IconButton(
              tooltip: l10n.reportsTitle,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pushNamed(AppRoutes.reports);
              },
            ),
            IconButton(
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pushNamed(AppRoutes.settings);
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
        bottomNavigationBar: GlassNavBar(
          currentIndex: _currentIndex,
          onTap: _setTab,
          items: [
            NavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: l10n.navHome,
            ),
            NavItem(
              icon: Icons.pie_chart_outline_rounded,
              activeIcon: Icons.pie_chart_rounded,
              label: l10n.navPlan,
            ),
            NavItem(
              icon: Icons.calendar_month_outlined,
              activeIcon: Icons.calendar_month_rounded,
              label: l10n.navTracker,
            ),
            NavItem(
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long_rounded,
              label: l10n.navWorksheet,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsRoutePage extends StatelessWidget {
  const _ReportsRoutePage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmeraldBlobBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          title: l10n.reportsTitle,
          actions: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
        body: const ReportScreen(),
      ),
    );
  }
}
