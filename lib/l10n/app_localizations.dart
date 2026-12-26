import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
  ];

  /// Tile on the More screen (owners only) and title of the delete-account screen. The Terms of Use refer to it as More → Delete account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTile;

  /// No description provided for @deleteAccountTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Close your account and your shops'**
  String get deleteAccountTileSubtitle;

  /// No description provided for @deleteAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account closes it and every shop you own.'**
  String get deleteAccountIntro;

  /// No description provided for @deleteAccountPointSignOut.
  ///
  /// In en, this message translates to:
  /// **'You and all your sales staff are signed out and can no longer open these shops.'**
  String get deleteAccountPointSignOut;

  /// No description provided for @deleteAccountPointKept.
  ///
  /// In en, this message translates to:
  /// **'Your records are kept closed, not erased, so Koo can restore the account if you contact us.'**
  String get deleteAccountPointKept;

  /// No description provided for @deleteAccountPointRefund.
  ///
  /// In en, this message translates to:
  /// **'Money already paid for a subscription is not refunded.'**
  String get deleteAccountPointRefund;

  /// No description provided for @deleteAccountPointContact.
  ///
  /// In en, this message translates to:
  /// **'Your phone number and email become free to use for a new account.'**
  String get deleteAccountPointContact;

  /// No description provided for @deleteAccountShops.
  ///
  /// In en, this message translates to:
  /// **'Shops that will be closed'**
  String get deleteAccountShops;

  /// No description provided for @deleteAccountDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'Want a copy first? Download your sales and purchases as an Excel file.'**
  String get deleteAccountDownloadHint;

  /// No description provided for @deleteAccountUnsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale recorded offline hasn\'t been sent yet.} other{{count} sales recorded offline haven\'t been sent yet.}} Connect to the internet and let them send before you delete your account.'**
  String deleteAccountUnsent(int count);

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'I understand that my account and shops will be closed.'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountConfirmNeeded.
  ///
  /// In en, this message translates to:
  /// **'Tick the box to confirm'**
  String get deleteAccountConfirmNeeded;

  /// No description provided for @deleteAccountPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Needed to delete your account'**
  String get deleteAccountPasswordHelper;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountDialogTitle;

  /// No description provided for @deleteAccountDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out now. To undo this, contact Koo.'**
  String get deleteAccountDialogMessage;

  /// No description provided for @deleteAccountDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountDialogConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get deleteAccountDone;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription review'**
  String get adminTitle;

  /// No description provided for @adminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plans and manual payment approvals'**
  String get adminSubtitle;

  /// No description provided for @adminSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get adminSignOut;

  /// No description provided for @adminPlansSection.
  ///
  /// In en, this message translates to:
  /// **'Plan prices and payment instructions'**
  String get adminPlansSection;

  /// No description provided for @adminPendingSection.
  ///
  /// In en, this message translates to:
  /// **'Pending payment requests'**
  String get adminPendingSection;

  /// No description provided for @adminNoPending.
  ///
  /// In en, this message translates to:
  /// **'No payment requests are waiting for review.'**
  String get adminNoPending;

  /// No description provided for @adminPriceNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get adminPriceNotSet;

  /// Plan length and price. price is already formatted with its currency, or 'Not set'.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 month · {price}} other{{months} months · {price}}}'**
  String adminPlanLine(int months, String price);

  /// No description provided for @adminPlanAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available to customers'**
  String get adminPlanAvailable;

  /// No description provided for @adminPlanHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden until configured and activated'**
  String get adminPlanHidden;

  /// No description provided for @adminEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get adminEditPlan;

  /// Shop name and plan length of a payment request.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{{shop} · 1 month} other{{shop} · {months} months}}'**
  String adminRequestTitle(String shop, int months);

  /// No description provided for @adminChannelBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get adminChannelBank;

  /// No description provided for @adminChannelMobileMoney.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get adminChannelMobileMoney;

  /// No description provided for @adminChannelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get adminChannelOther;

  /// No description provided for @adminProviderAndTransaction.
  ///
  /// In en, this message translates to:
  /// **'Bank/provider: {provider} · Transaction: {number}'**
  String adminProviderAndTransaction(String provider, String number);

  /// No description provided for @adminOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner: {name}'**
  String adminOwner(String name);

  /// No description provided for @adminReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get adminReject;

  /// No description provided for @adminApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApprove;

  /// No description provided for @adminApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve payment?'**
  String get adminApproveTitle;

  /// No description provided for @adminRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject payment?'**
  String get adminRejectTitle;

  /// No description provided for @adminReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note (optional)'**
  String get adminReviewNote;

  /// No description provided for @adminApprovePlan.
  ///
  /// In en, this message translates to:
  /// **'Approve plan'**
  String get adminApprovePlan;

  /// No description provided for @adminRejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get adminRejectRequest;

  /// No description provided for @adminPlanActivated.
  ///
  /// In en, this message translates to:
  /// **'Plan activated'**
  String get adminPlanActivated;

  /// No description provided for @adminRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Payment request rejected'**
  String get adminRequestRejected;

  /// No description provided for @adminConfigureTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure {months} month plan'**
  String adminConfigureTitle(String months);

  /// No description provided for @adminPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get adminPrice;

  /// No description provided for @adminCurrencyCode.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get adminCurrencyCode;

  /// No description provided for @adminPaymentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Payment instructions'**
  String get adminPaymentInstructions;

  /// No description provided for @adminMakeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Make available to customers'**
  String get adminMakeAvailable;

  /// No description provided for @adminSavePlan.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get adminSavePlan;

  /// No description provided for @authTitleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authTitleSignIn;

  /// No description provided for @authTitleRegister.
  ///
  /// In en, this message translates to:
  /// **'Set up your shop'**
  String get authTitleRegister;

  /// No description provided for @authSubtitleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see what’s happening in your shop.'**
  String get authSubtitleSignIn;

  /// No description provided for @authSubtitleRegister.
  ///
  /// In en, this message translates to:
  /// **'Create your owner account to get started.'**
  String get authSubtitleRegister;

  /// No description provided for @authNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authNameLabel;

  /// No description provided for @authNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get authNameEmpty;

  /// No description provided for @authShopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get authShopNameLabel;

  /// Label of the single sign-in field that takes a phone number or an email. Also used on the reset password screen.
  ///
  /// In en, this message translates to:
  /// **'Phone or email'**
  String get authIdentifierLabel;

  /// No description provided for @authIdentifierHint.
  ///
  /// In en, this message translates to:
  /// **'0911 223 344 or name@example.com'**
  String get authIdentifierHint;

  /// Under the phone-or-email field when creating an account: the phone or email they did not type can be added later.
  ///
  /// In en, this message translates to:
  /// **'You can add the other one later'**
  String get authIdentifierHelperRegister;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Password validation error. Also used on the reset password screen.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters'**
  String get authPasswordTooShort;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create shop account'**
  String get authCreateAccountButton;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInButton;

  /// No description provided for @authSwitchToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already set up? Sign in'**
  String get authSwitchToSignIn;

  /// No description provided for @authSwitchToRegister.
  ///
  /// In en, this message translates to:
  /// **'First time here? Create a shop account'**
  String get authSwitchToRegister;

  /// No description provided for @authFreeTrialNote.
  ///
  /// In en, this message translates to:
  /// **'Your shop starts with a free trial.'**
  String get authFreeTrialNote;

  /// No description provided for @signupTelegramTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish sign-up in Telegram'**
  String get signupTelegramTitle;

  /// No description provided for @signupTelegramBody.
  ///
  /// In en, this message translates to:
  /// **'Open the Koo bot and press Start. Your account is created then. The link works for 30 minutes.'**
  String get signupTelegramBody;

  /// No description provided for @signupOpenTelegram.
  ///
  /// In en, this message translates to:
  /// **'Open Telegram'**
  String get signupOpenTelegram;

  /// No description provided for @signupCheckButton.
  ///
  /// In en, this message translates to:
  /// **'I pressed Start'**
  String get signupCheckButton;

  /// No description provided for @signupWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your account is not ready yet. Press Start in the Koo bot, then tap this button again.'**
  String get signupWaiting;

  /// No description provided for @signupBackToForm.
  ///
  /// In en, this message translates to:
  /// **'Back to the form'**
  String get signupBackToForm;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Koo'**
  String get appTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get tabStock;

  /// No description provided for @tabSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get tabSales;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @tabMySales.
  ///
  /// In en, this message translates to:
  /// **'My sales'**
  String get tabMySales;

  /// No description provided for @tabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tabAccount;

  /// No description provided for @shopBarActive.
  ///
  /// In en, this message translates to:
  /// **'Active shop'**
  String get shopBarActive;

  /// No description provided for @shopBarLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading shop…'**
  String get shopBarLoading;

  /// No description provided for @shopBarNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No active plan'**
  String get shopBarNoPlan;

  /// No description provided for @shopBarSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get shopBarSwitch;

  /// No description provided for @shopBarShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get shopBarShops;

  /// Twelve short month names separated by single spaces, January first.
  ///
  /// In en, this message translates to:
  /// **'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'**
  String get monthsShort;

  /// No description provided for @saleFallback.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get saleFallback;

  /// No description provided for @itemFallback.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemFallback;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your internet connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorBadResponse.
  ///
  /// In en, this message translates to:
  /// **'The server sent a reply Koo could not read.'**
  String get errorBadResponse;

  /// No description provided for @errorRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong (error {status}). Please try again.'**
  String errorRequestFailed(int status);

  /// No description provided for @identifierEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number or email'**
  String get identifierEmpty;

  /// No description provided for @identifierBadEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get identifierBadEmail;

  /// No description provided for @identifierBadPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number, like 0911 223 344'**
  String get identifierBadPhone;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageFollowPhone.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get languageFollowPhone;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language Koo uses on this phone'**
  String get languageSubtitle;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in details'**
  String get contactTitle;

  /// No description provided for @contactIntro.
  ///
  /// In en, this message translates to:
  /// **'You can sign in with either one. Reset codes go by SMS to your phone or by email.'**
  String get contactIntro;

  /// No description provided for @contactPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get contactPhoneLabel;

  /// Error when both phone and email are empty: at least one must stay.
  ///
  /// In en, this message translates to:
  /// **'Keep a phone number or an email'**
  String get contactKeepOne;

  /// No description provided for @contactEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmailLabel;

  /// No description provided for @contactCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get contactCurrentPasswordLabel;

  /// No description provided for @contactCurrentPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Needed to change how you sign in'**
  String get contactCurrentPasswordHelper;

  /// No description provided for @contactCurrentPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get contactCurrentPasswordEmpty;

  /// No description provided for @contactSaved.
  ///
  /// In en, this message translates to:
  /// **'Sign-in details saved'**
  String get contactSaved;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your shop, at a glance'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get dashboardSignOut;

  /// No description provided for @dashboardTodaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today’s sales'**
  String get dashboardTodaysSales;

  /// Small badge in capitals; keep it very short.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get dashboardTodayBadge;

  /// No description provided for @dashboardGrossProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross profit'**
  String get dashboardGrossProfit;

  /// No description provided for @dashboardNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get dashboardNetProfit;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get dashboardQuickActions;

  /// Short tile label, one line.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get dashboardNewSale;

  /// Short tile label, one line.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get dashboardAddProduct;

  /// Short tile label, one line.
  ///
  /// In en, this message translates to:
  /// **'Receive stock'**
  String get dashboardReceiveStock;

  /// No description provided for @dashboardStockSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Stock snapshot'**
  String get dashboardStockSnapshot;

  /// No description provided for @dashboardViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get dashboardViewAll;

  /// No description provided for @dashboardUnitsInStock.
  ///
  /// In en, this message translates to:
  /// **'Units in stock'**
  String get dashboardUnitsInStock;

  /// No description provided for @dashboardStockCostValue.
  ///
  /// In en, this message translates to:
  /// **'Stock cost value'**
  String get dashboardStockCostValue;

  /// No description provided for @dashboardAtReorderLevel.
  ///
  /// In en, this message translates to:
  /// **'At reorder level'**
  String get dashboardAtReorderLevel;

  /// No description provided for @dashboardRecentSales.
  ///
  /// In en, this message translates to:
  /// **'Recent sales'**
  String get dashboardRecentSales;

  /// No description provided for @dashboardNoSales.
  ///
  /// In en, this message translates to:
  /// **'No sales yet'**
  String get dashboardNoSales;

  /// No description provided for @dashboardNoSalesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your completed sales will show up here.'**
  String get dashboardNoSalesMessage;

  /// Shown after a sale's date when the sale was voided (cancelled).
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get dashboardVoided;

  /// Tile on the More screen (owners only) that opens the Excel export.
  ///
  /// In en, this message translates to:
  /// **'Download sales and purchases'**
  String get exportTile;

  /// No description provided for @exportTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Excel file for up to one month'**
  String get exportTileSubtitle;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Download to Excel'**
  String get exportTitle;

  /// No description provided for @exportIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a period of up to one month (31 days). The file has a summary, every sale with its seller, every item sold, and every purchase.'**
  String get exportIntro;

  /// No description provided for @exportFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get exportFrom;

  /// No description provided for @exportTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get exportTo;

  /// No description provided for @exportThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get exportThisMonth;

  /// No description provided for @exportLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get exportLastMonth;

  /// No description provided for @exportLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get exportLast7Days;

  /// No description provided for @exportDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String exportDays(int count);

  /// No description provided for @exportTooLong.
  ///
  /// In en, this message translates to:
  /// **'Choose a period of one month (31 days) or less.'**
  String get exportTooLong;

  /// No description provided for @exportButton.
  ///
  /// In en, this message translates to:
  /// **'Download Excel'**
  String get exportButton;

  /// Text sent with the Excel file when sharing it.
  ///
  /// In en, this message translates to:
  /// **'Koo sales and purchases, {from} – {to}'**
  String exportShareText(String from, String to);

  /// No description provided for @exportOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Needs internet. Sales recorded offline appear once they are sent.'**
  String get exportOfflineNote;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotTitle;

  /// No description provided for @forgotHeading.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotHeading;

  /// No description provided for @forgotIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the phone number or email you sign in with. We’ll send you a 6-digit code by SMS or email.'**
  String get forgotIntro;

  /// No description provided for @forgotSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get forgotSendCode;

  /// No description provided for @forgotCodeSentFallback.
  ///
  /// In en, this message translates to:
  /// **'Check your messages for a 6-digit code.'**
  String get forgotCodeSentFallback;

  /// No description provided for @forgotPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get forgotPasswordChanged;

  /// No description provided for @forgotCheckPhone.
  ///
  /// In en, this message translates to:
  /// **'Check your phone'**
  String get forgotCheckPhone;

  /// No description provided for @forgotCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get forgotCheckEmail;

  /// identifier is the phone number or email the code was sent to.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to {identifier} and choose a new password.'**
  String forgotEnterCodeFor(String identifier);

  /// No description provided for @forgotCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get forgotCodeLabel;

  /// No description provided for @forgotCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits we sent you'**
  String get forgotCodeInvalid;

  /// No description provided for @forgotNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get forgotNewPasswordLabel;

  /// No description provided for @forgotNewPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get forgotNewPasswordHelper;

  /// No description provided for @forgotPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most 128 characters'**
  String get forgotPasswordTooLong;

  /// No description provided for @forgotSetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get forgotSetNewPassword;

  /// Disabled button with a countdown in seconds until a new code can be sent.
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {seconds}s'**
  String forgotResendIn(int seconds);

  /// No description provided for @forgotResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get forgotResend;

  /// No description provided for @forgotChangePhone.
  ///
  /// In en, this message translates to:
  /// **'Change phone'**
  String get forgotChangePhone;

  /// No description provided for @forgotChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get forgotChangeEmail;

  /// Stock tab title for the shop owner (sales staff see the plain Stock tab label).
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryTitleOwner;

  /// Subtitle under the Stock tab title. low = products at or below their low stock level.
  ///
  /// In en, this message translates to:
  /// **'{products, plural, =1{1 product} other{{products} products}} · {low} need attention'**
  String inventorySummary(int products, int low);

  /// No description provided for @inventoryAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get inventoryAddProduct;

  /// Tooltip of the button that makes a printable PDF of barcode labels for the products on screen.
  ///
  /// In en, this message translates to:
  /// **'Print labels'**
  String get inventoryPrintLabels;

  /// Subject and text used when the product labels PDF is shared.
  ///
  /// In en, this message translates to:
  /// **'Koo product labels'**
  String get inventoryLabelsShareText;

  /// No description provided for @inventorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name or SKU'**
  String get inventorySearchHint;

  /// Filter chip that shows only products running low.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get inventoryLowStock;

  /// No description provided for @inventoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get inventoryEmptyTitle;

  /// No description provided for @inventoryNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get inventoryNothingFound;

  /// No description provided for @inventoryNothingFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another name or SKU.'**
  String get inventoryNothingFoundMessage;

  /// No description provided for @inventoryEmptyOwnerMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your products to start keeping track.'**
  String get inventoryEmptyOwnerMessage;

  /// No description provided for @inventoryEmptyStaffMessage.
  ///
  /// In en, this message translates to:
  /// **'The shop owner has not added products yet.'**
  String get inventoryEmptyStaffMessage;

  /// No description provided for @inventoryNeedCategory.
  ///
  /// In en, this message translates to:
  /// **'Add a category first in More → Manage categories'**
  String get inventoryNeedCategory;

  /// No description provided for @inventorySkuLabel.
  ///
  /// In en, this message translates to:
  /// **'SKU {sku}'**
  String inventorySkuLabel(String sku);

  /// Short label under the number of units in stock.
  ///
  /// In en, this message translates to:
  /// **'On hand'**
  String get inventoryOnHand;

  /// No description provided for @inventorySellPrice.
  ///
  /// In en, this message translates to:
  /// **'Sell price'**
  String get inventorySellPrice;

  /// No description provided for @inventoryCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get inventoryCost;

  /// Short label under the stock level at which the product should be bought again.
  ///
  /// In en, this message translates to:
  /// **'Reorder at'**
  String get inventoryReorderAt;

  /// No description provided for @inventoryCategoryLine.
  ///
  /// In en, this message translates to:
  /// **'Category · {category}'**
  String inventoryCategoryLine(String category);

  /// No description provided for @inventoryUncategorised.
  ///
  /// In en, this message translates to:
  /// **'Uncategorised'**
  String get inventoryUncategorised;

  /// No description provided for @inventoryRunningLow.
  ///
  /// In en, this message translates to:
  /// **'Running low. Let the shop owner know so it can be restocked.'**
  String get inventoryRunningLow;

  /// No description provided for @inventoryInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock.'**
  String get inventoryInStock;

  /// No description provided for @inventoryEditProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get inventoryEditProduct;

  /// No description provided for @inventoryAdjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust stock'**
  String get inventoryAdjustStock;

  /// No description provided for @inventoryViewHistory.
  ///
  /// In en, this message translates to:
  /// **'View stock history'**
  String get inventoryViewHistory;

  /// No description provided for @inventoryHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock history'**
  String get inventoryHistoryTitle;

  /// No description provided for @inventoryHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count, plural, =1{1 recent movement} other{{count} recent movements}}'**
  String inventoryHistorySubtitle(String name, int count);

  /// No description provided for @inventoryNoMovements.
  ///
  /// In en, this message translates to:
  /// **'No movements'**
  String get inventoryNoMovements;

  /// No description provided for @inventoryNoMovementsMessage.
  ///
  /// In en, this message translates to:
  /// **'Stock activity will appear here.'**
  String get inventoryNoMovementsMessage;

  /// Stock history reason the server records when stock leaves through a sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get inventoryReasonSale;

  /// No description provided for @inventoryReasonPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase received'**
  String get inventoryReasonPurchase;

  /// Stock history reason when a sale is voided and its stock comes back. receipt = receipt number.
  ///
  /// In en, this message translates to:
  /// **'Void {receipt}'**
  String inventoryReasonVoid(String receipt);

  /// No description provided for @inventoryMovementIn.
  ///
  /// In en, this message translates to:
  /// **'Stock in'**
  String get inventoryMovementIn;

  /// No description provided for @inventoryMovementOut.
  ///
  /// In en, this message translates to:
  /// **'Stock out'**
  String get inventoryMovementOut;

  /// No description provided for @inventoryMovementAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get inventoryMovementAdjustment;

  /// No description provided for @inventoryNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get inventoryNoCategory;

  /// Small capitalised badge on a product that is running low.
  ///
  /// In en, this message translates to:
  /// **'LOW'**
  String get inventoryBadgeLow;

  /// No description provided for @inventoryBadgeInStock.
  ///
  /// In en, this message translates to:
  /// **'IN STOCK'**
  String get inventoryBadgeInStock;

  /// No description provided for @inventoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get inventoryRequired;

  /// No description provided for @inventoryInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get inventoryInvalidAmount;

  /// No description provided for @inventoryWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Use a whole number'**
  String get inventoryWholeNumber;

  /// No description provided for @inventoryPhotoCameraError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera: {error}'**
  String inventoryPhotoCameraError(String error);

  /// No description provided for @inventoryPhotoGalleryError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the photo library: {error}'**
  String inventoryPhotoGalleryError(String error);

  /// No description provided for @inventoryPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get inventoryPhotoOptional;

  /// Button that takes a product photo with the camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get inventoryPhotoTake;

  /// Button that picks a product photo from the phone's photos.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get inventoryPhotoGallery;

  /// No description provided for @inventoryAddAProduct.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get inventoryAddAProduct;

  /// No description provided for @inventoryProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get inventoryProductName;

  /// No description provided for @inventorySkuField.
  ///
  /// In en, this message translates to:
  /// **'SKU / item code'**
  String get inventorySkuField;

  /// No description provided for @inventoryCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get inventoryCategory;

  /// No description provided for @inventoryCostPrice.
  ///
  /// In en, this message translates to:
  /// **'Cost price'**
  String get inventoryCostPrice;

  /// No description provided for @inventorySellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get inventorySellingPrice;

  /// Field label: the number of units at which the product counts as low stock.
  ///
  /// In en, this message translates to:
  /// **'Low stock alert at'**
  String get inventoryLowStockAlert;

  /// Units in stock when the product is first added; also a stock history reason.
  ///
  /// In en, this message translates to:
  /// **'Opening stock'**
  String get inventoryOpeningStock;

  /// No description provided for @inventorySaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get inventorySaveChanges;

  /// No description provided for @inventorySaveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get inventorySaveProduct;

  /// No description provided for @inventoryProductUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated'**
  String get inventoryProductUpdated;

  /// No description provided for @inventoryProductAdded.
  ///
  /// In en, this message translates to:
  /// **'Product added'**
  String get inventoryProductAdded;

  /// No description provided for @inventoryPhotoNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The product was saved, but its photo was not: {error}'**
  String inventoryPhotoNotSaved(String error);

  /// No description provided for @inventoryAdjustSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · {quantity} on hand'**
  String inventoryAdjustSubtitle(String name, String quantity);

  /// No description provided for @inventoryAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get inventoryAddStock;

  /// No description provided for @inventoryQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get inventoryQuantity;

  /// No description provided for @inventoryReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get inventoryReason;

  /// No description provided for @inventorySaveAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Save adjustment'**
  String get inventorySaveAdjustment;

  /// No description provided for @inventoryStockUpdated.
  ///
  /// In en, this message translates to:
  /// **'Stock updated'**
  String get inventoryStockUpdated;

  /// Category filter chip on the Stock tab that shows every product.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryAllCategories;

  /// No description provided for @inventoryProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String inventoryProductCount(int count);

  /// No description provided for @inventoryCategoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No products in this category yet.'**
  String get inventoryCategoryEmptyMessage;

  /// No description provided for @inventoryPrintDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Print barcode labels'**
  String get inventoryPrintDialogTitle;

  /// No description provided for @inventoryPrintDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Preparing 1 label. Do you want to include the selling price?} other{Preparing {count} labels. Do you want to include the selling price?}}'**
  String inventoryPrintDialogMessage(int count);

  /// No description provided for @inventoryIncludePrice.
  ///
  /// In en, this message translates to:
  /// **'Include selling price'**
  String get inventoryIncludePrice;

  /// No description provided for @inventoryIncludePriceHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to print name and barcode only'**
  String get inventoryIncludePriceHint;

  /// No description provided for @inventoryPrintAction.
  ///
  /// In en, this message translates to:
  /// **'Print labels'**
  String get inventoryPrintAction;

  /// No description provided for @inventoryPrintOneLabel.
  ///
  /// In en, this message translates to:
  /// **'Print barcode'**
  String get inventoryPrintOneLabel;

  /// No description provided for @inventoryAddToRequested.
  ///
  /// In en, this message translates to:
  /// **'Add \"{query}\" to requested list'**
  String inventoryAddToRequested(String query);

  /// No description provided for @inventoryRequestedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Customer requests'**
  String get inventoryRequestedTooltip;

  /// Title of the screen with the Terms of Use and the Privacy Policy, and of its tile on the More screen.
  ///
  /// In en, this message translates to:
  /// **'Terms and privacy'**
  String get legalTitle;

  /// No description provided for @legalTermsTab.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTermsTab;

  /// No description provided for @legalPrivacyTab.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyTab;

  /// No description provided for @legalTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How Koo works and how we protect your data'**
  String get legalTileSubtitle;

  /// Shown under the sign-up form.
  ///
  /// In en, this message translates to:
  /// **'By creating an account, you agree to Koo\'s Terms of Use and Privacy Policy.'**
  String get authLegalNotice;

  /// Button under authLegalNotice that opens the Terms of Use and Privacy Policy.
  ///
  /// In en, this message translates to:
  /// **'Read them'**
  String get authLegalRead;

  /// No description provided for @lockLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Koo is locked'**
  String get lockLockedTitle;

  /// No description provided for @lockEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get lockEnterPin;

  /// account is the signed-in person's name, email or phone.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN for {account}'**
  String lockEnterPinFor(String account);

  /// No description provided for @lockWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get lockWrongPin;

  /// No description provided for @lockTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong PINs. Try again in {seconds}s.'**
  String lockTooManyTries(int seconds);

  /// No description provided for @lockForgotPinSignOut.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN? Sign out'**
  String get lockForgotPinSignOut;

  /// No description provided for @lockSignOutWarning.
  ///
  /// In en, this message translates to:
  /// **'Signing out removes the PIN. Sign in again with your account password.'**
  String get lockSignOutWarning;

  /// No description provided for @lockSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get lockSignOut;

  /// No description provided for @lockAppLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get lockAppLockTitle;

  /// No description provided for @lockRequirePin.
  ///
  /// In en, this message translates to:
  /// **'Require a PIN to open Koo'**
  String get lockRequirePin;

  /// No description provided for @lockPinOn.
  ///
  /// In en, this message translates to:
  /// **'{length}-digit PIN is on'**
  String lockPinOn(int length);

  /// No description provided for @lockOff.
  ///
  /// In en, this message translates to:
  /// **'Off — anyone with this phone can open Koo'**
  String get lockOff;

  /// No description provided for @lockChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get lockChangePin;

  /// Help text on the app lock settings screen. The quoted button name must match lockForgotPinSignOut.
  ///
  /// In en, this message translates to:
  /// **'The PIN only protects Koo on this phone. Koo locks when it opens and when you come back after 30 seconds away.\n\nForgot your PIN? Choose \"Forgot PIN? Sign out\" on the lock screen and sign in again with your account password. Signing out always removes the PIN.'**
  String get lockHelp;

  /// No description provided for @lockAppLockOn.
  ///
  /// In en, this message translates to:
  /// **'App lock on'**
  String get lockAppLockOn;

  /// No description provided for @lockAppLockOff.
  ///
  /// In en, this message translates to:
  /// **'App lock off'**
  String get lockAppLockOff;

  /// No description provided for @lockConfirmToTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to turn off app lock'**
  String get lockConfirmToTurnOff;

  /// No description provided for @lockEnterCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get lockEnterCurrentPin;

  /// No description provided for @lockPinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get lockPinChanged;

  /// No description provided for @lockPinsDidNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs didn\'t match. Choose a PIN again.'**
  String get lockPinsDidNotMatch;

  /// No description provided for @lockSetPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get lockSetPinTitle;

  /// No description provided for @lockChoosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a {min}–{max} digit PIN'**
  String lockChoosePin(int min, int max);

  /// No description provided for @lockEnterSameAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get lockEnterSameAgain;

  /// No description provided for @lockConfirmPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get lockConfirmPinTitle;

  /// Screen reader label for the PIN dots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 digit entered} other{{count} digits entered}}'**
  String lockDigitsEntered(int count);

  /// No description provided for @lockDeleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get lockDeleteDigit;

  /// No description provided for @moreStaffHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales staff access'**
  String get moreStaffHeaderSubtitle;

  /// No description provided for @moreSalesStaff.
  ///
  /// In en, this message translates to:
  /// **'Sales staff'**
  String get moreSalesStaff;

  /// No description provided for @moreHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stock in, costs, and settings'**
  String get moreHeaderSubtitle;

  /// No description provided for @moreShopOwner.
  ///
  /// In en, this message translates to:
  /// **'Shop owner'**
  String get moreShopOwner;

  /// No description provided for @moreShopOperations.
  ///
  /// In en, this message translates to:
  /// **'Shop operations'**
  String get moreShopOperations;

  /// No description provided for @moreReceivePurchase.
  ///
  /// In en, this message translates to:
  /// **'Receive a purchase'**
  String get moreReceivePurchase;

  /// No description provided for @moreReceivePurchaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add delivered items into stock'**
  String get moreReceivePurchaseSubtitle;

  /// No description provided for @moreRecordExpense.
  ///
  /// In en, this message translates to:
  /// **'Record an expense'**
  String get moreRecordExpense;

  /// No description provided for @moreRecordExpenseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rent, transport, utilities and more'**
  String get moreRecordExpenseSubtitle;

  /// No description provided for @moreManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get moreManageCategories;

  /// No description provided for @moreCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product category} other{{count} product categories}}'**
  String moreCategoryCount(int count);

  /// No description provided for @moreStaffAccess.
  ///
  /// In en, this message translates to:
  /// **'Sales staff access'**
  String get moreStaffAccess;

  /// No description provided for @moreStaffAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add staff who can record sales and view reports'**
  String get moreStaffAccessSubtitle;

  /// No description provided for @moreStaffPerformance.
  ///
  /// In en, this message translates to:
  /// **'Staff performance'**
  String get moreStaffPerformance;

  /// No description provided for @moreStaffPerformanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales and profit by person, today to this month'**
  String get moreStaffPerformanceSubtitle;

  /// No description provided for @moreNoPurchasesMessage.
  ///
  /// In en, this message translates to:
  /// **'Received stock will appear here.'**
  String get moreNoPurchasesMessage;

  /// No description provided for @moreNoExpensesMessage.
  ///
  /// In en, this message translates to:
  /// **'Record shop running costs to track net profit.'**
  String get moreNoExpensesMessage;

  /// Shown as the category of an expense that has none.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get moreExpenseGeneral;

  /// No description provided for @moreAddProductsFirst.
  ///
  /// In en, this message translates to:
  /// **'Add products before receiving stock.'**
  String get moreAddProductsFirst;

  /// No description provided for @moreSupplierOptional.
  ///
  /// In en, this message translates to:
  /// **'Supplier (optional)'**
  String get moreSupplierOptional;

  /// No description provided for @morePurchaseNotes.
  ///
  /// In en, this message translates to:
  /// **'Purchase description (optional)'**
  String get morePurchaseNotes;

  /// No description provided for @morePurchaseNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add details about this delivery or purchase'**
  String get morePurchaseNotesHint;

  /// No description provided for @moreDeliveredItems.
  ///
  /// In en, this message translates to:
  /// **'Delivered items'**
  String get moreDeliveredItems;

  /// No description provided for @moreUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit cost'**
  String get moreUnitCost;

  /// No description provided for @morePurchaseTotal.
  ///
  /// In en, this message translates to:
  /// **'Purchase total'**
  String get morePurchaseTotal;

  /// No description provided for @moreReceiveStock.
  ///
  /// In en, this message translates to:
  /// **'Receive stock'**
  String get moreReceiveStock;

  /// No description provided for @moreEnterValidCost.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid cost for each selected item.'**
  String get moreEnterValidCost;

  /// No description provided for @morePurchaseReceived.
  ///
  /// In en, this message translates to:
  /// **'Purchase received and stock updated'**
  String get morePurchaseReceived;

  /// No description provided for @moreCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get moreCategories;

  /// No description provided for @moreNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories'**
  String get moreNoCategories;

  /// No description provided for @moreNoCategoriesMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a category to organise your products.'**
  String get moreNoCategoriesMessage;

  /// No description provided for @moreProductCategory.
  ///
  /// In en, this message translates to:
  /// **'Product category'**
  String get moreProductCategory;

  /// No description provided for @moreDeleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get moreDeleteCategoryTitle;

  /// No description provided for @moreDeleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Categories assigned to products cannot be removed.'**
  String moreDeleteCategoryMessage(String name);

  /// No description provided for @moreCategoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get moreCategoryDeleted;

  /// No description provided for @moreAddSalesStaff.
  ///
  /// In en, this message translates to:
  /// **'Add sales staff'**
  String get moreAddSalesStaff;

  /// No description provided for @moreNoSalesStaff.
  ///
  /// In en, this message translates to:
  /// **'No sales staff yet'**
  String get moreNoSalesStaff;

  /// No description provided for @moreNoSalesStaffMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a staff login for recording sales and viewing sales reports.'**
  String get moreNoSalesStaffMessage;

  /// No description provided for @moreSalesAccess.
  ///
  /// In en, this message translates to:
  /// **'Sales access'**
  String get moreSalesAccess;

  /// No description provided for @moreFullNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Full name (optional)'**
  String get moreFullNameOptional;

  /// No description provided for @morePhoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone or email'**
  String get morePhoneOrEmail;

  /// No description provided for @morePhoneOrEmailHint.
  ///
  /// In en, this message translates to:
  /// **'0911 223 344 or name@example.com'**
  String get morePhoneOrEmailHint;

  /// No description provided for @moreStaffSignInHelper.
  ///
  /// In en, this message translates to:
  /// **'They sign in with this'**
  String get moreStaffSignInHelper;

  /// No description provided for @moreStaffPassword.
  ///
  /// In en, this message translates to:
  /// **'Password for staff login'**
  String get moreStaffPassword;

  /// No description provided for @morePasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters'**
  String get morePasswordTooShort;

  /// No description provided for @moreCreateLogin.
  ///
  /// In en, this message translates to:
  /// **'Create login'**
  String get moreCreateLogin;

  /// No description provided for @moreStaffCreated.
  ///
  /// In en, this message translates to:
  /// **'Sales staff login created'**
  String get moreStaffCreated;

  /// No description provided for @moreRemoveStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove sales staff?'**
  String get moreRemoveStaffTitle;

  /// No description provided for @moreRemoveStaffMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from sales staff? They will no longer be able to access this shop.'**
  String moreRemoveStaffMessage(String name);

  /// Used as {name} in moreRemoveStaffMessage when the staff member has no name.
  ///
  /// In en, this message translates to:
  /// **'this person'**
  String get moreThisPerson;

  /// No description provided for @moreStaffRemoved.
  ///
  /// In en, this message translates to:
  /// **'Sales staff removed'**
  String get moreStaffRemoved;

  /// No description provided for @moreSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get moreSignOut;

  /// No description provided for @moreTrialEnded.
  ///
  /// In en, this message translates to:
  /// **'Your free trial has ended'**
  String get moreTrialEnded;

  /// No description provided for @moreTrialDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left in your free trial} other{{count} days left in your free trial}}'**
  String moreTrialDaysLeft(int count);

  /// No description provided for @moreSubscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is active'**
  String get moreSubscriptionActive;

  /// No description provided for @moreSubscriptionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your trial or subscription has ended'**
  String get moreSubscriptionEnded;

  /// No description provided for @moreSubscriptionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Subscription details are unavailable'**
  String get moreSubscriptionUnavailable;

  /// No description provided for @moreShopPlan.
  ///
  /// In en, this message translates to:
  /// **'Shop plan'**
  String get moreShopPlan;

  /// No description provided for @moreStatusTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get moreStatusTrial;

  /// No description provided for @moreStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get moreStatusActive;

  /// No description provided for @moreStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get moreStatusExpired;

  /// No description provided for @moreYourShops.
  ///
  /// In en, this message translates to:
  /// **'Your shops'**
  String get moreYourShops;

  /// No description provided for @moreShopsSubtitleNone.
  ///
  /// In en, this message translates to:
  /// **'Switch shops or add a new one'**
  String get moreShopsSubtitleNone;

  /// Current shop name, then how many shops the user has.
  ///
  /// In en, this message translates to:
  /// **'{shop} · {count, plural, =1{1 shop} other{{count} shops}}'**
  String moreShopsSubtitle(String shop, int count);

  /// No description provided for @moreSignInDetails.
  ///
  /// In en, this message translates to:
  /// **'Sign-in details'**
  String get moreSignInDetails;

  /// No description provided for @moreAddPhoneToo.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number too'**
  String get moreAddPhoneToo;

  /// No description provided for @moreAddEmailToo.
  ///
  /// In en, this message translates to:
  /// **'Add an email too'**
  String get moreAddEmailToo;

  /// No description provided for @moreAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get moreAppLock;

  /// No description provided for @moreAppLockOn.
  ///
  /// In en, this message translates to:
  /// **'PIN on · locks when you leave Koo'**
  String get moreAppLockOn;

  /// No description provided for @moreAppLockOff.
  ///
  /// In en, this message translates to:
  /// **'Off · add a PIN to protect Koo on this phone'**
  String get moreAppLockOff;

  /// No description provided for @moreRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get moreRequired;

  /// No description provided for @moreAmountAboveZero.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero'**
  String get moreAmountAboveZero;

  /// No description provided for @moreExpenseWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What was it for?'**
  String get moreExpenseWhatFor;

  /// No description provided for @moreAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get moreAmount;

  /// No description provided for @moreCategoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get moreCategoryOptional;

  /// No description provided for @moreExpenseCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Rent, transport, utilities'**
  String get moreExpenseCategoryHint;

  /// No description provided for @moreSaveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get moreSaveExpense;

  /// No description provided for @moreExpenseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Expense recorded'**
  String get moreExpenseRecorded;

  /// No description provided for @moreEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get moreEditCategory;

  /// No description provided for @moreNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get moreNewCategory;

  /// No description provided for @moreCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get moreCategoryName;

  /// No description provided for @moreDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get moreDescriptionOptional;

  /// No description provided for @moreSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get moreSaveChanges;

  /// No description provided for @moreSaveCategory.
  ///
  /// In en, this message translates to:
  /// **'Save category'**
  String get moreSaveCategory;

  /// No description provided for @moreCategoryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Category updated'**
  String get moreCategoryUpdated;

  /// No description provided for @moreCategoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Category added'**
  String get moreCategoryAdded;

  /// No description provided for @moreCustomerRequests.
  ///
  /// In en, this message translates to:
  /// **'Customer requests'**
  String get moreCustomerRequests;

  /// No description provided for @moreCustomerRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Record items customers ask for} =1{1 item waiting to be stocked} other{{count} items waiting to be stocked}}'**
  String moreCustomerRequestsSubtitle(int count);

  /// No description provided for @moreTransferProducts.
  ///
  /// In en, this message translates to:
  /// **'Transfer products'**
  String get moreTransferProducts;

  /// No description provided for @moreTransferProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Move stock from this shop to another shop'**
  String get moreTransferProductsSubtitle;

  /// No description provided for @morePurchaseRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer requests to check'**
  String get morePurchaseRequestsTitle;

  /// No description provided for @morePurchaseRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Select any requested items included in this purchase'**
  String get morePurchaseRequestsHint;

  /// Button on the banner shown when a sale notification arrives while Koo is open; opens Sales.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get notificationView;

  /// No description provided for @offlineBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineBannerTitle;

  /// No description provided for @offlineBannerBody.
  ///
  /// In en, this message translates to:
  /// **'You can keep selling. Sales are saved on this phone and sent when you\'re back online.'**
  String get offlineBannerBody;

  /// In the offline banner: when data was last loaded from the server.
  ///
  /// In en, this message translates to:
  /// **'Last updated {time}'**
  String offlineLastUpdated(String time);

  /// Sales recorded without internet that will be sent automatically.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale waiting to sync} other{{count} sales waiting to sync}}'**
  String offlineWaiting(int count);

  /// No description provided for @offlineSyncing.
  ///
  /// In en, this message translates to:
  /// **'Sending sales to your shop…'**
  String get offlineSyncing;

  /// Offline sales the server refused, for example because stock ran out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 offline sale couldn\'t be saved} other{{count} offline sales couldn\'t be saved}}'**
  String offlineFailed(int count);

  /// No description provided for @offlineFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Open Sales to try again or remove it.'**
  String get offlineFailedHint;

  /// No description provided for @offlineOpenSales.
  ///
  /// In en, this message translates to:
  /// **'Open Sales'**
  String get offlineOpenSales;

  /// No description provided for @offlineTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get offlineTryAgain;

  /// No description provided for @offlineStillOffline.
  ///
  /// In en, this message translates to:
  /// **'Still offline. Koo keeps trying by itself.'**
  String get offlineStillOffline;

  /// No description provided for @offlineBackOnline.
  ///
  /// In en, this message translates to:
  /// **'You\'re back online. Everything is up to date.'**
  String get offlineBackOnline;

  /// No description provided for @offlineStillWaiting.
  ///
  /// In en, this message translates to:
  /// **'No internet yet. The sale will be sent when you\'re back online.'**
  String get offlineStillWaiting;

  /// Shown instead of a receipt number on a sale not yet sent to the server.
  ///
  /// In en, this message translates to:
  /// **'Saved offline'**
  String get offlineSaleLabel;

  /// No description provided for @offlineSavedSale.
  ///
  /// In en, this message translates to:
  /// **'No internet. The sale is saved on this phone and will be sent automatically.'**
  String get offlineSavedSale;

  /// No description provided for @offlinePendingChip.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get offlinePendingChip;

  /// No description provided for @offlineSyncError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {reason}'**
  String offlineSyncError(String reason);

  /// No description provided for @offlineRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this sale?'**
  String get offlineRemoveTitle;

  /// No description provided for @offlineRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'It was never saved to your shop. Its items go back into stock.'**
  String get offlineRemoveMessage;

  /// No description provided for @offlineRemoved.
  ///
  /// In en, this message translates to:
  /// **'Sale removed'**
  String get offlineRemoved;

  /// No description provided for @offlineSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Sale saved to your shop'**
  String get offlineSyncDone;

  /// No description provided for @offlineSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Some sales are not sent yet'**
  String get offlineSignOutTitle;

  /// No description provided for @offlineSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale is} other{{count} sales are}} still on this phone. {count, plural, =1{It} other{They}} will be sent the next time you sign in to this account with internet.'**
  String offlineSignOutMessage(int count);

  /// No description provided for @offlineSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get offlineSignOut;

  /// No description provided for @paymentAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to pay'**
  String get paymentAccountsTitle;

  /// No description provided for @paymentAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Send the plan price to one of these accounts, then enter the transaction number from your receipt.'**
  String get paymentAccountsHint;

  /// No description provided for @paymentCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get paymentCopy;

  /// Shown after copying a payment account number.
  ///
  /// In en, this message translates to:
  /// **'{name} number copied'**
  String paymentCopied(String name);

  /// Above the payment accounts in the "I have paid" dialog.
  ///
  /// In en, this message translates to:
  /// **'Send {amount} to:'**
  String paymentSendTo(String amount);

  /// No description provided for @paymentPaidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get paymentPaidWith;

  /// No description provided for @paymentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paymentOther;

  /// No description provided for @adminPaymentAccountsSection.
  ///
  /// In en, this message translates to:
  /// **'Payment accounts'**
  String get adminPaymentAccountsSection;

  /// No description provided for @adminPaymentAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Shop owners see the accounts that are switched on when they pay for a plan.'**
  String get adminPaymentAccountsHint;

  /// No description provided for @adminAccountNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set up yet'**
  String get adminAccountNotSet;

  /// No description provided for @adminAccountShown.
  ///
  /// In en, this message translates to:
  /// **'Shown to owners'**
  String get adminAccountShown;

  /// No description provided for @adminAccountHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden from owners'**
  String get adminAccountHidden;

  /// Title of the dialog that edits a payment account.
  ///
  /// In en, this message translates to:
  /// **'{name} account'**
  String adminAccountTitle(String name);

  /// No description provided for @adminAccountNumberTelebirr.
  ///
  /// In en, this message translates to:
  /// **'Telebirr number or merchant ID'**
  String get adminAccountNumberTelebirr;

  /// No description provided for @adminAccountNumberCbe.
  ///
  /// In en, this message translates to:
  /// **'CBE account number'**
  String get adminAccountNumberCbe;

  /// No description provided for @adminAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get adminAccountName;

  /// No description provided for @adminAccountShow.
  ///
  /// In en, this message translates to:
  /// **'Show to shop owners'**
  String get adminAccountShow;

  /// No description provided for @adminAccountNeedsDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter the account name and number first.'**
  String get adminAccountNeedsDetails;

  /// No description provided for @adminSaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Save account'**
  String get adminSaveAccount;

  /// No description provided for @adminAccountSaved.
  ///
  /// In en, this message translates to:
  /// **'Account saved'**
  String get adminAccountSaved;

  /// Tile on More (owners) that opens the list of purchases with a date filter.
  ///
  /// In en, this message translates to:
  /// **'View purchases'**
  String get moreViewPurchases;

  /// No description provided for @moreViewPurchasesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every delivery received, by date'**
  String get moreViewPurchasesSubtitle;

  /// No description provided for @moreViewExpenses.
  ///
  /// In en, this message translates to:
  /// **'View expenses'**
  String get moreViewExpenses;

  /// No description provided for @moreViewExpensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every cost recorded, by date'**
  String get moreViewExpensesSubtitle;

  /// No description provided for @recordsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get recordsToday;

  /// No description provided for @recordsLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get recordsLast7Days;

  /// No description provided for @recordsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get recordsThisMonth;

  /// No description provided for @recordsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get recordsLastMonth;

  /// No description provided for @recordsPickDates.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get recordsPickDates;

  /// No description provided for @purchasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchasesTitle;

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @purchasesTotal.
  ///
  /// In en, this message translates to:
  /// **'Total received'**
  String get purchasesTotal;

  /// No description provided for @expensesTotal.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get expensesTotal;

  /// No description provided for @purchasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No purchases} =1{1 purchase} other{{count} purchases}}'**
  String purchasesCount(int count);

  /// No description provided for @expensesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No expenses} =1{1 expense} other{{count} expenses}}'**
  String expensesCount(int count);

  /// No description provided for @purchasesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No purchases in this period'**
  String get purchasesEmpty;

  /// No description provided for @expensesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period'**
  String get expensesEmpty;

  /// No description provided for @purchasesNoSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get purchasesNoSupplier;

  /// No description provided for @purchaseProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String purchaseProducts(int count);

  /// Who received a purchase or recorded an expense.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String recordsBy(String name);

  /// No description provided for @recordsVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get recordsVoided;

  /// No description provided for @recordsVoidedNote.
  ///
  /// In en, this message translates to:
  /// **'Voided purchases are not counted in the total.'**
  String get recordsVoidedNote;

  /// No description provided for @recordsLimitNote.
  ///
  /// In en, this message translates to:
  /// **'Showing the latest {count}. Choose a shorter period to see them all.'**
  String recordsLimitNote(int count);

  /// No description provided for @expensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get expensesByCategory;

  /// How long the current stock has been in the shop: days since it was last received (or added).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Received today} =1{In shop 1 day} other{In shop {count} days}}'**
  String inventoryInShop(int count);

  /// No description provided for @inventoryLastReceived.
  ///
  /// In en, this message translates to:
  /// **'Last received {date}'**
  String inventoryLastReceived(String date);

  /// Product with no purchase recorded: when it was added.
  ///
  /// In en, this message translates to:
  /// **'Added {date}, never received since'**
  String inventoryAddedOn(String date);

  /// Subtitle on My sales for staff; range is the period, e.g. Dec 2026.
  ///
  /// In en, this message translates to:
  /// **'Only sales you made · {range}'**
  String reportsOnlyYourSales(String range);

  /// No description provided for @reportsWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get reportsWeek;

  /// No description provided for @reportsMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get reportsMonth;

  /// No description provided for @reportsYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get reportsYear;

  /// No description provided for @reportsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get reportsCategory;

  /// No description provided for @reportsAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get reportsAllCategories;

  /// No description provided for @reportsProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get reportsProduct;

  /// No description provided for @reportsAllProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get reportsAllProducts;

  /// No description provided for @reportsTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get reportsTotals;

  /// No description provided for @reportsByProduct.
  ///
  /// In en, this message translates to:
  /// **'By product'**
  String get reportsByProduct;

  /// No description provided for @reportsByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get reportsByCategory;

  /// No description provided for @reportsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load report'**
  String get reportsLoadError;

  /// No description provided for @reportsProductBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Product breakdown'**
  String get reportsProductBreakdown;

  /// No description provided for @reportsItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String reportsItemCount(int count);

  /// No description provided for @reportsCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category breakdown'**
  String get reportsCategoryBreakdown;

  /// No description provided for @reportsCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String reportsCategoryCount(int count);

  /// No description provided for @reportsNoSalesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period'**
  String get reportsNoSalesInPeriod;

  /// No description provided for @reportsProductsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Products will appear here after completed sales.'**
  String get reportsProductsEmpty;

  /// No description provided for @reportsCategoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Categories will appear here after completed sales.'**
  String get reportsCategoriesEmpty;

  /// Seven short weekday names for chart labels, separated by single spaces, Monday first.
  ///
  /// In en, this message translates to:
  /// **'Mon Tue Wed Thu Fri Sat Sun'**
  String get reportsWeekdaysShort;

  /// No description provided for @reportsSalesByStaff.
  ///
  /// In en, this message translates to:
  /// **'Sales by staff'**
  String get reportsSalesByStaff;

  /// No description provided for @reportsSalesByStaffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who sold what, and the profit'**
  String get reportsSalesByStaffSubtitle;

  /// No description provided for @reportsChartTitleOwner.
  ///
  /// In en, this message translates to:
  /// **'Sales and net profit'**
  String get reportsChartTitleOwner;

  /// No description provided for @reportsChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get reportsChartTitle;

  /// No description provided for @reportsChartTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar to see its numbers'**
  String get reportsChartTapHint;

  /// No description provided for @reportsTotalSales.
  ///
  /// In en, this message translates to:
  /// **'Total sales'**
  String get reportsTotalSales;

  /// No description provided for @reportsNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get reportsNetProfit;

  /// No description provided for @reportsSalesRevenue.
  ///
  /// In en, this message translates to:
  /// **'Sales revenue'**
  String get reportsSalesRevenue;

  /// No description provided for @reportsUnitsSold.
  ///
  /// In en, this message translates to:
  /// **'Units sold'**
  String get reportsUnitsSold;

  /// No description provided for @reportsTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get reportsTransactions;

  /// No description provided for @reportsDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get reportsDiscounts;

  /// No description provided for @reportsCostOfGoods.
  ///
  /// In en, this message translates to:
  /// **'Cost of goods'**
  String get reportsCostOfGoods;

  /// No description provided for @reportsGrossProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross profit'**
  String get reportsGrossProfit;

  /// No description provided for @reportsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get reportsExpenses;

  /// No description provided for @reportsUncategorised.
  ///
  /// In en, this message translates to:
  /// **'Uncategorised'**
  String get reportsUncategorised;

  /// No description provided for @reportsUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get reportsUnits;

  /// No description provided for @reportsRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get reportsRevenue;

  /// No description provided for @reportsCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get reportsCost;

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer requests'**
  String get requestsTitle;

  /// No description provided for @requestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items customers asked for that were not in stock'**
  String get requestsSubtitle;

  /// No description provided for @requestsFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get requestsFilterPending;

  /// No description provided for @requestsFilterPurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get requestsFilterPurchased;

  /// No description provided for @requestsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get requestsFilterAll;

  /// No description provided for @requestsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No requested items'**
  String get requestsEmptyTitle;

  /// No description provided for @requestsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When a customer asks for something not found, add it here so the owner can buy it.'**
  String get requestsEmptyMessage;

  /// No description provided for @requestsAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add request'**
  String get requestsAddButton;

  /// No description provided for @requestsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Record requested item'**
  String get requestsDialogTitle;

  /// No description provided for @requestsEditDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit requested item'**
  String get requestsEditDialogTitle;

  /// No description provided for @requestsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get requestsNameLabel;

  /// No description provided for @requestsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. AA Batteries, 1L Olive Oil'**
  String get requestsNameHint;

  /// No description provided for @requestsNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get requestsNotesLabel;

  /// No description provided for @requestsNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Brand, size, or customer details'**
  String get requestsNotesHint;

  /// No description provided for @requestsSaved.
  ///
  /// In en, this message translates to:
  /// **'Request saved'**
  String get requestsSaved;

  /// No description provided for @requestsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Request updated'**
  String get requestsUpdated;

  /// No description provided for @requestsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Request removed'**
  String get requestsDeleted;

  /// No description provided for @requestsAskedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Asked 1 time} other{Asked {count} times}}'**
  String requestsAskedCount(int count);

  /// No description provided for @requestsAskedBy.
  ///
  /// In en, this message translates to:
  /// **'By {person} · {date}'**
  String requestsAskedBy(String person, String date);

  /// No description provided for @requestsAskAgain.
  ///
  /// In en, this message translates to:
  /// **'+1 Asked'**
  String get requestsAskAgain;

  /// No description provided for @requestsAskAgainDone.
  ///
  /// In en, this message translates to:
  /// **'Request count updated'**
  String get requestsAskAgainDone;

  /// No description provided for @requestsAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add as product'**
  String get requestsAddProduct;

  /// No description provided for @requestsMarkPurchased.
  ///
  /// In en, this message translates to:
  /// **'Mark purchased'**
  String get requestsMarkPurchased;

  /// No description provided for @requestsDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get requestsDismiss;

  /// No description provided for @requestsReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get requestsReopen;

  /// No description provided for @requestsStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get requestsStatusPending;

  /// No description provided for @requestsStatusPurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get requestsStatusPurchased;

  /// No description provided for @requestsStatusDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get requestsStatusDismissed;

  /// No description provided for @requestsLinkedProduct.
  ///
  /// In en, this message translates to:
  /// **'Added as {name}'**
  String requestsLinkedProduct(String name);

  /// Under the Sales title: number of completed sales today and their total money.
  ///
  /// In en, this message translates to:
  /// **'{count} today · {total}'**
  String salesTodaySummary(int count, String total);

  /// No description provided for @salesNewSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get salesNewSale;

  /// No description provided for @salesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get salesFilterAll;

  /// No description provided for @salesFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get salesFilterCompleted;

  /// No description provided for @salesFilterVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get salesFilterVoided;

  /// No description provided for @salesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sales yet'**
  String get salesEmptyTitle;

  /// No description provided for @salesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap New sale when a customer is ready to check out.'**
  String get salesEmptyMessage;

  /// No description provided for @salesStartSale.
  ///
  /// In en, this message translates to:
  /// **'Start a sale'**
  String get salesStartSale;

  /// No description provided for @salesNeedProducts.
  ///
  /// In en, this message translates to:
  /// **'Add products to your inventory before creating a sale.'**
  String get salesNeedProducts;

  /// No description provided for @salesVoidTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this sale?'**
  String get salesVoidTitle;

  /// No description provided for @salesVoidMessage.
  ///
  /// In en, this message translates to:
  /// **'{receipt} will be removed from profit totals and its products returned to stock.'**
  String salesVoidMessage(String receipt);

  /// No description provided for @salesKeepSale.
  ///
  /// In en, this message translates to:
  /// **'Keep sale'**
  String get salesKeepSale;

  /// No description provided for @salesVoidSale.
  ///
  /// In en, this message translates to:
  /// **'Void sale'**
  String get salesVoidSale;

  /// No description provided for @salesVoidDone.
  ///
  /// In en, this message translates to:
  /// **'Sale voided and stock returned'**
  String get salesVoidDone;

  /// No description provided for @salesDateSoldBy.
  ///
  /// In en, this message translates to:
  /// **'{date} · Sold by {seller}'**
  String salesDateSoldBy(String date, String seller);

  /// No description provided for @salesDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get salesDiscount;

  /// Button on a sale card that voids (cancels) the sale.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get salesVoid;

  /// No description provided for @salesAllOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Everything is out of stock'**
  String get salesAllOutOfStock;

  /// No description provided for @salesReceiveStockFirst.
  ///
  /// In en, this message translates to:
  /// **'Receive stock before checking out.'**
  String get salesReceiveStockFirst;

  /// No description provided for @salesSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get salesSearchProducts;

  /// No description provided for @salesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Product name or item code'**
  String get salesSearchHint;

  /// No description provided for @salesClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get salesClearSearch;

  /// No description provided for @salesProductsInStock.
  ///
  /// In en, this message translates to:
  /// **'Products in stock'**
  String get salesProductsInStock;

  /// No description provided for @salesBestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get salesBestSellers;

  /// No description provided for @salesSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search by product name or item code to add items.'**
  String get salesSearchPrompt;

  /// No description provided for @salesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No products in stock match \"{query}\".'**
  String salesNoMatch(String query);

  /// No description provided for @salesProductLine.
  ///
  /// In en, this message translates to:
  /// **'{sku} · {price} · {stock} in stock'**
  String salesProductLine(String sku, String price, String stock);

  /// No description provided for @salesPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get salesPayment;

  /// No description provided for @salesPaymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get salesPaymentCash;

  /// No description provided for @salesPaymentCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get salesPaymentCard;

  /// No description provided for @salesPaymentMobileMoney.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get salesPaymentMobileMoney;

  /// No description provided for @salesPaymentCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get salesPaymentCredit;

  /// No description provided for @salesPaymentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get salesPaymentOther;

  /// No description provided for @salesSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get salesSubtotal;

  /// No description provided for @salesTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get salesTotalDue;

  /// No description provided for @salesCompleteSale.
  ///
  /// In en, this message translates to:
  /// **'Complete sale'**
  String get salesCompleteSale;

  /// No description provided for @salesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sale completed'**
  String get salesCompleted;

  /// Button next to the product search that opens the camera to scan product barcodes.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get salesScanTooltip;

  /// No description provided for @salesScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan products'**
  String get salesScanTitle;

  /// No description provided for @salesScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a product\'s barcode. Each scan adds one to the sale.'**
  String get salesScanHint;

  /// No description provided for @salesScanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get salesScanDone;

  /// Shown after a scan: the product was added. count = units of it now in the sale.
  ///
  /// In en, this message translates to:
  /// **'{name} added · {count} in this sale'**
  String salesScanAdded(String name, int count);

  /// Shown after a scan when no product has the scanned code as its item code (SKU).
  ///
  /// In en, this message translates to:
  /// **'No product with code {code}'**
  String salesScanNotFound(String code);

  /// No description provided for @salesScanOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of stock'**
  String salesScanOutOfStock(String name);

  /// Shown when a scan would add more of a product than the shop has in stock.
  ///
  /// In en, this message translates to:
  /// **'Only {count} of {name} in stock'**
  String salesScanMaxInSale(String name, int count);

  /// No description provided for @salesScanCameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened. Allow camera access for Koo in the phone\'s settings.'**
  String get salesScanCameraError;

  /// No description provided for @salesNotFoundRecordRequest.
  ///
  /// In en, this message translates to:
  /// **'Item not found? Add to customer requests'**
  String get salesNotFoundRecordRequest;

  /// No description provided for @salesRequestAdded.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" added to customer requests'**
  String salesRequestAdded(String name);

  /// No description provided for @shopsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your shops'**
  String get shopsTitle;

  /// No description provided for @shopsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add shop'**
  String get shopsAdd;

  /// No description provided for @shopsOwnerSummary.
  ///
  /// In en, this message translates to:
  /// **'You own {owned} of {max} shops. Each shop has its own stock, staff and subscription.'**
  String shopsOwnerSummary(int owned, int max);

  /// No description provided for @shopsStaffSummary.
  ///
  /// In en, this message translates to:
  /// **'Shops you work in. Only shop owners can add shops.'**
  String get shopsStaffSummary;

  /// No description provided for @shopsNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No shops found'**
  String get shopsNoneFound;

  /// No description provided for @shopsPullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh.'**
  String get shopsPullToRefresh;

  /// No description provided for @shopsSwitchedTo.
  ///
  /// In en, this message translates to:
  /// **'Switched to {name}'**
  String shopsSwitchedTo(String name);

  /// No description provided for @shopsLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can own up to {max} shops.'**
  String shopsLimitReached(int max);

  /// No description provided for @shopsAddDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a shop'**
  String get shopsAddDialogTitle;

  /// No description provided for @shopsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopsNameLabel;

  /// No description provided for @shopsNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a shop name'**
  String get shopsNameEmpty;

  /// No description provided for @shopsNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters'**
  String shopsNameTooLong(int max);

  /// No description provided for @shopsNewShopNote.
  ///
  /// In en, this message translates to:
  /// **'New shops need a subscription before you can record stock or sales. You can choose a plan right after creating it.'**
  String get shopsNewShopNote;

  /// No description provided for @shopsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create shop'**
  String get shopsCreate;

  /// No description provided for @shopsCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} created. Choose a plan to start using it.'**
  String shopsCreated(String name);

  /// No description provided for @shopsRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get shopsRoleOwner;

  /// No description provided for @shopsRoleSales.
  ///
  /// In en, this message translates to:
  /// **'Sales staff'**
  String get shopsRoleSales;

  /// No description provided for @shopsPlanTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get shopsPlanTrial;

  /// No description provided for @shopsPlanActive.
  ///
  /// In en, this message translates to:
  /// **'Active plan'**
  String get shopsPlanActive;

  /// No description provided for @shopsPlanOverdue.
  ///
  /// In en, this message translates to:
  /// **'Payment overdue'**
  String get shopsPlanOverdue;

  /// No description provided for @shopsPlanCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get shopsPlanCanceled;

  /// No description provided for @shopsPlanUnknown.
  ///
  /// In en, this message translates to:
  /// **'Plan unknown'**
  String get shopsPlanUnknown;

  /// Marks the shop that is open now.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get shopsCurrent;

  /// No description provided for @staffPerfTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff performance'**
  String get staffPerfTitle;

  /// No description provided for @staffPerfToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get staffPerfToday;

  /// No description provided for @staffPerfThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get staffPerfThisWeek;

  /// No description provided for @staffPerfThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get staffPerfThisMonth;

  /// Twelve full month names separated by single spaces, January first. Each name must be one word.
  ///
  /// In en, this message translates to:
  /// **'January February March April May June July August September October November December'**
  String get staffPerfMonths;

  /// Date range label for today, e.g. 'Today, 10 Dec'.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String staffPerfRangeToday(String date);

  /// Date range for a week, e.g. '7 Dec – 13 Dec'.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String staffPerfRangeWeek(String start, String end);

  /// Month and year, e.g. 'December 2026'.
  ///
  /// In en, this message translates to:
  /// **'{month} {year}'**
  String staffPerfRangeMonth(String month, String year);

  /// No description provided for @staffPerfCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get staffPerfCouldNotLoad;

  /// Error text from the server, then a hint on a new line.
  ///
  /// In en, this message translates to:
  /// **'{error}\nPull down to try again.'**
  String staffPerfErrorPullDown(String error);

  /// No description provided for @staffPerfSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get staffPerfSales;

  /// No description provided for @staffPerfProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get staffPerfProfit;

  /// Number of sales (transactions).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale} other{{count} sales}}'**
  String staffPerfSaleCount(int count);

  /// No description provided for @staffPerfAfterCosts.
  ///
  /// In en, this message translates to:
  /// **'After item costs'**
  String get staffPerfAfterCosts;

  /// No description provided for @staffPerfByPerson.
  ///
  /// In en, this message translates to:
  /// **'By person'**
  String get staffPerfByPerson;

  /// No description provided for @staffPerfNoSalesToday.
  ///
  /// In en, this message translates to:
  /// **'No sales yet today.'**
  String get staffPerfNoSalesToday;

  /// No description provided for @staffPerfNoSalesWeek.
  ///
  /// In en, this message translates to:
  /// **'No sales yet this week.'**
  String get staffPerfNoSalesWeek;

  /// No description provided for @staffPerfNoSalesMonth.
  ///
  /// In en, this message translates to:
  /// **'No sales yet this month.'**
  String get staffPerfNoSalesMonth;

  /// No description provided for @staffPerfAddStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Add sales staff in More → Sales staff access to compare them here.'**
  String get staffPerfAddStaffHint;

  /// No description provided for @staffPerfYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get staffPerfYou;

  /// Tag for a former staff member who no longer works in the shop.
  ///
  /// In en, this message translates to:
  /// **'Left shop'**
  String get staffPerfLeftShop;

  /// No description provided for @staffPerfOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get staffPerfOwner;

  /// No description provided for @staffPerfPersonProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit {amount}'**
  String staffPerfPersonProfit(String amount);

  /// Screen reader label for a progress bar.
  ///
  /// In en, this message translates to:
  /// **'{percent} percent of all sales'**
  String staffPerfShareOfSales(int percent);

  /// No description provided for @subscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionTitle;

  /// No description provided for @subscriptionYourShop.
  ///
  /// In en, this message translates to:
  /// **'Your shop'**
  String get subscriptionYourShop;

  /// No description provided for @subscriptionChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get subscriptionChoosePlan;

  /// No description provided for @subscriptionPlansConfiguring.
  ///
  /// In en, this message translates to:
  /// **'Plans are being configured'**
  String get subscriptionPlansConfiguring;

  /// No description provided for @subscriptionPlansConfiguringMessage.
  ///
  /// In en, this message translates to:
  /// **'The platform admin will publish prices and payment instructions here.'**
  String get subscriptionPlansConfiguringMessage;

  /// No description provided for @subscriptionPaymentRequests.
  ///
  /// In en, this message translates to:
  /// **'Payment requests'**
  String get subscriptionPaymentRequests;

  /// No description provided for @subscriptionNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No payment requests yet.'**
  String get subscriptionNoRequests;

  /// No description provided for @subscriptionSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Only submit the payer name, bank or mobile-money provider, and transaction reference. Never enter a PIN, password, card number, or banking login.'**
  String get subscriptionSafetyNote;

  /// No description provided for @subscriptionTrialEnded.
  ///
  /// In en, this message translates to:
  /// **'Trial has ended'**
  String get subscriptionTrialEnded;

  /// No description provided for @subscriptionTrialDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left in your trial} other{{days} days left in your trial}}'**
  String subscriptionTrialDaysLeft(int days);

  /// When the paid plan ends. date is already formatted.
  ///
  /// In en, this message translates to:
  /// **'Paid through {date}'**
  String subscriptionPaidThrough(String date);

  /// No description provided for @subscriptionStatusTrialing.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get subscriptionStatusTrialing;

  /// No description provided for @subscriptionStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionStatusActive;

  /// No description provided for @subscriptionStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get subscriptionStatusExpired;

  /// No description provided for @subscriptionStatusPastDue.
  ///
  /// In en, this message translates to:
  /// **'Payment overdue'**
  String get subscriptionStatusPastDue;

  /// No description provided for @subscriptionStatusCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get subscriptionStatusCanceled;

  /// No description provided for @subscriptionCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get subscriptionCurrentPlan;

  /// Length of a subscription plan.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 month} other{{months} months}}'**
  String subscriptionPlanMonths(int months);

  /// No description provided for @subscriptionAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Request awaiting review'**
  String get subscriptionAwaitingReview;

  /// No description provided for @subscriptionIHavePaid.
  ///
  /// In en, this message translates to:
  /// **'I have paid'**
  String get subscriptionIHavePaid;

  /// A payment request line. amount includes the currency code, e.g. 'ETB 300.00'.
  ///
  /// In en, this message translates to:
  /// **'{months} month plan · {amount}'**
  String subscriptionRequestTitle(String months, String amount);

  /// No description provided for @subscriptionRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get subscriptionRequestPending;

  /// No description provided for @subscriptionRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get subscriptionRequestApproved;

  /// No description provided for @subscriptionRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get subscriptionRequestRejected;

  /// No description provided for @subscriptionTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction: {number}'**
  String subscriptionTransaction(String number);

  /// Note written by the reviewer.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String subscriptionNote(String note);

  /// No description provided for @subscriptionRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Payment request sent for review'**
  String get subscriptionRequestSent;

  /// No description provided for @subscriptionSubmitPayment.
  ///
  /// In en, this message translates to:
  /// **'Submit payment'**
  String get subscriptionSubmitPayment;

  /// No description provided for @subscriptionPlanTotal.
  ///
  /// In en, this message translates to:
  /// **'Plan total: {amount}'**
  String subscriptionPlanTotal(String amount);

  /// No description provided for @subscriptionPayerName.
  ///
  /// In en, this message translates to:
  /// **'Payer name'**
  String get subscriptionPayerName;

  /// No description provided for @subscriptionPaymentChannel.
  ///
  /// In en, this message translates to:
  /// **'Payment channel'**
  String get subscriptionPaymentChannel;

  /// No description provided for @subscriptionChannelBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get subscriptionChannelBank;

  /// No description provided for @subscriptionChannelMobileMoney.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get subscriptionChannelMobileMoney;

  /// No description provided for @subscriptionChannelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get subscriptionChannelOther;

  /// No description provided for @subscriptionProviderName.
  ///
  /// In en, this message translates to:
  /// **'Bank or provider name'**
  String get subscriptionProviderName;

  /// No description provided for @subscriptionTransactionNumber.
  ///
  /// In en, this message translates to:
  /// **'Transaction number / reference'**
  String get subscriptionTransactionNumber;

  /// No description provided for @subscriptionNoSecrets.
  ///
  /// In en, this message translates to:
  /// **'Do not enter a bank password, PIN, or card details.'**
  String get subscriptionNoSecrets;

  /// No description provided for @subscriptionSendForReview.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get subscriptionSendForReview;

  /// No description provided for @subscriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get subscriptionRequired;

  /// Tile on the More screen (owners only) and title of the screen showing sales, costs and profit for a month or year.
  ///
  /// In en, this message translates to:
  /// **'Business summary'**
  String get summaryTile;

  /// No description provided for @summaryTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales, costs and profit for a month or year'**
  String get summaryTileSubtitle;

  /// No description provided for @summarySales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get summarySales;

  /// No description provided for @summarySalesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sales} =1{1 sale} other{{count} sales}}'**
  String summarySalesCount(int count);

  /// What the items that were sold cost the shop to buy. Taken off sales to get profit.
  ///
  /// In en, this message translates to:
  /// **'Cost of what you sold'**
  String get summaryCostOfGoods;

  /// No description provided for @summaryProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get summaryProfit;

  /// No description provided for @summaryStockBought.
  ///
  /// In en, this message translates to:
  /// **'Stock you bought'**
  String get summaryStockBought;

  /// No description provided for @summaryStockBoughtNote.
  ///
  /// In en, this message translates to:
  /// **'Money spent on new stock. It is not taken off your profit until the stock is sold.'**
  String get summaryStockBoughtNote;

  /// No description provided for @summaryStockBoughtTooMany.
  ///
  /// In en, this message translates to:
  /// **'More than 500 purchases. Choose a single month for an exact total.'**
  String get summaryStockBoughtTooMany;

  /// No description provided for @summaryEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'An estimate for your own records. It is not a tax return.'**
  String get summaryEstimateNote;

  /// No description provided for @summaryShare.
  ///
  /// In en, this message translates to:
  /// **'Share summary'**
  String get summaryShare;

  /// First line of the text shared from the business summary. period is a month and year, or a year.
  ///
  /// In en, this message translates to:
  /// **'Koo summary, {period}'**
  String summaryShareTitle(String period);

  /// Line on the business summary: the tax worked out from the sales total. rate is a percentage such as 2 or 2.5.
  ///
  /// In en, this message translates to:
  /// **'Tax on sales ({rate}%)'**
  String summaryTaxLine(String rate);

  /// No description provided for @summaryTaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get summaryTaxTitle;

  /// No description provided for @summaryTaxSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up tax'**
  String get summaryTaxSetup;

  /// No description provided for @summaryTaxChange.
  ///
  /// In en, this message translates to:
  /// **'Change tax'**
  String get summaryTaxChange;

  /// No description provided for @summaryTaxSwitch.
  ///
  /// In en, this message translates to:
  /// **'Show an estimate of my tax'**
  String get summaryTaxSwitch;

  /// No description provided for @summaryTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax rate (%)'**
  String get summaryTaxRate;

  /// No description provided for @summaryTaxHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask your tax office for your rate. Koo works it out as a share of your sales total.'**
  String get summaryTaxHelp;

  /// No description provided for @summaryTaxInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate above 0 and up to 100.'**
  String get summaryTaxInvalid;

  /// Line on the business summary: the tax worked out from the profit. rate is a percentage such as 30 or 2.5.
  ///
  /// In en, this message translates to:
  /// **'Tax on profit ({rate}%)'**
  String summaryTaxLineProfit(String rate);

  /// No description provided for @summaryTaxBaseQuestion.
  ///
  /// In en, this message translates to:
  /// **'My tax is a percentage of'**
  String get summaryTaxBaseQuestion;

  /// No description provided for @summaryTaxHelpProfit.
  ///
  /// In en, this message translates to:
  /// **'Ask your tax office for your rate. Koo works it out as a share of your profit, and a loss counts as zero. Profit tax is usually worked out for the whole year, so check the Year view.'**
  String get summaryTaxHelpProfit;

  /// No description provided for @transfersTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock transfers'**
  String get transfersTitle;

  /// No description provided for @transfersNew.
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get transfersNew;

  /// No description provided for @transfersNeedTwoShops.
  ///
  /// In en, this message translates to:
  /// **'Create or join another shop in Your shops before transferring products.'**
  String get transfersNeedTwoShops;

  /// No description provided for @transfersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transfers yet'**
  String get transfersEmptyTitle;

  /// No description provided for @transfersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Move stock between your shops to balance inventory.'**
  String get transfersEmptyMessage;

  /// No description provided for @transfersSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {shop}'**
  String transfersSentTo(String shop);

  /// No description provided for @transfersReceivedFrom.
  ///
  /// In en, this message translates to:
  /// **'Received from {shop}'**
  String transfersReceivedFrom(String shop);

  /// No description provided for @transfersBy.
  ///
  /// In en, this message translates to:
  /// **'By {person} · {date}'**
  String transfersBy(String person, String date);

  /// No description provided for @transfersFromShop.
  ///
  /// In en, this message translates to:
  /// **'From this shop'**
  String get transfersFromShop;

  /// No description provided for @transfersToShop.
  ///
  /// In en, this message translates to:
  /// **'Destination shop'**
  String get transfersToShop;

  /// No description provided for @transfersSelectShop.
  ///
  /// In en, this message translates to:
  /// **'Choose destination shop'**
  String get transfersSelectShop;

  /// No description provided for @transfersNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer note (optional)'**
  String get transfersNotesLabel;

  /// No description provided for @transfersNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Reason or delivery note'**
  String get transfersNotesHint;

  /// No description provided for @transfersSelectProducts.
  ///
  /// In en, this message translates to:
  /// **'Products to transfer'**
  String get transfersSelectProducts;

  /// No description provided for @transfersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products in stock'**
  String get transfersSearchHint;

  /// No description provided for @transfersNoStock.
  ///
  /// In en, this message translates to:
  /// **'No products with stock available to transfer.'**
  String get transfersNoStock;

  /// No description provided for @transfersAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} available'**
  String transfersAvailable(int count);

  /// No description provided for @transfersSubmit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Transfer 1 unit} other{Transfer {count} units}}'**
  String transfersSubmit(int count);

  /// No description provided for @transfersDone.
  ///
  /// In en, this message translates to:
  /// **'Products transferred'**
  String get transfersDone;

  /// No description provided for @welcomeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get welcomeSkip;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// No description provided for @welcomePageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String welcomePageOf(int current, int total);

  /// No description provided for @welcomeAboutTile.
  ///
  /// In en, this message translates to:
  /// **'How Koo works'**
  String get welcomeAboutTile;

  /// No description provided for @welcomeAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quick tour of what Koo can do'**
  String get welcomeAboutSubtitle;

  /// No description provided for @welcomeIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Koo'**
  String get welcomeIntroTitle;

  /// No description provided for @welcomeIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Run your shop from your phone: stock, sales and profit in one simple app.'**
  String get welcomeIntroBody;

  /// No description provided for @welcomeIntroPoint1.
  ///
  /// In en, this message translates to:
  /// **'For small shops and growing ones'**
  String get welcomeIntroPoint1;

  /// No description provided for @welcomeIntroPoint2.
  ///
  /// In en, this message translates to:
  /// **'Start with a free trial'**
  String get welcomeIntroPoint2;

  /// No description provided for @welcomeIntroPoint3.
  ///
  /// In en, this message translates to:
  /// **'In English, Amharic and Afaan Oromo'**
  String get welcomeIntroPoint3;

  /// No description provided for @welcomeStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Always know your stock'**
  String get welcomeStockTitle;

  /// No description provided for @welcomeStockBody.
  ///
  /// In en, this message translates to:
  /// **'See what you have, what is running low and what to buy next.'**
  String get welcomeStockBody;

  /// No description provided for @welcomeStockPoint1.
  ///
  /// In en, this message translates to:
  /// **'Alerts when stock runs low'**
  String get welcomeStockPoint1;

  /// No description provided for @welcomeStockPoint2.
  ///
  /// In en, this message translates to:
  /// **'Product photos and item codes'**
  String get welcomeStockPoint2;

  /// No description provided for @welcomeStockPoint3.
  ///
  /// In en, this message translates to:
  /// **'Add received purchases to stock'**
  String get welcomeStockPoint3;

  /// No description provided for @welcomeSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell in seconds'**
  String get welcomeSellTitle;

  /// No description provided for @welcomeSellBody.
  ///
  /// In en, this message translates to:
  /// **'Find items by name or code, with best sellers first. Every sale updates your stock.'**
  String get welcomeSellBody;

  /// No description provided for @welcomeSellPoint1.
  ///
  /// In en, this message translates to:
  /// **'Best sellers at the top'**
  String get welcomeSellPoint1;

  /// No description provided for @welcomeSellPoint2.
  ///
  /// In en, this message translates to:
  /// **'A receipt for every sale'**
  String get welcomeSellPoint2;

  /// No description provided for @welcomeSellPoint3.
  ///
  /// In en, this message translates to:
  /// **'Void a sale if you make a mistake'**
  String get welcomeSellPoint3;

  /// No description provided for @welcomeProfitTitle.
  ///
  /// In en, this message translates to:
  /// **'See your real profit'**
  String get welcomeProfitTitle;

  /// No description provided for @welcomeProfitBody.
  ///
  /// In en, this message translates to:
  /// **'Today, this week or this month: sales, costs, expenses and what you really earned.'**
  String get welcomeProfitBody;

  /// No description provided for @welcomeProfitPoint1.
  ///
  /// In en, this message translates to:
  /// **'Profit after costs and expenses'**
  String get welcomeProfitPoint1;

  /// No description provided for @welcomeProfitPoint2.
  ///
  /// In en, this message translates to:
  /// **'Your best-selling products'**
  String get welcomeProfitPoint2;

  /// No description provided for @welcomeProfitPoint3.
  ///
  /// In en, this message translates to:
  /// **'Sales by each staff member'**
  String get welcomeProfitPoint3;

  /// No description provided for @welcomeTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Your team, safely'**
  String get welcomeTeamTitle;

  /// No description provided for @welcomeTeamBody.
  ///
  /// In en, this message translates to:
  /// **'Give each seller their own sign-in. They sell and see their own sales; you see everything.'**
  String get welcomeTeamBody;

  /// No description provided for @welcomeTeamPoint1.
  ///
  /// In en, this message translates to:
  /// **'Sales staff can\'t change stock or prices'**
  String get welcomeTeamPoint1;

  /// No description provided for @welcomeTeamPoint2.
  ///
  /// In en, this message translates to:
  /// **'Run more than one shop'**
  String get welcomeTeamPoint2;

  /// No description provided for @welcomeTeamPoint3.
  ///
  /// In en, this message translates to:
  /// **'A PIN lock keeps Koo private'**
  String get welcomeTeamPoint3;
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
      <String>['am', 'en', 'om'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
