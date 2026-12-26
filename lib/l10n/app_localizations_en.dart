// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get deleteAccountTile => 'Delete account';

  @override
  String get deleteAccountTileSubtitle => 'Close your account and your shops';

  @override
  String get deleteAccountIntro =>
      'Deleting your account closes it and every shop you own.';

  @override
  String get deleteAccountPointSignOut =>
      'You and all your sales staff are signed out and can no longer open these shops.';

  @override
  String get deleteAccountPointKept =>
      'Your records are kept closed, not erased, so Koo can restore the account if you contact us.';

  @override
  String get deleteAccountPointRefund =>
      'Money already paid for a subscription is not refunded.';

  @override
  String get deleteAccountPointContact =>
      'Your phone number and email become free to use for a new account.';

  @override
  String get deleteAccountShops => 'Shops that will be closed';

  @override
  String get deleteAccountDownloadHint =>
      'Want a copy first? Download your sales and purchases as an Excel file.';

  @override
  String deleteAccountUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales recorded offline haven\'t been sent yet.',
      one: '1 sale recorded offline hasn\'t been sent yet.',
    );
    return '$_temp0 Connect to the internet and let them send before you delete your account.';
  }

  @override
  String get deleteAccountConfirm =>
      'I understand that my account and shops will be closed.';

  @override
  String get deleteAccountConfirmNeeded => 'Tick the box to confirm';

  @override
  String get deleteAccountPasswordHelper => 'Needed to delete your account';

  @override
  String get deleteAccountButton => 'Delete my account';

  @override
  String get deleteAccountDialogTitle => 'Delete your account?';

  @override
  String get deleteAccountDialogMessage =>
      'You will be signed out now. To undo this, contact Koo.';

  @override
  String get deleteAccountDialogConfirm => 'Delete';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get adminTitle => 'Subscription review';

  @override
  String get adminSubtitle => 'Plans and manual payment approvals';

  @override
  String get adminSignOut => 'Sign out';

  @override
  String get adminPlansSection => 'Plan prices and payment instructions';

  @override
  String get adminPendingSection => 'Pending payment requests';

  @override
  String get adminNoPending => 'No payment requests are waiting for review.';

  @override
  String get adminPriceNotSet => 'Not set';

  @override
  String adminPlanLine(int months, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months · $price',
      one: '1 month · $price',
    );
    return '$_temp0';
  }

  @override
  String get adminPlanAvailable => 'Available to customers';

  @override
  String get adminPlanHidden => 'Hidden until configured and activated';

  @override
  String get adminEditPlan => 'Edit plan';

  @override
  String adminRequestTitle(String shop, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$shop · $months months',
      one: '$shop · 1 month',
    );
    return '$_temp0';
  }

  @override
  String get adminChannelBank => 'Bank transfer';

  @override
  String get adminChannelMobileMoney => 'Mobile money';

  @override
  String get adminChannelOther => 'Other';

  @override
  String adminProviderAndTransaction(String provider, String number) {
    return 'Bank/provider: $provider · Transaction: $number';
  }

  @override
  String adminOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String get adminReject => 'Reject';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminApproveTitle => 'Approve payment?';

  @override
  String get adminRejectTitle => 'Reject payment?';

  @override
  String get adminReviewNote => 'Review note (optional)';

  @override
  String get adminApprovePlan => 'Approve plan';

  @override
  String get adminRejectRequest => 'Reject request';

  @override
  String get adminPlanActivated => 'Plan activated';

  @override
  String get adminRequestRejected => 'Payment request rejected';

  @override
  String adminConfigureTitle(String months) {
    return 'Configure $months month plan';
  }

  @override
  String get adminPrice => 'Price';

  @override
  String get adminCurrencyCode => 'Currency code';

  @override
  String get adminPaymentInstructions => 'Payment instructions';

  @override
  String get adminMakeAvailable => 'Make available to customers';

  @override
  String get adminSavePlan => 'Save plan';

  @override
  String get authTitleSignIn => 'Welcome back';

  @override
  String get authTitleRegister => 'Set up your shop';

  @override
  String get authSubtitleSignIn =>
      'Sign in to see what’s happening in your shop.';

  @override
  String get authSubtitleRegister =>
      'Create your owner account to get started.';

  @override
  String get authNameLabel => 'Your name';

  @override
  String get authNameEmpty => 'Enter your name';

  @override
  String get authShopNameLabel => 'Shop name';

  @override
  String get authIdentifierLabel => 'Phone or email';

  @override
  String get authIdentifierHint => '0911 223 344 or name@example.com';

  @override
  String get authIdentifierHelperRegister => 'You can add the other one later';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordTooShort => 'Use at least 10 characters';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authCreateAccountButton => 'Create shop account';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authSwitchToSignIn => 'Already set up? Sign in';

  @override
  String get authSwitchToRegister => 'First time here? Create a shop account';

  @override
  String get authFreeTrialNote => 'Your shop starts with a free trial.';

  @override
  String get signupTelegramTitle => 'Finish sign-up in Telegram';

  @override
  String get signupTelegramBody =>
      'Open the Koo bot and press Start. Your account is created then. The link works for 30 minutes.';

  @override
  String get signupOpenTelegram => 'Open Telegram';

  @override
  String get signupCheckButton => 'I pressed Start';

  @override
  String get signupWaiting =>
      'Your account is not ready yet. Press Start in the Koo bot, then tap this button again.';

  @override
  String get signupBackToForm => 'Back to the form';

  @override
  String get appTitle => 'Koo';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get confirm => 'Confirm';

  @override
  String get search => 'Search';

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading…';

  @override
  String get optional => 'Optional';

  @override
  String get saved => 'Saved';

  @override
  String get unknown => 'Unknown';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabStock => 'Stock';

  @override
  String get tabSales => 'Sales';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabMore => 'More';

  @override
  String get tabMySales => 'My sales';

  @override
  String get tabAccount => 'Account';

  @override
  String get shopBarActive => 'Active shop';

  @override
  String get shopBarLoading => 'Loading shop…';

  @override
  String get shopBarNoPlan => 'No active plan';

  @override
  String get shopBarSwitch => 'Switch';

  @override
  String get shopBarShops => 'Shops';

  @override
  String get monthsShort => 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec';

  @override
  String get saleFallback => 'Sale';

  @override
  String get itemFallback => 'Item';

  @override
  String get errorNetwork =>
      'Could not reach the server. Check your internet connection and try again.';

  @override
  String get errorTimeout => 'The request timed out. Please try again.';

  @override
  String get errorBadResponse => 'The server sent a reply Koo could not read.';

  @override
  String errorRequestFailed(int status) {
    return 'Something went wrong (error $status). Please try again.';
  }

  @override
  String get identifierEmpty => 'Enter your phone number or email';

  @override
  String get identifierBadEmail => 'Enter a valid email address';

  @override
  String get identifierBadPhone =>
      'Enter a valid phone number, like 0911 223 344';

  @override
  String get language => 'Language';

  @override
  String get languageFollowPhone => 'Same as phone';

  @override
  String get languageSubtitle => 'Choose the language Koo uses on this phone';

  @override
  String get contactTitle => 'Sign-in details';

  @override
  String get contactIntro =>
      'You can sign in with either one. Reset codes go by SMS to your phone or by email.';

  @override
  String get contactPhoneLabel => 'Phone number';

  @override
  String get contactKeepOne => 'Keep a phone number or an email';

  @override
  String get contactEmailLabel => 'Email';

  @override
  String get contactCurrentPasswordLabel => 'Current password';

  @override
  String get contactCurrentPasswordHelper => 'Needed to change how you sign in';

  @override
  String get contactCurrentPasswordEmpty => 'Enter your current password';

  @override
  String get contactSaved => 'Sign-in details saved';

  @override
  String get dashboardSubtitle => 'Your shop, at a glance';

  @override
  String get dashboardSignOut => 'Sign out';

  @override
  String get dashboardTodaysSales => 'Today’s sales';

  @override
  String get dashboardTodayBadge => 'TODAY';

  @override
  String get dashboardGrossProfit => 'Gross profit';

  @override
  String get dashboardNetProfit => 'Net profit';

  @override
  String get dashboardQuickActions => 'Quick actions';

  @override
  String get dashboardNewSale => 'New sale';

  @override
  String get dashboardAddProduct => 'Add product';

  @override
  String get dashboardReceiveStock => 'Receive stock';

  @override
  String get dashboardStockSnapshot => 'Stock snapshot';

  @override
  String get dashboardViewAll => 'View all';

  @override
  String get dashboardUnitsInStock => 'Units in stock';

  @override
  String get dashboardStockCostValue => 'Stock cost value';

  @override
  String get dashboardAtReorderLevel => 'At reorder level';

  @override
  String get dashboardRecentSales => 'Recent sales';

  @override
  String get dashboardNoSales => 'No sales yet';

  @override
  String get dashboardNoSalesMessage =>
      'Your completed sales will show up here.';

  @override
  String get dashboardVoided => 'Voided';

  @override
  String get exportTile => 'Download sales and purchases';

  @override
  String get exportTileSubtitle => 'Excel file for up to one month';

  @override
  String get exportTitle => 'Download to Excel';

  @override
  String get exportIntro =>
      'Choose a period of up to one month (31 days). The file has a summary, every sale with its seller, every item sold, and every purchase.';

  @override
  String get exportFrom => 'From';

  @override
  String get exportTo => 'To';

  @override
  String get exportThisMonth => 'This month';

  @override
  String get exportLastMonth => 'Last month';

  @override
  String get exportLast7Days => 'Last 7 days';

  @override
  String exportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get exportTooLong => 'Choose a period of one month (31 days) or less.';

  @override
  String get exportButton => 'Download Excel';

  @override
  String exportShareText(String from, String to) {
    return 'Koo sales and purchases, $from – $to';
  }

  @override
  String get exportOfflineNote =>
      'Needs internet. Sales recorded offline appear once they are sent.';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotHeading => 'Forgot your password?';

  @override
  String get forgotIntro =>
      'Enter the phone number or email you sign in with. We’ll send you a 6-digit code by SMS or email.';

  @override
  String get forgotSendCode => 'Send code';

  @override
  String get forgotCodeSentFallback =>
      'Check your messages for a 6-digit code.';

  @override
  String get forgotPasswordChanged => 'Password changed';

  @override
  String get forgotCheckPhone => 'Check your phone';

  @override
  String get forgotCheckEmail => 'Check your email';

  @override
  String forgotEnterCodeFor(String identifier) {
    return 'Enter the code we sent to $identifier and choose a new password.';
  }

  @override
  String get forgotCodeLabel => '6-digit code';

  @override
  String get forgotCodeInvalid => 'Enter the 6 digits we sent you';

  @override
  String get forgotNewPasswordLabel => 'New password';

  @override
  String get forgotNewPasswordHelper => 'At least 10 characters';

  @override
  String get forgotPasswordTooLong => 'Use at most 128 characters';

  @override
  String get forgotSetNewPassword => 'Set new password';

  @override
  String forgotResendIn(int seconds) {
    return 'Send a new code in ${seconds}s';
  }

  @override
  String get forgotResend => 'Send a new code';

  @override
  String get forgotChangePhone => 'Change phone';

  @override
  String get forgotChangeEmail => 'Change email';

  @override
  String get inventoryTitleOwner => 'Inventory';

  @override
  String inventorySummary(int products, int low) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products products',
      one: '1 product',
    );
    return '$_temp0 · $low need attention';
  }

  @override
  String get inventoryAddProduct => 'Add product';

  @override
  String get inventoryPrintLabels => 'Print labels';

  @override
  String get inventoryLabelsShareText => 'Koo product labels';

  @override
  String get inventorySearchHint => 'Search name or SKU';

  @override
  String get inventoryLowStock => 'Low stock';

  @override
  String get inventoryEmptyTitle => 'No products yet';

  @override
  String get inventoryNothingFound => 'Nothing found';

  @override
  String get inventoryNothingFoundMessage => 'Try another name or SKU.';

  @override
  String get inventoryEmptyOwnerMessage =>
      'Add your products to start keeping track.';

  @override
  String get inventoryEmptyStaffMessage =>
      'The shop owner has not added products yet.';

  @override
  String get inventoryNeedCategory =>
      'Add a category first in More → Manage categories';

  @override
  String inventorySkuLabel(String sku) {
    return 'SKU $sku';
  }

  @override
  String get inventoryOnHand => 'On hand';

  @override
  String get inventorySellPrice => 'Sell price';

  @override
  String get inventoryCost => 'Cost';

  @override
  String get inventoryReorderAt => 'Reorder at';

  @override
  String inventoryCategoryLine(String category) {
    return 'Category · $category';
  }

  @override
  String get inventoryUncategorised => 'Uncategorised';

  @override
  String get inventoryRunningLow =>
      'Running low. Let the shop owner know so it can be restocked.';

  @override
  String get inventoryInStock => 'In stock.';

  @override
  String get inventoryEditProduct => 'Edit product';

  @override
  String get inventoryAdjustStock => 'Adjust stock';

  @override
  String get inventoryViewHistory => 'View stock history';

  @override
  String get inventoryHistoryTitle => 'Stock history';

  @override
  String inventoryHistorySubtitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recent movements',
      one: '1 recent movement',
    );
    return '$name · $_temp0';
  }

  @override
  String get inventoryNoMovements => 'No movements';

  @override
  String get inventoryNoMovementsMessage => 'Stock activity will appear here.';

  @override
  String get inventoryReasonSale => 'Sale';

  @override
  String get inventoryReasonPurchase => 'Purchase received';

  @override
  String inventoryReasonVoid(String receipt) {
    return 'Void $receipt';
  }

  @override
  String get inventoryMovementIn => 'Stock in';

  @override
  String get inventoryMovementOut => 'Stock out';

  @override
  String get inventoryMovementAdjustment => 'Adjustment';

  @override
  String get inventoryNoCategory => 'No category';

  @override
  String get inventoryBadgeLow => 'LOW';

  @override
  String get inventoryBadgeInStock => 'IN STOCK';

  @override
  String get inventoryRequired => 'Required';

  @override
  String get inventoryInvalidAmount => 'Enter a valid amount';

  @override
  String get inventoryWholeNumber => 'Use a whole number';

  @override
  String inventoryPhotoCameraError(String error) {
    return 'Could not open the camera: $error';
  }

  @override
  String inventoryPhotoGalleryError(String error) {
    return 'Could not open the photo library: $error';
  }

  @override
  String get inventoryPhotoOptional => 'Photo (optional)';

  @override
  String get inventoryPhotoTake => 'Camera';

  @override
  String get inventoryPhotoGallery => 'Gallery';

  @override
  String get inventoryAddAProduct => 'Add a product';

  @override
  String get inventoryProductName => 'Product name';

  @override
  String get inventorySkuField => 'SKU / item code';

  @override
  String get inventoryCategory => 'Category';

  @override
  String get inventoryCostPrice => 'Cost price';

  @override
  String get inventorySellingPrice => 'Selling price';

  @override
  String get inventoryLowStockAlert => 'Low stock alert at';

  @override
  String get inventoryOpeningStock => 'Opening stock';

  @override
  String get inventorySaveChanges => 'Save changes';

  @override
  String get inventorySaveProduct => 'Save product';

  @override
  String get inventoryProductUpdated => 'Product updated';

  @override
  String get inventoryProductAdded => 'Product added';

  @override
  String inventoryPhotoNotSaved(String error) {
    return 'The product was saved, but its photo was not: $error';
  }

  @override
  String inventoryAdjustSubtitle(String name, String quantity) {
    return '$name · $quantity on hand';
  }

  @override
  String get inventoryAddStock => 'Add stock';

  @override
  String get inventoryQuantity => 'Quantity';

  @override
  String get inventoryReason => 'Reason';

  @override
  String get inventorySaveAdjustment => 'Save adjustment';

  @override
  String get inventoryStockUpdated => 'Stock updated';

  @override
  String get inventoryAllCategories => 'All';

  @override
  String inventoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get inventoryCategoryEmptyMessage =>
      'No products in this category yet.';

  @override
  String get inventoryPrintDialogTitle => 'Print barcode labels';

  @override
  String inventoryPrintDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Preparing $count labels. Do you want to include the selling price?',
      one: 'Preparing 1 label. Do you want to include the selling price?',
    );
    return '$_temp0';
  }

  @override
  String get inventoryIncludePrice => 'Include selling price';

  @override
  String get inventoryIncludePriceHint =>
      'Turn off to print name and barcode only';

  @override
  String get inventoryPrintAction => 'Print labels';

  @override
  String get inventoryPrintOneLabel => 'Print barcode';

  @override
  String inventoryAddToRequested(String query) {
    return 'Add \"$query\" to requested list';
  }

  @override
  String get inventoryRequestedTooltip => 'Customer requests';

  @override
  String get legalTitle => 'Terms and privacy';

  @override
  String get legalTermsTab => 'Terms of Use';

  @override
  String get legalPrivacyTab => 'Privacy Policy';

  @override
  String get legalTileSubtitle => 'How Koo works and how we protect your data';

  @override
  String get authLegalNotice =>
      'By creating an account, you agree to Koo\'s Terms of Use and Privacy Policy.';

  @override
  String get authLegalRead => 'Read them';

  @override
  String get lockLockedTitle => 'Koo is locked';

  @override
  String get lockEnterPin => 'Enter your PIN';

  @override
  String lockEnterPinFor(String account) {
    return 'Enter your PIN for $account';
  }

  @override
  String get lockWrongPin => 'Wrong PIN. Try again.';

  @override
  String lockTooManyTries(int seconds) {
    return 'Too many wrong PINs. Try again in ${seconds}s.';
  }

  @override
  String get lockForgotPinSignOut => 'Forgot PIN? Sign out';

  @override
  String get lockSignOutWarning =>
      'Signing out removes the PIN. Sign in again with your account password.';

  @override
  String get lockSignOut => 'Sign out';

  @override
  String get lockAppLockTitle => 'App lock';

  @override
  String get lockRequirePin => 'Require a PIN to open Koo';

  @override
  String lockPinOn(int length) {
    return '$length-digit PIN is on';
  }

  @override
  String get lockOff => 'Off — anyone with this phone can open Koo';

  @override
  String get lockChangePin => 'Change PIN';

  @override
  String get lockHelp =>
      'The PIN only protects Koo on this phone. Koo locks when it opens and when you come back after 30 seconds away.\n\nForgot your PIN? Choose \"Forgot PIN? Sign out\" on the lock screen and sign in again with your account password. Signing out always removes the PIN.';

  @override
  String get lockAppLockOn => 'App lock on';

  @override
  String get lockAppLockOff => 'App lock off';

  @override
  String get lockConfirmToTurnOff => 'Enter your PIN to turn off app lock';

  @override
  String get lockEnterCurrentPin => 'Enter your current PIN';

  @override
  String get lockPinChanged => 'PIN changed';

  @override
  String get lockPinsDidNotMatch =>
      'The PINs didn\'t match. Choose a PIN again.';

  @override
  String get lockSetPinTitle => 'Set a PIN';

  @override
  String lockChoosePin(int min, int max) {
    return 'Choose a $min–$max digit PIN';
  }

  @override
  String get lockEnterSameAgain => 'Enter the same PIN again';

  @override
  String get lockConfirmPinTitle => 'Confirm PIN';

  @override
  String lockDigitsEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count digits entered',
      one: '1 digit entered',
    );
    return '$_temp0';
  }

  @override
  String get lockDeleteDigit => 'Delete digit';

  @override
  String get moreStaffHeaderSubtitle => 'Sales staff access';

  @override
  String get moreSalesStaff => 'Sales staff';

  @override
  String get moreHeaderSubtitle => 'Stock in, costs, and settings';

  @override
  String get moreShopOwner => 'Shop owner';

  @override
  String get moreShopOperations => 'Shop operations';

  @override
  String get moreReceivePurchase => 'Receive a purchase';

  @override
  String get moreReceivePurchaseSubtitle => 'Add delivered items into stock';

  @override
  String get moreRecordExpense => 'Record an expense';

  @override
  String get moreRecordExpenseSubtitle => 'Rent, transport, utilities and more';

  @override
  String get moreManageCategories => 'Manage categories';

  @override
  String moreCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count product categories',
      one: '1 product category',
    );
    return '$_temp0';
  }

  @override
  String get moreStaffAccess => 'Sales staff access';

  @override
  String get moreStaffAccessSubtitle =>
      'Add staff who can record sales and view reports';

  @override
  String get moreStaffPerformance => 'Staff performance';

  @override
  String get moreStaffPerformanceSubtitle =>
      'Sales and profit by person, today to this month';

  @override
  String get moreNoPurchasesMessage => 'Received stock will appear here.';

  @override
  String get moreNoExpensesMessage =>
      'Record shop running costs to track net profit.';

  @override
  String get moreExpenseGeneral => 'General';

  @override
  String get moreAddProductsFirst => 'Add products before receiving stock.';

  @override
  String get moreSupplierOptional => 'Supplier (optional)';

  @override
  String get morePurchaseNotes => 'Purchase description (optional)';

  @override
  String get morePurchaseNotesHint =>
      'Add details about this delivery or purchase';

  @override
  String get moreDeliveredItems => 'Delivered items';

  @override
  String get moreUnitCost => 'Unit cost';

  @override
  String get morePurchaseTotal => 'Purchase total';

  @override
  String get moreReceiveStock => 'Receive stock';

  @override
  String get moreEnterValidCost => 'Enter a valid cost for each selected item.';

  @override
  String get morePurchaseReceived => 'Purchase received and stock updated';

  @override
  String get moreCategories => 'Categories';

  @override
  String get moreNoCategories => 'No categories';

  @override
  String get moreNoCategoriesMessage =>
      'Create a category to organise your products.';

  @override
  String get moreProductCategory => 'Product category';

  @override
  String get moreDeleteCategoryTitle => 'Delete category?';

  @override
  String moreDeleteCategoryMessage(String name) {
    return 'Delete $name? Categories assigned to products cannot be removed.';
  }

  @override
  String get moreCategoryDeleted => 'Category deleted';

  @override
  String get moreAddSalesStaff => 'Add sales staff';

  @override
  String get moreNoSalesStaff => 'No sales staff yet';

  @override
  String get moreNoSalesStaffMessage =>
      'Add a staff login for recording sales and viewing sales reports.';

  @override
  String get moreSalesAccess => 'Sales access';

  @override
  String get moreFullNameOptional => 'Full name (optional)';

  @override
  String get morePhoneOrEmail => 'Phone or email';

  @override
  String get morePhoneOrEmailHint => '0911 223 344 or name@example.com';

  @override
  String get moreStaffSignInHelper => 'They sign in with this';

  @override
  String get moreStaffPassword => 'Password for staff login';

  @override
  String get morePasswordTooShort => 'Use at least 10 characters';

  @override
  String get moreCreateLogin => 'Create login';

  @override
  String get moreStaffCreated => 'Sales staff login created';

  @override
  String get moreRemoveStaffTitle => 'Remove sales staff?';

  @override
  String moreRemoveStaffMessage(String name) {
    return 'Remove $name from sales staff? They will no longer be able to access this shop.';
  }

  @override
  String get moreThisPerson => 'this person';

  @override
  String get moreStaffRemoved => 'Sales staff removed';

  @override
  String get moreSignOut => 'Sign out';

  @override
  String get moreTrialEnded => 'Your free trial has ended';

  @override
  String moreTrialDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left in your free trial',
      one: '1 day left in your free trial',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptionActive => 'Your subscription is active';

  @override
  String get moreSubscriptionEnded => 'Your trial or subscription has ended';

  @override
  String get moreSubscriptionUnavailable =>
      'Subscription details are unavailable';

  @override
  String get moreShopPlan => 'Shop plan';

  @override
  String get moreStatusTrial => 'Trial';

  @override
  String get moreStatusActive => 'Active';

  @override
  String get moreStatusExpired => 'Expired';

  @override
  String get moreYourShops => 'Your shops';

  @override
  String get moreShopsSubtitleNone => 'Switch shops or add a new one';

  @override
  String moreShopsSubtitle(String shop, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shops',
      one: '1 shop',
    );
    return '$shop · $_temp0';
  }

  @override
  String get moreSignInDetails => 'Sign-in details';

  @override
  String get moreAddPhoneToo => 'Add a phone number too';

  @override
  String get moreAddEmailToo => 'Add an email too';

  @override
  String get moreAppLock => 'App lock';

  @override
  String get moreAppLockOn => 'PIN on · locks when you leave Koo';

  @override
  String get moreAppLockOff => 'Off · add a PIN to protect Koo on this phone';

  @override
  String get moreRequired => 'Required';

  @override
  String get moreAmountAboveZero => 'Enter an amount above zero';

  @override
  String get moreExpenseWhatFor => 'What was it for?';

  @override
  String get moreAmount => 'Amount';

  @override
  String get moreCategoryOptional => 'Category (optional)';

  @override
  String get moreExpenseCategoryHint => 'Rent, transport, utilities';

  @override
  String get moreSaveExpense => 'Save expense';

  @override
  String get moreExpenseRecorded => 'Expense recorded';

  @override
  String get moreEditCategory => 'Edit category';

  @override
  String get moreNewCategory => 'New category';

  @override
  String get moreCategoryName => 'Category name';

  @override
  String get moreDescriptionOptional => 'Description (optional)';

  @override
  String get moreSaveChanges => 'Save changes';

  @override
  String get moreSaveCategory => 'Save category';

  @override
  String get moreCategoryUpdated => 'Category updated';

  @override
  String get moreCategoryAdded => 'Category added';

  @override
  String get moreCustomerRequests => 'Customer requests';

  @override
  String moreCustomerRequestsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items waiting to be stocked',
      one: '1 item waiting to be stocked',
      zero: 'Record items customers ask for',
    );
    return '$_temp0';
  }

  @override
  String get moreTransferProducts => 'Transfer products';

  @override
  String get moreTransferProductsSubtitle =>
      'Move stock from this shop to another shop';

  @override
  String get morePurchaseRequestsTitle => 'Customer requests to check';

  @override
  String get morePurchaseRequestsHint =>
      'Select any requested items included in this purchase';

  @override
  String get notificationView => 'View';

  @override
  String get offlineBannerTitle => 'You\'re offline';

  @override
  String get offlineBannerBody =>
      'You can keep selling. Sales are saved on this phone and sent when you\'re back online.';

  @override
  String offlineLastUpdated(String time) {
    return 'Last updated $time';
  }

  @override
  String offlineWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales waiting to sync',
      one: '1 sale waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String get offlineSyncing => 'Sending sales to your shop…';

  @override
  String offlineFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offline sales couldn\'t be saved',
      one: '1 offline sale couldn\'t be saved',
    );
    return '$_temp0';
  }

  @override
  String get offlineFailedHint => 'Open Sales to try again or remove it.';

  @override
  String get offlineOpenSales => 'Open Sales';

  @override
  String get offlineTryAgain => 'Try again';

  @override
  String get offlineStillOffline =>
      'Still offline. Koo keeps trying by itself.';

  @override
  String get offlineBackOnline =>
      'You\'re back online. Everything is up to date.';

  @override
  String get offlineStillWaiting =>
      'No internet yet. The sale will be sent when you\'re back online.';

  @override
  String get offlineSaleLabel => 'Saved offline';

  @override
  String get offlineSavedSale =>
      'No internet. The sale is saved on this phone and will be sent automatically.';

  @override
  String get offlinePendingChip => 'Waiting to sync';

  @override
  String offlineSyncError(String reason) {
    return 'Couldn\'t save: $reason';
  }

  @override
  String get offlineRemoveTitle => 'Remove this sale?';

  @override
  String get offlineRemoveMessage =>
      'It was never saved to your shop. Its items go back into stock.';

  @override
  String get offlineRemoved => 'Sale removed';

  @override
  String get offlineSyncDone => 'Sale saved to your shop';

  @override
  String get offlineSignOutTitle => 'Some sales are not sent yet';

  @override
  String offlineSignOutMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales are',
      one: '1 sale is',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They',
      one: 'It',
    );
    return '$_temp0 still on this phone. $_temp1 will be sent the next time you sign in to this account with internet.';
  }

  @override
  String get offlineSignOut => 'Sign out';

  @override
  String get paymentAccountsTitle => 'Where to pay';

  @override
  String get paymentAccountsHint =>
      'Send the plan price to one of these accounts, then enter the transaction number from your receipt.';

  @override
  String get paymentCopy => 'Copy number';

  @override
  String paymentCopied(String name) {
    return '$name number copied';
  }

  @override
  String paymentSendTo(String amount) {
    return 'Send $amount to:';
  }

  @override
  String get paymentPaidWith => 'Paid with';

  @override
  String get paymentOther => 'Other';

  @override
  String get adminPaymentAccountsSection => 'Payment accounts';

  @override
  String get adminPaymentAccountsHint =>
      'Shop owners see the accounts that are switched on when they pay for a plan.';

  @override
  String get adminAccountNotSet => 'Not set up yet';

  @override
  String get adminAccountShown => 'Shown to owners';

  @override
  String get adminAccountHidden => 'Hidden from owners';

  @override
  String adminAccountTitle(String name) {
    return '$name account';
  }

  @override
  String get adminAccountNumberTelebirr => 'Telebirr number or merchant ID';

  @override
  String get adminAccountNumberCbe => 'CBE account number';

  @override
  String get adminAccountName => 'Account name';

  @override
  String get adminAccountShow => 'Show to shop owners';

  @override
  String get adminAccountNeedsDetails =>
      'Enter the account name and number first.';

  @override
  String get adminSaveAccount => 'Save account';

  @override
  String get adminAccountSaved => 'Account saved';

  @override
  String get moreViewPurchases => 'View purchases';

  @override
  String get moreViewPurchasesSubtitle => 'Every delivery received, by date';

  @override
  String get moreViewExpenses => 'View expenses';

  @override
  String get moreViewExpensesSubtitle => 'Every cost recorded, by date';

  @override
  String get recordsToday => 'Today';

  @override
  String get recordsLast7Days => 'Last 7 days';

  @override
  String get recordsThisMonth => 'This month';

  @override
  String get recordsLastMonth => 'Last month';

  @override
  String get recordsPickDates => 'Pick dates';

  @override
  String get purchasesTitle => 'Purchases';

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get purchasesTotal => 'Total received';

  @override
  String get expensesTotal => 'Total spent';

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count purchases',
      one: '1 purchase',
      zero: 'No purchases',
    );
    return '$_temp0';
  }

  @override
  String expensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: 'No expenses',
    );
    return '$_temp0';
  }

  @override
  String get purchasesEmpty => 'No purchases in this period';

  @override
  String get expensesEmpty => 'No expenses in this period';

  @override
  String get purchasesNoSupplier => 'No supplier';

  @override
  String purchaseProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String recordsBy(String name) {
    return 'by $name';
  }

  @override
  String get recordsVoided => 'Voided';

  @override
  String get recordsVoidedNote =>
      'Voided purchases are not counted in the total.';

  @override
  String recordsLimitNote(int count) {
    return 'Showing the latest $count. Choose a shorter period to see them all.';
  }

  @override
  String get expensesByCategory => 'By category';

  @override
  String inventoryInShop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In shop $count days',
      one: 'In shop 1 day',
      zero: 'Received today',
    );
    return '$_temp0';
  }

  @override
  String inventoryLastReceived(String date) {
    return 'Last received $date';
  }

  @override
  String inventoryAddedOn(String date) {
    return 'Added $date, never received since';
  }

  @override
  String reportsOnlyYourSales(String range) {
    return 'Only sales you made · $range';
  }

  @override
  String get reportsWeek => 'Week';

  @override
  String get reportsMonth => 'Month';

  @override
  String get reportsYear => 'Year';

  @override
  String get reportsCategory => 'Category';

  @override
  String get reportsAllCategories => 'All categories';

  @override
  String get reportsProduct => 'Product';

  @override
  String get reportsAllProducts => 'All products';

  @override
  String get reportsTotals => 'Totals';

  @override
  String get reportsByProduct => 'By product';

  @override
  String get reportsByCategory => 'By category';

  @override
  String get reportsLoadError => 'Could not load report';

  @override
  String get reportsProductBreakdown => 'Product breakdown';

  @override
  String reportsItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get reportsCategoryBreakdown => 'Category breakdown';

  @override
  String reportsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoSalesInPeriod => 'No sales in this period';

  @override
  String get reportsProductsEmpty =>
      'Products will appear here after completed sales.';

  @override
  String get reportsCategoriesEmpty =>
      'Categories will appear here after completed sales.';

  @override
  String get reportsWeekdaysShort => 'Mon Tue Wed Thu Fri Sat Sun';

  @override
  String get reportsSalesByStaff => 'Sales by staff';

  @override
  String get reportsSalesByStaffSubtitle => 'Who sold what, and the profit';

  @override
  String get reportsChartTitleOwner => 'Sales and net profit';

  @override
  String get reportsChartTitle => 'Sales';

  @override
  String get reportsChartTapHint => 'Tap a bar to see its numbers';

  @override
  String get reportsTotalSales => 'Total sales';

  @override
  String get reportsNetProfit => 'Net profit';

  @override
  String get reportsSalesRevenue => 'Sales revenue';

  @override
  String get reportsUnitsSold => 'Units sold';

  @override
  String get reportsTransactions => 'Transactions';

  @override
  String get reportsDiscounts => 'Discounts';

  @override
  String get reportsCostOfGoods => 'Cost of goods';

  @override
  String get reportsGrossProfit => 'Gross profit';

  @override
  String get reportsExpenses => 'Expenses';

  @override
  String get reportsUncategorised => 'Uncategorised';

  @override
  String get reportsUnits => 'Units';

  @override
  String get reportsRevenue => 'Revenue';

  @override
  String get reportsCost => 'Cost';

  @override
  String get requestsTitle => 'Customer requests';

  @override
  String get requestsSubtitle =>
      'Items customers asked for that were not in stock';

  @override
  String get requestsFilterPending => 'Pending';

  @override
  String get requestsFilterPurchased => 'Purchased';

  @override
  String get requestsFilterAll => 'All';

  @override
  String get requestsEmptyTitle => 'No requested items';

  @override
  String get requestsEmptyMessage =>
      'When a customer asks for something not found, add it here so the owner can buy it.';

  @override
  String get requestsAddButton => 'Add request';

  @override
  String get requestsDialogTitle => 'Record requested item';

  @override
  String get requestsEditDialogTitle => 'Edit requested item';

  @override
  String get requestsNameLabel => 'Item name';

  @override
  String get requestsNameHint => 'e.g. AA Batteries, 1L Olive Oil';

  @override
  String get requestsNotesLabel => 'Notes (optional)';

  @override
  String get requestsNotesHint => 'Brand, size, or customer details';

  @override
  String get requestsSaved => 'Request saved';

  @override
  String get requestsUpdated => 'Request updated';

  @override
  String get requestsDeleted => 'Request removed';

  @override
  String requestsAskedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asked $count times',
      one: 'Asked 1 time',
    );
    return '$_temp0';
  }

  @override
  String requestsAskedBy(String person, String date) {
    return 'By $person · $date';
  }

  @override
  String get requestsAskAgain => '+1 Asked';

  @override
  String get requestsAskAgainDone => 'Request count updated';

  @override
  String get requestsAddProduct => 'Add as product';

  @override
  String get requestsMarkPurchased => 'Mark purchased';

  @override
  String get requestsDismiss => 'Dismiss';

  @override
  String get requestsReopen => 'Reopen';

  @override
  String get requestsStatusPending => 'Pending';

  @override
  String get requestsStatusPurchased => 'Purchased';

  @override
  String get requestsStatusDismissed => 'Dismissed';

  @override
  String requestsLinkedProduct(String name) {
    return 'Added as $name';
  }

  @override
  String salesTodaySummary(int count, String total) {
    return '$count today · $total';
  }

  @override
  String get salesNewSale => 'New sale';

  @override
  String get salesFilterAll => 'All';

  @override
  String get salesFilterCompleted => 'Completed';

  @override
  String get salesFilterVoided => 'Voided';

  @override
  String get salesEmptyTitle => 'No sales yet';

  @override
  String get salesEmptyMessage =>
      'Tap New sale when a customer is ready to check out.';

  @override
  String get salesStartSale => 'Start a sale';

  @override
  String get salesNeedProducts =>
      'Add products to your inventory before creating a sale.';

  @override
  String get salesVoidTitle => 'Void this sale?';

  @override
  String salesVoidMessage(String receipt) {
    return '$receipt will be removed from profit totals and its products returned to stock.';
  }

  @override
  String get salesKeepSale => 'Keep sale';

  @override
  String get salesVoidSale => 'Void sale';

  @override
  String get salesVoidDone => 'Sale voided and stock returned';

  @override
  String salesDateSoldBy(String date, String seller) {
    return '$date · Sold by $seller';
  }

  @override
  String get salesDiscount => 'Discount';

  @override
  String get salesVoid => 'Void';

  @override
  String get salesAllOutOfStock => 'Everything is out of stock';

  @override
  String get salesReceiveStockFirst => 'Receive stock before checking out.';

  @override
  String get salesSearchProducts => 'Search products';

  @override
  String get salesSearchHint => 'Product name or item code';

  @override
  String get salesClearSearch => 'Clear search';

  @override
  String get salesProductsInStock => 'Products in stock';

  @override
  String get salesBestSellers => 'Best sellers';

  @override
  String get salesSearchPrompt =>
      'Search by product name or item code to add items.';

  @override
  String salesNoMatch(String query) {
    return 'No products in stock match \"$query\".';
  }

  @override
  String salesProductLine(String sku, String price, String stock) {
    return '$sku · $price · $stock in stock';
  }

  @override
  String get salesPayment => 'Payment';

  @override
  String get salesPaymentCash => 'Cash';

  @override
  String get salesPaymentCard => 'Card';

  @override
  String get salesPaymentMobileMoney => 'Mobile money';

  @override
  String get salesPaymentCredit => 'Credit';

  @override
  String get salesPaymentOther => 'Other';

  @override
  String get salesSubtotal => 'Subtotal';

  @override
  String get salesTotalDue => 'Total due';

  @override
  String get salesCompleteSale => 'Complete sale';

  @override
  String get salesCompleted => 'Sale completed';

  @override
  String get salesScanTooltip => 'Scan barcode';

  @override
  String get salesScanTitle => 'Scan products';

  @override
  String get salesScanHint =>
      'Point the camera at a product\'s barcode. Each scan adds one to the sale.';

  @override
  String get salesScanDone => 'Done';

  @override
  String salesScanAdded(String name, int count) {
    return '$name added · $count in this sale';
  }

  @override
  String salesScanNotFound(String code) {
    return 'No product with code $code';
  }

  @override
  String salesScanOutOfStock(String name) {
    return '$name is out of stock';
  }

  @override
  String salesScanMaxInSale(String name, int count) {
    return 'Only $count of $name in stock';
  }

  @override
  String get salesScanCameraError =>
      'The camera could not be opened. Allow camera access for Koo in the phone\'s settings.';

  @override
  String get salesNotFoundRecordRequest =>
      'Item not found? Add to customer requests';

  @override
  String salesRequestAdded(String name) {
    return '\"$name\" added to customer requests';
  }

  @override
  String get shopsTitle => 'Your shops';

  @override
  String get shopsAdd => 'Add shop';

  @override
  String shopsOwnerSummary(int owned, int max) {
    return 'You own $owned of $max shops. Each shop has its own stock, staff and subscription.';
  }

  @override
  String get shopsStaffSummary =>
      'Shops you work in. Only shop owners can add shops.';

  @override
  String get shopsNoneFound => 'No shops found';

  @override
  String get shopsPullToRefresh => 'Pull down to refresh.';

  @override
  String shopsSwitchedTo(String name) {
    return 'Switched to $name';
  }

  @override
  String shopsLimitReached(int max) {
    return 'You can own up to $max shops.';
  }

  @override
  String get shopsAddDialogTitle => 'Add a shop';

  @override
  String get shopsNameLabel => 'Shop name';

  @override
  String get shopsNameEmpty => 'Enter a shop name';

  @override
  String shopsNameTooLong(int max) {
    return 'Use at most $max characters';
  }

  @override
  String get shopsNewShopNote =>
      'New shops need a subscription before you can record stock or sales. You can choose a plan right after creating it.';

  @override
  String get shopsCreate => 'Create shop';

  @override
  String shopsCreated(String name) {
    return '$name created. Choose a plan to start using it.';
  }

  @override
  String get shopsRoleOwner => 'Owner';

  @override
  String get shopsRoleSales => 'Sales staff';

  @override
  String get shopsPlanTrial => 'Free trial';

  @override
  String get shopsPlanActive => 'Active plan';

  @override
  String get shopsPlanOverdue => 'Payment overdue';

  @override
  String get shopsPlanCanceled => 'Canceled';

  @override
  String get shopsPlanUnknown => 'Plan unknown';

  @override
  String get shopsCurrent => 'Current';

  @override
  String get staffPerfTitle => 'Staff performance';

  @override
  String get staffPerfToday => 'Today';

  @override
  String get staffPerfThisWeek => 'This week';

  @override
  String get staffPerfThisMonth => 'This month';

  @override
  String get staffPerfMonths =>
      'January February March April May June July August September October November December';

  @override
  String staffPerfRangeToday(String date) {
    return 'Today, $date';
  }

  @override
  String staffPerfRangeWeek(String start, String end) {
    return '$start – $end';
  }

  @override
  String staffPerfRangeMonth(String month, String year) {
    return '$month $year';
  }

  @override
  String get staffPerfCouldNotLoad => 'Could not load';

  @override
  String staffPerfErrorPullDown(String error) {
    return '$error\nPull down to try again.';
  }

  @override
  String get staffPerfSales => 'Sales';

  @override
  String get staffPerfProfit => 'Profit';

  @override
  String staffPerfSaleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
    );
    return '$_temp0';
  }

  @override
  String get staffPerfAfterCosts => 'After item costs';

  @override
  String get staffPerfByPerson => 'By person';

  @override
  String get staffPerfNoSalesToday => 'No sales yet today.';

  @override
  String get staffPerfNoSalesWeek => 'No sales yet this week.';

  @override
  String get staffPerfNoSalesMonth => 'No sales yet this month.';

  @override
  String get staffPerfAddStaffHint =>
      'Add sales staff in More → Sales staff access to compare them here.';

  @override
  String get staffPerfYou => 'You';

  @override
  String get staffPerfLeftShop => 'Left shop';

  @override
  String get staffPerfOwner => 'Owner';

  @override
  String staffPerfPersonProfit(String amount) {
    return 'Profit $amount';
  }

  @override
  String staffPerfShareOfSales(int percent) {
    return '$percent percent of all sales';
  }

  @override
  String get subscriptionTitle => 'Subscription';

  @override
  String get subscriptionYourShop => 'Your shop';

  @override
  String get subscriptionChoosePlan => 'Choose a plan';

  @override
  String get subscriptionPlansConfiguring => 'Plans are being configured';

  @override
  String get subscriptionPlansConfiguringMessage =>
      'The platform admin will publish prices and payment instructions here.';

  @override
  String get subscriptionPaymentRequests => 'Payment requests';

  @override
  String get subscriptionNoRequests => 'No payment requests yet.';

  @override
  String get subscriptionSafetyNote =>
      'Only submit the payer name, bank or mobile-money provider, and transaction reference. Never enter a PIN, password, card number, or banking login.';

  @override
  String get subscriptionTrialEnded => 'Trial has ended';

  @override
  String subscriptionTrialDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left in your trial',
      one: '1 day left in your trial',
    );
    return '$_temp0';
  }

  @override
  String subscriptionPaidThrough(String date) {
    return 'Paid through $date';
  }

  @override
  String get subscriptionStatusTrialing => 'Free trial';

  @override
  String get subscriptionStatusActive => 'Active';

  @override
  String get subscriptionStatusExpired => 'Expired';

  @override
  String get subscriptionStatusPastDue => 'Payment overdue';

  @override
  String get subscriptionStatusCanceled => 'Canceled';

  @override
  String get subscriptionCurrentPlan => 'Current plan';

  @override
  String subscriptionPlanMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionAwaitingReview => 'Request awaiting review';

  @override
  String get subscriptionIHavePaid => 'I have paid';

  @override
  String subscriptionRequestTitle(String months, String amount) {
    return '$months month plan · $amount';
  }

  @override
  String get subscriptionRequestPending => 'Pending';

  @override
  String get subscriptionRequestApproved => 'Approved';

  @override
  String get subscriptionRequestRejected => 'Rejected';

  @override
  String subscriptionTransaction(String number) {
    return 'Transaction: $number';
  }

  @override
  String subscriptionNote(String note) {
    return 'Note: $note';
  }

  @override
  String get subscriptionRequestSent => 'Payment request sent for review';

  @override
  String get subscriptionSubmitPayment => 'Submit payment';

  @override
  String subscriptionPlanTotal(String amount) {
    return 'Plan total: $amount';
  }

  @override
  String get subscriptionPayerName => 'Payer name';

  @override
  String get subscriptionPaymentChannel => 'Payment channel';

  @override
  String get subscriptionChannelBank => 'Bank transfer';

  @override
  String get subscriptionChannelMobileMoney => 'Mobile money';

  @override
  String get subscriptionChannelOther => 'Other';

  @override
  String get subscriptionProviderName => 'Bank or provider name';

  @override
  String get subscriptionTransactionNumber => 'Transaction number / reference';

  @override
  String get subscriptionNoSecrets =>
      'Do not enter a bank password, PIN, or card details.';

  @override
  String get subscriptionSendForReview => 'Send for review';

  @override
  String get subscriptionRequired => 'Required';

  @override
  String get summaryTile => 'Business summary';

  @override
  String get summaryTileSubtitle =>
      'Sales, costs and profit for a month or year';

  @override
  String get summarySales => 'Sales';

  @override
  String summarySalesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
      zero: 'No sales',
    );
    return '$_temp0';
  }

  @override
  String get summaryCostOfGoods => 'Cost of what you sold';

  @override
  String get summaryProfit => 'Profit';

  @override
  String get summaryStockBought => 'Stock you bought';

  @override
  String get summaryStockBoughtNote =>
      'Money spent on new stock. It is not taken off your profit until the stock is sold.';

  @override
  String get summaryStockBoughtTooMany =>
      'More than 500 purchases. Choose a single month for an exact total.';

  @override
  String get summaryEstimateNote =>
      'An estimate for your own records. It is not a tax return.';

  @override
  String get summaryShare => 'Share summary';

  @override
  String summaryShareTitle(String period) {
    return 'Koo summary, $period';
  }

  @override
  String summaryTaxLine(String rate) {
    return 'Tax on sales ($rate%)';
  }

  @override
  String get summaryTaxTitle => 'Tax';

  @override
  String get summaryTaxSetup => 'Set up tax';

  @override
  String get summaryTaxChange => 'Change tax';

  @override
  String get summaryTaxSwitch => 'Show an estimate of my tax';

  @override
  String get summaryTaxRate => 'Tax rate (%)';

  @override
  String get summaryTaxHelp =>
      'Ask your tax office for your rate. Koo works it out as a share of your sales total.';

  @override
  String get summaryTaxInvalid => 'Enter a rate above 0 and up to 100.';

  @override
  String summaryTaxLineProfit(String rate) {
    return 'Tax on profit ($rate%)';
  }

  @override
  String get summaryTaxBaseQuestion => 'My tax is a percentage of';

  @override
  String get summaryTaxHelpProfit =>
      'Ask your tax office for your rate. Koo works it out as a share of your profit, and a loss counts as zero. Profit tax is usually worked out for the whole year, so check the Year view.';

  @override
  String get transfersTitle => 'Stock transfers';

  @override
  String get transfersNew => 'New transfer';

  @override
  String get transfersNeedTwoShops =>
      'Create or join another shop in Your shops before transferring products.';

  @override
  String get transfersEmptyTitle => 'No transfers yet';

  @override
  String get transfersEmptyMessage =>
      'Move stock between your shops to balance inventory.';

  @override
  String transfersSentTo(String shop) {
    return 'Sent to $shop';
  }

  @override
  String transfersReceivedFrom(String shop) {
    return 'Received from $shop';
  }

  @override
  String transfersBy(String person, String date) {
    return 'By $person · $date';
  }

  @override
  String get transfersFromShop => 'From this shop';

  @override
  String get transfersToShop => 'Destination shop';

  @override
  String get transfersSelectShop => 'Choose destination shop';

  @override
  String get transfersNotesLabel => 'Transfer note (optional)';

  @override
  String get transfersNotesHint => 'Reason or delivery note';

  @override
  String get transfersSelectProducts => 'Products to transfer';

  @override
  String get transfersSearchHint => 'Search products in stock';

  @override
  String get transfersNoStock =>
      'No products with stock available to transfer.';

  @override
  String transfersAvailable(int count) {
    return '$count available';
  }

  @override
  String transfersSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Transfer $count units',
      one: 'Transfer 1 unit',
    );
    return '$_temp0';
  }

  @override
  String get transfersDone => 'Products transferred';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeStart => 'Get started';

  @override
  String welcomePageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get welcomeAboutTile => 'How Koo works';

  @override
  String get welcomeAboutSubtitle => 'A quick tour of what Koo can do';

  @override
  String get welcomeIntroTitle => 'Welcome to Koo';

  @override
  String get welcomeIntroBody =>
      'Run your shop from your phone: stock, sales and profit in one simple app.';

  @override
  String get welcomeIntroPoint1 => 'For small shops and growing ones';

  @override
  String get welcomeIntroPoint2 => 'Start with a free trial';

  @override
  String get welcomeIntroPoint3 => 'In English, Amharic and Afaan Oromo';

  @override
  String get welcomeStockTitle => 'Always know your stock';

  @override
  String get welcomeStockBody =>
      'See what you have, what is running low and what to buy next.';

  @override
  String get welcomeStockPoint1 => 'Alerts when stock runs low';

  @override
  String get welcomeStockPoint2 => 'Product photos and item codes';

  @override
  String get welcomeStockPoint3 => 'Add received purchases to stock';

  @override
  String get welcomeSellTitle => 'Sell in seconds';

  @override
  String get welcomeSellBody =>
      'Find items by name or code, with best sellers first. Every sale updates your stock.';

  @override
  String get welcomeSellPoint1 => 'Best sellers at the top';

  @override
  String get welcomeSellPoint2 => 'A receipt for every sale';

  @override
  String get welcomeSellPoint3 => 'Void a sale if you make a mistake';

  @override
  String get welcomeProfitTitle => 'See your real profit';

  @override
  String get welcomeProfitBody =>
      'Today, this week or this month: sales, costs, expenses and what you really earned.';

  @override
  String get welcomeProfitPoint1 => 'Profit after costs and expenses';

  @override
  String get welcomeProfitPoint2 => 'Your best-selling products';

  @override
  String get welcomeProfitPoint3 => 'Sales by each staff member';

  @override
  String get welcomeTeamTitle => 'Your team, safely';

  @override
  String get welcomeTeamBody =>
      'Give each seller their own sign-in. They sell and see their own sales; you see everything.';

  @override
  String get welcomeTeamPoint1 => 'Sales staff can\'t change stock or prices';

  @override
  String get welcomeTeamPoint2 => 'Run more than one shop';

  @override
  String get welcomeTeamPoint3 => 'A PIN lock keeps Koo private';
}
