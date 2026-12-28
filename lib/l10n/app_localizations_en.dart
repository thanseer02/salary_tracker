// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Salary Planner';

  @override
  String get navHome => 'Home';

  @override
  String get navPlan => 'Plan';

  @override
  String get navTracker => 'Tracker';

  @override
  String get navWorksheet => 'Work';

  @override
  String get navReports => 'Reports';

  @override
  String get homeTitle => 'Overview';

  @override
  String get homeBalanceLabel => 'Left to assign';

  @override
  String homeIncomeSummary(String amount) {
    return 'Income $amount • 3 buckets set';
  }

  @override
  String get homeSavingsGoal => 'Savings Goal';

  @override
  String get homeDailyFlex => 'Daily Flex';

  @override
  String homePerDay(int days) {
    return '$days days this month';
  }

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeNoPendingBills => 'All caught up — no pending bills.';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeActionSplit => 'Edit Split';

  @override
  String get homeActionWorksheet => 'Worksheet';

  @override
  String get homeActionReport => 'Report';

  @override
  String get homeBalancedHint => 'Every rupee has a purpose';

  @override
  String get homeUnbalancedHint => 'Adjust allocations in Worksheet';

  @override
  String homeDuePrefix(String date) {
    return 'Due $date';
  }

  @override
  String get reportsTitle => 'Monthly Reports';

  @override
  String get generateReport => 'Generate PDF Report';

  @override
  String get generatingReport => 'Generating report...';

  @override
  String get savePdf => 'Save PDF';

  @override
  String get sharePdf => 'Share Report';

  @override
  String get printPdf => 'Print';

  @override
  String reportSummaryTitle(String month) {
    return '$month Summary';
  }

  @override
  String reportBillsSummary(int paid, int pending) {
    return 'Bills: $paid paid • $pending pending';
  }

  @override
  String reportSavedFile(String month) {
    return 'Saved as salary-report-$month.pdf';
  }

  @override
  String reportSavedTo(String path) {
    return 'Saved to $path';
  }

  @override
  String get reportPreviewTitle => 'Report Preview';

  @override
  String get salaryPlanTitle => 'Salary Plan';

  @override
  String get monthlyTakeHomeLabel => 'Monthly Take-Home Income';

  @override
  String get splitPercentagesTitle => 'Split Percentages';

  @override
  String get essentialsLabel => 'Essentials / Needs';

  @override
  String get savingsLabel => 'Savings';

  @override
  String get flexibleLabel => 'Flexible';

  @override
  String totalPercentageLabel(int percent) {
    return 'Total: $percent%';
  }

  @override
  String get percentageMustEqual100 => 'Percentages must total 100%';

  @override
  String get computedAmountsTitle => 'Monthly Breakdown';

  @override
  String get annualSavingsLabel => 'Annual Savings (12 months)';

  @override
  String get annualSavingsNote =>
      'Regular savings total, not investment return';

  @override
  String get dailyFlexibleBudgetLabel => 'Daily Flexible Budget';

  @override
  String daysInMonthNote(int days) {
    return 'Based on $days days in current month';
  }

  @override
  String get realisticSavingsToggle =>
      'Savings target not affordable? Set realistic amount';

  @override
  String get realisticSavingsLabel => 'Realistic Monthly Savings';

  @override
  String get savePlan => 'Save Plan';

  @override
  String get editSplit => 'Edit Split';

  @override
  String get editIncome => 'Edit Income';

  @override
  String get splitLockedHint => 'Sliders always total 100%';

  @override
  String get planSaved => 'Salary plan saved';

  @override
  String get trackerTitle => '12-Month Tracker';

  @override
  String get goalNameLabel => 'Goal Name';

  @override
  String get startMonthLabel => 'Start Month';

  @override
  String get monthlyTargetLabel => 'Monthly Target';

  @override
  String get annualTargetProgress => 'Annual Progress';

  @override
  String savedOfTarget(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String get missedMonthGuidance =>
      'Update the plan instead of borrowing to meet a savings target.';

  @override
  String get colMonth => 'Month';

  @override
  String get colTarget => 'Target';

  @override
  String get colActual => 'Actual';

  @override
  String get colTotalSaved => 'Total Saved';

  @override
  String get missedBadge => 'Missed';

  @override
  String get onTrackBadge => 'On track';

  @override
  String get editGoal => 'Edit Goal';

  @override
  String get tapToLog => 'Tap to log';

  @override
  String get currentMonthLabel => 'Now';

  @override
  String get logSavingsTitle => 'Log Actual Savings';

  @override
  String get saveTracker => 'Save Tracker';

  @override
  String get trackerSaved => 'Tracker saved';

  @override
  String get worksheetTitle => 'Monthly Worksheet';

  @override
  String get worksheetTabSummary => 'Summary';

  @override
  String get worksheetTabBills => 'Bills';

  @override
  String get worksheetTabReview => 'Review';

  @override
  String get worksheetLeftToAssign => 'Left to assign';

  @override
  String get worksheetAdjustHint => 'Adjust allocations to balance the month';

  @override
  String worksheetBillsSummary(String paid, String pending) {
    return '$paid paid • $pending pending';
  }

  @override
  String get billDeleted => 'Bill removed';

  @override
  String get undo => 'Undo';

  @override
  String get selectMonthLabel => 'Month';

  @override
  String get essentialsBillsDebtLabel => 'Essentials + Bills + Debt Payments';

  @override
  String get plannedSavingsLabel => 'Planned Savings';

  @override
  String get flexibleSpendingLabel => 'Flexible Spending';

  @override
  String get balanceCheckTitle => 'Live Balance Check';

  @override
  String get everyRupeeHasPurpose => 'Every rupee has a purpose';

  @override
  String remainingAmount(String amount) {
    return 'Remaining: $amount';
  }

  @override
  String overBudgetAmount(String amount) {
    return 'Over by: $amount';
  }

  @override
  String get upcomingBillsTitle => 'Upcoming Bills';

  @override
  String get addBill => 'Add Bill';

  @override
  String get editBill => 'Edit Bill';

  @override
  String get billNameLabel => 'Bill Name';

  @override
  String get billAmountLabel => 'Amount';

  @override
  String get billDueDateLabel => 'Due Date';

  @override
  String get markPaid => 'Paid';

  @override
  String get noBillsYet => 'No upcoming bills added yet.';

  @override
  String get spendingHabitLabel => 'One spending habit I will change';

  @override
  String get weeklyChecklistTitle => 'Weekly Review Checklist';

  @override
  String get checkTransactionsItem => 'Check transactions';

  @override
  String get updateSavingsItem => 'Update savings';

  @override
  String get noteUpcomingBillsItem => 'Note upcoming bills';

  @override
  String get saveWorksheet => 'Save Worksheet';

  @override
  String get worksheetSaved => 'Worksheet saved';

  @override
  String get disclaimerTitle => 'Planning Note';

  @override
  String get disclaimerBody =>
      'Examples are illustrations, not guarantees. Your plan must fit your real income and obligations—never skip necessary expenses to match an example.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get emptyStateMessage =>
      'Nothing here yet. Start by entering your details.';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get toggleThemeTooltip => 'Toggle light/dark theme';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsAccentColor => 'Accent Color';

  @override
  String get accentEmerald => 'Emerald';

  @override
  String get accentOcean => 'Ocean';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentRose => 'Rose';

  @override
  String get splashTagline => 'Every rupee has a purpose';

  @override
  String get splashFooter => 'Calm monthly planning in ₹';

  @override
  String get onboardingStep => 'Step 1 of 1';

  @override
  String get onboardingTime => 'Takes 30 seconds';

  @override
  String get onboardingTitle => 'Set your monthly take-home';

  @override
  String get onboardingSubtitle =>
      'We\'ll split it into Essentials (52%), Savings (24%), and Flexible (24%). You can adjust anytime.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingStep1Title => 'What\'s your monthly take-home salary?';

  @override
  String get onboardingStep1Note =>
      'Stored privately on this device. You can change it anytime.';

  @override
  String get onboardingStep2Title => 'Here\'s your starting split';

  @override
  String get onboardingStep2Subtitle =>
      'A balanced 52 / 24 / 24 starting point you can fine-tune later.';

  @override
  String get onboardingStep3Title => 'What are you saving for?';

  @override
  String get onboardingStep3Subtitle =>
      'Set a simple 12-month goal to track your progress.';

  @override
  String get onboardingGoalHint => 'Emergency Fund';

  @override
  String get onboardingStart => 'Start Planning';
}
