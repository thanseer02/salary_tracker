import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Salary Planner'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navTracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get navTracker;

  /// No description provided for @navWorksheet.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get navWorksheet;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get homeTitle;

  /// No description provided for @homeBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Left to assign'**
  String get homeBalanceLabel;

  /// No description provided for @homeIncomeSummary.
  ///
  /// In en, this message translates to:
  /// **'Income {amount} • 3 buckets set'**
  String homeIncomeSummary(String amount);

  /// No description provided for @homeSavingsGoal.
  ///
  /// In en, this message translates to:
  /// **'Savings Goal'**
  String get homeSavingsGoal;

  /// No description provided for @homeDailyFlex.
  ///
  /// In en, this message translates to:
  /// **'Daily Flex'**
  String get homeDailyFlex;

  /// No description provided for @homePerDay.
  ///
  /// In en, this message translates to:
  /// **'{days} days this month'**
  String homePerDay(int days);

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeNoPendingBills.
  ///
  /// In en, this message translates to:
  /// **'All caught up — no pending bills.'**
  String get homeNoPendingBills;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeActionSplit.
  ///
  /// In en, this message translates to:
  /// **'Edit Split'**
  String get homeActionSplit;

  /// No description provided for @homeActionWorksheet.
  ///
  /// In en, this message translates to:
  /// **'Worksheet'**
  String get homeActionWorksheet;

  /// No description provided for @homeActionReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get homeActionReport;

  /// No description provided for @homeBalancedHint.
  ///
  /// In en, this message translates to:
  /// **'Every rupee has a purpose'**
  String get homeBalancedHint;

  /// No description provided for @homeUnbalancedHint.
  ///
  /// In en, this message translates to:
  /// **'Adjust allocations in Worksheet'**
  String get homeUnbalancedHint;

  /// No description provided for @homeDuePrefix.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String homeDuePrefix(String date);

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Reports'**
  String get reportsTitle;

  /// No description provided for @generateReport.
  ///
  /// In en, this message translates to:
  /// **'Generate PDF Report'**
  String get generateReport;

  /// No description provided for @generatingReport.
  ///
  /// In en, this message translates to:
  /// **'Generating report...'**
  String get generatingReport;

  /// No description provided for @savePdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get savePdf;

  /// No description provided for @sharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share Report'**
  String get sharePdf;

  /// No description provided for @printPdf.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printPdf;

  /// No description provided for @reportSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} Summary'**
  String reportSummaryTitle(String month);

  /// No description provided for @reportBillsSummary.
  ///
  /// In en, this message translates to:
  /// **'Bills: {paid} paid • {pending} pending'**
  String reportBillsSummary(int paid, int pending);

  /// No description provided for @reportSavedFile.
  ///
  /// In en, this message translates to:
  /// **'Saved as salary-report-{month}.pdf'**
  String reportSavedFile(String month);

  /// No description provided for @reportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String reportSavedTo(String path);

  /// No description provided for @reportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Preview'**
  String get reportPreviewTitle;

  /// No description provided for @salaryPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Salary Plan'**
  String get salaryPlanTitle;

  /// No description provided for @monthlyTakeHomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Take-Home Income'**
  String get monthlyTakeHomeLabel;

  /// No description provided for @splitPercentagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Split Percentages'**
  String get splitPercentagesTitle;

  /// No description provided for @essentialsLabel.
  ///
  /// In en, this message translates to:
  /// **'Essentials / Needs'**
  String get essentialsLabel;

  /// No description provided for @savingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savingsLabel;

  /// No description provided for @flexibleLabel.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get flexibleLabel;

  /// No description provided for @totalPercentageLabel.
  ///
  /// In en, this message translates to:
  /// **'Total: {percent}%'**
  String totalPercentageLabel(int percent);

  /// No description provided for @percentageMustEqual100.
  ///
  /// In en, this message translates to:
  /// **'Percentages must total 100%'**
  String get percentageMustEqual100;

  /// No description provided for @computedAmountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Breakdown'**
  String get computedAmountsTitle;

  /// No description provided for @annualSavingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Annual Savings (12 months)'**
  String get annualSavingsLabel;

  /// No description provided for @annualSavingsNote.
  ///
  /// In en, this message translates to:
  /// **'Regular savings total, not investment return'**
  String get annualSavingsNote;

  /// No description provided for @dailyFlexibleBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Flexible Budget'**
  String get dailyFlexibleBudgetLabel;

  /// No description provided for @daysInMonthNote.
  ///
  /// In en, this message translates to:
  /// **'Based on {days} days in current month'**
  String daysInMonthNote(int days);

  /// No description provided for @realisticSavingsToggle.
  ///
  /// In en, this message translates to:
  /// **'Savings target not affordable? Set realistic amount'**
  String get realisticSavingsToggle;

  /// No description provided for @realisticSavingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Realistic Monthly Savings'**
  String get realisticSavingsLabel;

  /// No description provided for @savePlan.
  ///
  /// In en, this message translates to:
  /// **'Save Plan'**
  String get savePlan;

  /// No description provided for @editSplit.
  ///
  /// In en, this message translates to:
  /// **'Edit Split'**
  String get editSplit;

  /// No description provided for @editIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit Income'**
  String get editIncome;

  /// No description provided for @splitLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Sliders always total 100%'**
  String get splitLockedHint;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Salary plan saved'**
  String get planSaved;

  /// No description provided for @trackerTitle.
  ///
  /// In en, this message translates to:
  /// **'12-Month Tracker'**
  String get trackerTitle;

  /// No description provided for @goalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal Name'**
  String get goalNameLabel;

  /// No description provided for @startMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Month'**
  String get startMonthLabel;

  /// No description provided for @monthlyTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Target'**
  String get monthlyTargetLabel;

  /// No description provided for @annualTargetProgress.
  ///
  /// In en, this message translates to:
  /// **'Annual Progress'**
  String get annualTargetProgress;

  /// No description provided for @savedOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target}'**
  String savedOfTarget(String saved, String target);

  /// No description provided for @missedMonthGuidance.
  ///
  /// In en, this message translates to:
  /// **'Update the plan instead of borrowing to meet a savings target.'**
  String get missedMonthGuidance;

  /// No description provided for @colMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get colMonth;

  /// No description provided for @colTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get colTarget;

  /// No description provided for @colActual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get colActual;

  /// No description provided for @colTotalSaved.
  ///
  /// In en, this message translates to:
  /// **'Total Saved'**
  String get colTotalSaved;

  /// No description provided for @missedBadge.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missedBadge;

  /// No description provided for @onTrackBadge.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get onTrackBadge;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit Goal'**
  String get editGoal;

  /// No description provided for @tapToLog.
  ///
  /// In en, this message translates to:
  /// **'Tap to log'**
  String get tapToLog;

  /// No description provided for @currentMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get currentMonthLabel;

  /// No description provided for @logSavingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Actual Savings'**
  String get logSavingsTitle;

  /// No description provided for @saveTracker.
  ///
  /// In en, this message translates to:
  /// **'Save Tracker'**
  String get saveTracker;

  /// No description provided for @trackerSaved.
  ///
  /// In en, this message translates to:
  /// **'Tracker saved'**
  String get trackerSaved;

  /// No description provided for @worksheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Worksheet'**
  String get worksheetTitle;

  /// No description provided for @worksheetTabSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get worksheetTabSummary;

  /// No description provided for @worksheetTabBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get worksheetTabBills;

  /// No description provided for @worksheetTabReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get worksheetTabReview;

  /// No description provided for @worksheetLeftToAssign.
  ///
  /// In en, this message translates to:
  /// **'Left to assign'**
  String get worksheetLeftToAssign;

  /// No description provided for @worksheetAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Adjust allocations to balance the month'**
  String get worksheetAdjustHint;

  /// No description provided for @worksheetBillsSummary.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid • {pending} pending'**
  String worksheetBillsSummary(String paid, String pending);

  /// No description provided for @billDeleted.
  ///
  /// In en, this message translates to:
  /// **'Bill removed'**
  String get billDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @selectMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get selectMonthLabel;

  /// No description provided for @essentialsBillsDebtLabel.
  ///
  /// In en, this message translates to:
  /// **'Essentials + Bills + Debt Payments'**
  String get essentialsBillsDebtLabel;

  /// No description provided for @plannedSavingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Planned Savings'**
  String get plannedSavingsLabel;

  /// No description provided for @flexibleSpendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Flexible Spending'**
  String get flexibleSpendingLabel;

  /// No description provided for @balanceCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Balance Check'**
  String get balanceCheckTitle;

  /// No description provided for @everyRupeeHasPurpose.
  ///
  /// In en, this message translates to:
  /// **'Every rupee has a purpose'**
  String get everyRupeeHasPurpose;

  /// No description provided for @remainingAmount.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String remainingAmount(String amount);

  /// No description provided for @overBudgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Over by: {amount}'**
  String overBudgetAmount(String amount);

  /// No description provided for @upcomingBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Bills'**
  String get upcomingBillsTitle;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add Bill'**
  String get addBill;

  /// No description provided for @editBill.
  ///
  /// In en, this message translates to:
  /// **'Edit Bill'**
  String get editBill;

  /// No description provided for @billNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Bill Name'**
  String get billNameLabel;

  /// No description provided for @billAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get billAmountLabel;

  /// No description provided for @billDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get billDueDateLabel;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get markPaid;

  /// No description provided for @noBillsYet.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bills added yet.'**
  String get noBillsYet;

  /// No description provided for @spendingHabitLabel.
  ///
  /// In en, this message translates to:
  /// **'One spending habit I will change'**
  String get spendingHabitLabel;

  /// No description provided for @weeklyChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Review Checklist'**
  String get weeklyChecklistTitle;

  /// No description provided for @checkTransactionsItem.
  ///
  /// In en, this message translates to:
  /// **'Check transactions'**
  String get checkTransactionsItem;

  /// No description provided for @updateSavingsItem.
  ///
  /// In en, this message translates to:
  /// **'Update savings'**
  String get updateSavingsItem;

  /// No description provided for @noteUpcomingBillsItem.
  ///
  /// In en, this message translates to:
  /// **'Note upcoming bills'**
  String get noteUpcomingBillsItem;

  /// No description provided for @saveWorksheet.
  ///
  /// In en, this message translates to:
  /// **'Save Worksheet'**
  String get saveWorksheet;

  /// No description provided for @worksheetSaved.
  ///
  /// In en, this message translates to:
  /// **'Worksheet saved'**
  String get worksheetSaved;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Planning Note'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'Examples are illustrations, not guarantees. Your plan must fit your real income and obligations—never skip necessary expenses to match an example.'**
  String get disclaimerBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @emptyStateMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Start by entering your details.'**
  String get emptyStateMessage;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @toggleThemeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle light/dark theme'**
  String get toggleThemeTooltip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get settingsAccentColor;

  /// No description provided for @accentEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get accentEmerald;

  /// No description provided for @accentOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get accentOcean;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Every rupee has a purpose'**
  String get splashTagline;

  /// No description provided for @splashFooter.
  ///
  /// In en, this message translates to:
  /// **'Calm monthly planning in ₹'**
  String get splashFooter;

  /// No description provided for @onboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 1'**
  String get onboardingStep;

  /// No description provided for @onboardingTime.
  ///
  /// In en, this message translates to:
  /// **'Takes 30 seconds'**
  String get onboardingTime;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your monthly take-home'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll split it into Essentials (52%), Savings (24%), and Flexible (24%). You can adjust anytime.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'What\'s your monthly take-home salary?'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Note.
  ///
  /// In en, this message translates to:
  /// **'Stored privately on this device. You can change it anytime.'**
  String get onboardingStep1Note;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Here\'s your starting split'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'A balanced 52 / 24 / 24 starting point you can fine-tune later.'**
  String get onboardingStep2Subtitle;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'What are you saving for?'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Set a simple 12-month goal to track your progress.'**
  String get onboardingStep3Subtitle;

  /// No description provided for @onboardingGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Emergency Fund'**
  String get onboardingGoalHint;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start Planning'**
  String get onboardingStart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
