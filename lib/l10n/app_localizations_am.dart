// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get deleteAccountTile => 'መለያ አጥፋ';

  @override
  String get deleteAccountTileSubtitle => 'መለያዎንና ሱቆችዎን ይዝጉ';

  @override
  String get deleteAccountIntro => 'መለያዎን ማጥፋት መለያውንና ያሉዎትን ሱቆች ሁሉ ይዘጋል።';

  @override
  String get deleteAccountPointSignOut =>
      'እርስዎም ሆኑ ሻጭ ሰራተኞችዎ በሙሉ ይወጣሉ፤ እነዚህን ሱቆች ከዚያ በኋላ መክፈት አይችሉም።';

  @override
  String get deleteAccountPointKept =>
      'መዝገቦችዎ ተዘግተው ይቀመጣሉ እንጂ አይሰረዙም፤ Koo-ን ካገኙ መለያውን መልሰን መክፈት እንችላለን።';

  @override
  String get deleteAccountPointRefund =>
      'ለደንበኝነት ክፍያ ቀደም ብለው የከፈሉት ገንዘብ አይመለስም።';

  @override
  String get deleteAccountPointContact => 'ስልክ ቁጥርዎና ኢሜይልዎ ለአዲስ መለያ ነፃ ይሆናሉ።';

  @override
  String get deleteAccountShops => 'የሚዘጉ ሱቆች';

  @override
  String get deleteAccountDownloadHint =>
      'መጀመሪያ ቅጂ ይፈልጋሉ? ሽያጮችዎንና ግዢዎችዎን በExcel ፋይል ያውርዱ።';

  @override
  String deleteAccountUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ከመስመር ውጭ የተመዘገቡ $count ሽያጮች ገና አልተላኩም።',
      one: 'ከመስመር ውጭ የተመዘገበ 1 ሽያጭ ገና አልተላከም።',
    );
    return '$_temp0 መለያዎን ከማጥፋትዎ በፊት ኢንተርኔት ያገናኙና እንዲላኩ ይጠብቁ።';
  }

  @override
  String get deleteAccountConfirm => 'መለያዬና ሱቆቼ እንደሚዘጉ ተረድቻለሁ።';

  @override
  String get deleteAccountConfirmNeeded => 'ለማረጋገጥ ሳጥኑን ይምረጡ';

  @override
  String get deleteAccountPasswordHelper => 'መለያዎን ለማጥፋት ያስፈልጋል';

  @override
  String get deleteAccountButton => 'መለያዬን አጥፋ';

  @override
  String get deleteAccountDialogTitle => 'መለያዎን ያጠፋሉ?';

  @override
  String get deleteAccountDialogMessage => 'አሁን ይወጣሉ። ይህን ለመመለስ Koo-ን ያግኙ።';

  @override
  String get deleteAccountDialogConfirm => 'አጥፋ';

  @override
  String get deleteAccountDone => 'መለያዎ ጠፍቷል።';

  @override
  String get adminTitle => 'የደንበኝነት ክፍያ ግምገማ';

  @override
  String get adminSubtitle => 'ጥቅሎች እና በእጅ የሚጸድቁ ክፍያዎች';

  @override
  String get adminSignOut => 'ውጣ';

  @override
  String get adminPlansSection => 'የጥቅል ዋጋዎች እና የክፍያ መመሪያዎች';

  @override
  String get adminPendingSection => 'በመጠባበቅ ላይ ያሉ የክፍያ ጥያቄዎች';

  @override
  String get adminNoPending => 'ግምገማ የሚጠብቅ የክፍያ ጥያቄ የለም።';

  @override
  String get adminPriceNotSet => 'አልተወሰነም';

  @override
  String adminPlanLine(int months, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months ወራት · $price',
      one: '1 ወር · $price',
    );
    return '$_temp0';
  }

  @override
  String get adminPlanAvailable => 'ለደንበኞች ቀርቧል';

  @override
  String get adminPlanHidden => 'እስኪዘጋጅ እና እስኪነቃ ድረስ ተደብቋል';

  @override
  String get adminEditPlan => 'ጥቅሉን አስተካክል';

  @override
  String adminRequestTitle(String shop, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$shop · $months ወራት',
      one: '$shop · 1 ወር',
    );
    return '$_temp0';
  }

  @override
  String get adminChannelBank => 'የባንክ ዝውውር';

  @override
  String get adminChannelMobileMoney => 'የሞባይል ገንዘብ';

  @override
  String get adminChannelOther => 'ሌላ';

  @override
  String adminProviderAndTransaction(String provider, String number) {
    return 'ባንክ/አገልግሎት ሰጪ፦ $provider · የግብይት ቁጥር፦ $number';
  }

  @override
  String adminOwner(String name) {
    return 'ባለቤት፦ $name';
  }

  @override
  String get adminReject => 'ውድቅ አድርግ';

  @override
  String get adminApprove => 'አጽድቅ';

  @override
  String get adminApproveTitle => 'ክፍያውን ላጽድቅ?';

  @override
  String get adminRejectTitle => 'ክፍያውን ውድቅ ላድርግ?';

  @override
  String get adminReviewNote => 'የግምገማ ማስታወሻ (አማራጭ)';

  @override
  String get adminApprovePlan => 'ጥቅሉን አጽድቅ';

  @override
  String get adminRejectRequest => 'ጥያቄውን ውድቅ አድርግ';

  @override
  String get adminPlanActivated => 'ጥቅሉ ነቅቷል';

  @override
  String get adminRequestRejected => 'የክፍያ ጥያቄው ውድቅ ተደርጓል';

  @override
  String adminConfigureTitle(String months) {
    return 'የ$months ወር ጥቅል አዘጋጅ';
  }

  @override
  String get adminPrice => 'ዋጋ';

  @override
  String get adminCurrencyCode => 'የገንዘብ ኮድ';

  @override
  String get adminPaymentInstructions => 'የክፍያ መመሪያዎች';

  @override
  String get adminMakeAvailable => 'ለደንበኞች አቅርብ';

  @override
  String get adminSavePlan => 'ጥቅሉን አስቀምጥ';

  @override
  String get authTitleSignIn => 'እንኳን ደህና መጡ';

  @override
  String get authTitleRegister => 'ሱቅዎን ያዘጋጁ';

  @override
  String get authSubtitleSignIn => 'በሱቅዎ ምን እየሆነ እንዳለ ለማየት ይግቡ።';

  @override
  String get authSubtitleRegister => 'ለመጀመር የባለቤት መለያዎን ይፍጠሩ።';

  @override
  String get authNameLabel => 'ስምዎ';

  @override
  String get authNameEmpty => 'ስምዎን ያስገቡ';

  @override
  String get authShopNameLabel => 'የሱቅ ስም';

  @override
  String get authIdentifierLabel => 'ስልክ ወይም ኢሜይል';

  @override
  String get authIdentifierHint => '0911 223 344 ወይም name@example.com';

  @override
  String get authIdentifierHelperRegister => 'ሌላውን በኋላ መጨመር ይችላሉ';

  @override
  String get authPasswordLabel => 'የይለፍ ቃል';

  @override
  String get authPasswordTooShort => 'ቢያንስ 10 ፊደላት ይጠቀሙ';

  @override
  String get authForgotPassword => 'የይለፍ ቃልዎን ረሱ?';

  @override
  String get authCreateAccountButton => 'የሱቅ መለያ ፍጠር';

  @override
  String get authSignInButton => 'ግባ';

  @override
  String get authSwitchToSignIn => 'መለያ አለዎት? ግባ';

  @override
  String get authSwitchToRegister => 'አዲስ ነዎት? የሱቅ መለያ ፍጠር';

  @override
  String get authFreeTrialNote => 'ሱቅዎ በነጻ ሙከራ ጊዜ ይጀምራል።';

  @override
  String get signupTelegramTitle => 'መመዝገብዎን በቴሌግራም ይጨርሱ';

  @override
  String get signupTelegramBody =>
      'የKoo ቦቱን ከፍተው Start ይጫኑ። መለያዎ ያኔ ይፈጠራል። ማገናኛው ለ30 ደቂቃ ይሰራል።';

  @override
  String get signupOpenTelegram => 'ቴሌግራምን ክፈት';

  @override
  String get signupCheckButton => 'Start ተጫንኩ';

  @override
  String get signupWaiting =>
      'መለያዎ ገና ዝግጁ አይደለም። በKoo ቦቱ Start ይጫኑ፣ ከዚያ ይህን ቁልፍ እንደገና ይጫኑ።';

  @override
  String get signupBackToForm => 'ወደ ቅጹ ተመለስ';

  @override
  String get appTitle => 'Koo';

  @override
  String get save => 'አስቀምጥ';

  @override
  String get cancel => 'ተው';

  @override
  String get delete => 'አጥፋ';

  @override
  String get remove => 'አስወግድ';

  @override
  String get add => 'ጨምር';

  @override
  String get edit => 'አስተካክል';

  @override
  String get done => 'ጨርሷል';

  @override
  String get close => 'ዝጋ';

  @override
  String get back => 'ተመለስ';

  @override
  String get next => 'ቀጣይ';

  @override
  String get confirm => 'አረጋግጥ';

  @override
  String get search => 'ፈልግ';

  @override
  String get retry => 'እንደገና ሞክር';

  @override
  String get loading => 'በመጫን ላይ…';

  @override
  String get optional => 'አማራጭ';

  @override
  String get saved => 'ተቀምጧል';

  @override
  String get unknown => 'ያልታወቀ';

  @override
  String get showPassword => 'የይለፍ ቃሉን አሳይ';

  @override
  String get hidePassword => 'የይለፍ ቃሉን ደብቅ';

  @override
  String get tabOverview => 'አጠቃላይ';

  @override
  String get tabStock => 'ክምችት';

  @override
  String get tabSales => 'ሽያጭ';

  @override
  String get tabReports => 'ሪፖርት';

  @override
  String get tabMore => 'ተጨማሪ';

  @override
  String get tabMySales => 'የኔ ሽያጭ';

  @override
  String get tabAccount => 'መለያ';

  @override
  String get shopBarActive => 'የአሁኑ ሱቅ';

  @override
  String get shopBarLoading => 'ሱቁ በመጫን ላይ…';

  @override
  String get shopBarNoPlan => 'ንቁ ጥቅል የለም';

  @override
  String get shopBarSwitch => 'ቀይር';

  @override
  String get shopBarShops => 'ሱቆች';

  @override
  String get monthsShort => 'ጃንዋ ፌብሩ ማርች ኤፕሪ ሜይ ጁን ጁላይ ኦገስ ሴፕቴ ኦክቶ ኖቬም ዲሴም';

  @override
  String get saleFallback => 'ሽያጭ';

  @override
  String get itemFallback => 'እቃ';

  @override
  String get errorNetwork =>
      'ከሰርቨሩ ጋር መገናኘት አልተቻለም። የኢንተርኔት ግንኙነትዎን አረጋግጠው እንደገና ይሞክሩ።';

  @override
  String get errorTimeout => 'ጥያቄው ጊዜው አልፏል። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get errorBadResponse => 'ሰርቨሩ Koo ሊያነበው የማይችል መልስ ላከ።';

  @override
  String errorRequestFailed(int status) {
    return 'ችግር ተፈጥሯል (ስህተት $status)። እባክዎ እንደገና ይሞክሩ።';
  }

  @override
  String get identifierEmpty => 'ስልክ ቁጥርዎን ወይም ኢሜይልዎን ያስገቡ';

  @override
  String get identifierBadEmail => 'ትክክለኛ ኢሜይል ያስገቡ';

  @override
  String get identifierBadPhone => 'ትክክለኛ ስልክ ቁጥር ያስገቡ፣ ለምሳሌ 0911 223 344';

  @override
  String get language => 'ቋንቋ';

  @override
  String get languageFollowPhone => 'እንደ ስልኩ';

  @override
  String get languageSubtitle => 'Koo በዚህ ስልክ የሚጠቀመውን ቋንቋ ይምረጡ';

  @override
  String get contactTitle => 'የመግቢያ መረጃ';

  @override
  String get contactIntro =>
      'በሁለቱም መግባት ይችላሉ። የይለፍ ቃል መቀየሪያ ኮዶች በSMS ወደ ስልክዎ ወይም በኢሜይል ይላካሉ።';

  @override
  String get contactPhoneLabel => 'ስልክ ቁጥር';

  @override
  String get contactKeepOne => 'ስልክ ቁጥር ወይም ኢሜይል ቢያንስ አንዱ ያስፈልጋል';

  @override
  String get contactEmailLabel => 'ኢሜይል';

  @override
  String get contactCurrentPasswordLabel => 'የአሁኑ የይለፍ ቃል';

  @override
  String get contactCurrentPasswordHelper => 'የመግቢያ መንገድዎን ለመቀየር ያስፈልጋል';

  @override
  String get contactCurrentPasswordEmpty => 'የአሁኑን የይለፍ ቃልዎን ያስገቡ';

  @override
  String get contactSaved => 'የመግቢያ መረጃ ተቀምጧል';

  @override
  String get dashboardSubtitle => 'ሱቅዎ በአጭሩ';

  @override
  String get dashboardSignOut => 'ውጣ';

  @override
  String get dashboardTodaysSales => 'የዛሬ ሽያጭ';

  @override
  String get dashboardTodayBadge => 'ዛሬ';

  @override
  String get dashboardGrossProfit => 'ጠቅላላ ትርፍ';

  @override
  String get dashboardNetProfit => 'የተጣራ ትርፍ';

  @override
  String get dashboardQuickActions => 'ፈጣን ተግባሮች';

  @override
  String get dashboardNewSale => 'አዲስ ሽያጭ';

  @override
  String get dashboardAddProduct => 'እቃ ጨምር';

  @override
  String get dashboardReceiveStock => 'ክምችት ተቀበል';

  @override
  String get dashboardStockSnapshot => 'የክምችት ሁኔታ';

  @override
  String get dashboardViewAll => 'ሁሉንም እይ';

  @override
  String get dashboardUnitsInStock => 'በክምችት ያለ ብዛት';

  @override
  String get dashboardStockCostValue => 'የክምችቱ የግዢ ዋጋ';

  @override
  String get dashboardAtReorderLevel => 'እንደገና መግዛት ያለባቸው';

  @override
  String get dashboardRecentSales => 'የቅርብ ጊዜ ሽያጮች';

  @override
  String get dashboardNoSales => 'እስካሁን ሽያጭ የለም';

  @override
  String get dashboardNoSalesMessage => 'የተጠናቀቁ ሽያጮችዎ እዚህ ይታያሉ።';

  @override
  String get dashboardVoided => 'ተሰርዟል';

  @override
  String get exportTile => 'ሽያጭና ግዢ አውርድ';

  @override
  String get exportTileSubtitle => 'እስከ አንድ ወር የሚሆን የExcel ፋይል';

  @override
  String get exportTitle => 'ወደ Excel አውርድ';

  @override
  String get exportIntro =>
      'እስከ አንድ ወር (31 ቀን) የሚሆን ጊዜ ይምረጡ። ፋይሉ ማጠቃለያ፣ እያንዳንዱን ሽያጭ ከሻጩ ጋር፣ የተሸጠውን እያንዳንዱን እቃ እና እያንዳንዱን ግዢ ይይዛል።';

  @override
  String get exportFrom => 'ከ';

  @override
  String get exportTo => 'እስከ';

  @override
  String get exportThisMonth => 'በዚህ ወር';

  @override
  String get exportLastMonth => 'ያለፈው ወር';

  @override
  String get exportLast7Days => 'ያለፉት 7 ቀናት';

  @override
  String exportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ቀናት',
      one: '1 ቀን',
    );
    return '$_temp0';
  }

  @override
  String get exportTooLong => 'አንድ ወር (31 ቀን) ወይም ከዚያ ያነሰ ጊዜ ይምረጡ።';

  @override
  String get exportButton => 'Excel አውርድ';

  @override
  String exportShareText(String from, String to) {
    return 'የKoo ሽያጭና ግዢ፣ $from – $to';
  }

  @override
  String get exportOfflineNote =>
      'ኢንተርኔት ያስፈልጋል። ከመስመር ውጭ የተመዘገቡ ሽያጮች ከተላኩ በኋላ ይታያሉ።';

  @override
  String get forgotTitle => 'የይለፍ ቃል ቀይር';

  @override
  String get forgotHeading => 'የይለፍ ቃልዎን ረሱ?';

  @override
  String get forgotIntro =>
      'የሚገቡበትን ስልክ ቁጥር ወይም ኢሜይል ያስገቡ። ባለ 6 አሃዝ ኮድ በSMS ወይም በኢሜይል እንልክልዎታለን።';

  @override
  String get forgotSendCode => 'ኮድ ላክ';

  @override
  String get forgotCodeSentFallback => 'ለባለ 6 አሃዝ ኮድ መልዕክቶችዎን ይመልከቱ።';

  @override
  String get forgotPasswordChanged => 'የይለፍ ቃል ተቀይሯል';

  @override
  String get forgotCheckPhone => 'ስልክዎን ይመልከቱ';

  @override
  String get forgotCheckEmail => 'ኢሜይልዎን ይመልከቱ';

  @override
  String forgotEnterCodeFor(String identifier) {
    return 'ወደ $identifier የላክነውን ኮድ ያስገቡና አዲስ የይለፍ ቃል ይምረጡ።';
  }

  @override
  String get forgotCodeLabel => 'ባለ 6 አሃዝ ኮድ';

  @override
  String get forgotCodeInvalid => 'የላክንልዎን 6 አሃዞች ያስገቡ';

  @override
  String get forgotNewPasswordLabel => 'አዲስ የይለፍ ቃል';

  @override
  String get forgotNewPasswordHelper => 'ቢያንስ 10 ፊደላት';

  @override
  String get forgotPasswordTooLong => 'ቢበዛ 128 ፊደላት ይጠቀሙ';

  @override
  String get forgotSetNewPassword => 'አዲስ የይለፍ ቃል አስቀምጥ';

  @override
  String forgotResendIn(int seconds) {
    return 'ከ$seconds ሰከንድ በኋላ አዲስ ኮድ ላክ';
  }

  @override
  String get forgotResend => 'አዲስ ኮድ ላክ';

  @override
  String get forgotChangePhone => 'ስልክ ቀይር';

  @override
  String get forgotChangeEmail => 'ኢሜይል ቀይር';

  @override
  String get inventoryTitleOwner => 'የእቃ ክምችት';

  @override
  String inventorySummary(int products, int low) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: '$products እቃዎች',
      one: '1 እቃ',
    );
    return '$_temp0 · $low ትኩረት ይፈልጋሉ';
  }

  @override
  String get inventoryAddProduct => 'እቃ ጨምር';

  @override
  String get inventoryPrintLabels => 'መለያዎችን አትም';

  @override
  String get inventoryLabelsShareText => 'የKoo የእቃ መለያዎች';

  @override
  String get inventorySearchHint => 'በስም ወይም በእቃ ኮድ ይፈልጉ';

  @override
  String get inventoryLowStock => 'ዝቅተኛ ክምችት';

  @override
  String get inventoryEmptyTitle => 'እስካሁን እቃ የለም';

  @override
  String get inventoryNothingFound => 'ምንም አልተገኘም';

  @override
  String get inventoryNothingFoundMessage => 'ሌላ ስም ወይም የእቃ ኮድ ይሞክሩ።';

  @override
  String get inventoryEmptyOwnerMessage => 'ክምችትዎን ለመከታተል እቃዎችዎን ያስገቡ።';

  @override
  String get inventoryEmptyStaffMessage => 'የሱቁ ባለቤት እስካሁን እቃ አላስገባም።';

  @override
  String get inventoryNeedCategory =>
      'መጀመሪያ በ«ተጨማሪ → ምድቦችን አስተዳድር» ውስጥ ምድብ ይጨምሩ';

  @override
  String inventorySkuLabel(String sku) {
    return 'የእቃ ኮድ $sku';
  }

  @override
  String get inventoryOnHand => 'ያለው ብዛት';

  @override
  String get inventorySellPrice => 'የመሸጫ ዋጋ';

  @override
  String get inventoryCost => 'የግዢ ዋጋ';

  @override
  String get inventoryReorderAt => 'የማዘዣ ደረጃ';

  @override
  String inventoryCategoryLine(String category) {
    return 'ምድብ · $category';
  }

  @override
  String get inventoryUncategorised => 'ምድብ የሌለው';

  @override
  String get inventoryRunningLow => 'ክምችቱ እያለቀ ነው። እንዲሞላ ለሱቁ ባለቤት ያሳውቁ።';

  @override
  String get inventoryInStock => 'በክምችት አለ።';

  @override
  String get inventoryEditProduct => 'እቃ አስተካክል';

  @override
  String get inventoryAdjustStock => 'ክምችት አስተካክል';

  @override
  String get inventoryViewHistory => 'የክምችት ታሪክ እይ';

  @override
  String get inventoryHistoryTitle => 'የክምችት ታሪክ';

  @override
  String inventoryHistorySubtitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count የቅርብ እንቅስቃሴዎች',
      one: '1 የቅርብ እንቅስቃሴ',
    );
    return '$name · $_temp0';
  }

  @override
  String get inventoryNoMovements => 'ምንም እንቅስቃሴ የለም';

  @override
  String get inventoryNoMovementsMessage => 'የክምችት እንቅስቃሴዎች እዚህ ይታያሉ።';

  @override
  String get inventoryReasonSale => 'ሽያጭ';

  @override
  String get inventoryReasonPurchase => 'የገባ ግዢ';

  @override
  String inventoryReasonVoid(String receipt) {
    return 'የተሰረዘ ሽያጭ $receipt';
  }

  @override
  String get inventoryMovementIn => 'የገባ ክምችት';

  @override
  String get inventoryMovementOut => 'የወጣ ክምችት';

  @override
  String get inventoryMovementAdjustment => 'ማስተካከያ';

  @override
  String get inventoryNoCategory => 'ምድብ የለም';

  @override
  String get inventoryBadgeLow => 'ዝቅተኛ';

  @override
  String get inventoryBadgeInStock => 'አለ';

  @override
  String get inventoryRequired => 'ያስፈልጋል';

  @override
  String get inventoryInvalidAmount => 'ትክክለኛ መጠን ያስገቡ';

  @override
  String get inventoryWholeNumber => 'ሙሉ ቁጥር ያስገቡ';

  @override
  String inventoryPhotoCameraError(String error) {
    return 'ካሜራውን መክፈት አልተቻለም፦ $error';
  }

  @override
  String inventoryPhotoGalleryError(String error) {
    return 'የፎቶ ማከማቻውን መክፈት አልተቻለም፦ $error';
  }

  @override
  String get inventoryPhotoOptional => 'ፎቶ (አማራጭ)';

  @override
  String get inventoryPhotoTake => 'ካሜራ';

  @override
  String get inventoryPhotoGallery => 'ጋለሪ';

  @override
  String get inventoryAddAProduct => 'እቃ ጨምር';

  @override
  String get inventoryProductName => 'የእቃ ስም';

  @override
  String get inventorySkuField => 'የእቃ ኮድ';

  @override
  String get inventoryCategory => 'ምድብ';

  @override
  String get inventoryCostPrice => 'የግዢ ዋጋ';

  @override
  String get inventorySellingPrice => 'የመሸጫ ዋጋ';

  @override
  String get inventoryLowStockAlert => 'ማሳሰቢያ የሚሰጥበት ብዛት';

  @override
  String get inventoryOpeningStock => 'የመነሻ ክምችት';

  @override
  String get inventorySaveChanges => 'ለውጦቹን አስቀምጥ';

  @override
  String get inventorySaveProduct => 'እቃውን አስቀምጥ';

  @override
  String get inventoryProductUpdated => 'እቃው ተስተካክሏል';

  @override
  String get inventoryProductAdded => 'እቃው ተጨምሯል';

  @override
  String inventoryPhotoNotSaved(String error) {
    return 'እቃው ተቀምጧል፣ ፎቶው ግን አልተቀመጠም፦ $error';
  }

  @override
  String inventoryAdjustSubtitle(String name, String quantity) {
    return '$name · ያለው $quantity';
  }

  @override
  String get inventoryAddStock => 'ክምችት ጨምር';

  @override
  String get inventoryQuantity => 'ብዛት';

  @override
  String get inventoryReason => 'ምክንያት';

  @override
  String get inventorySaveAdjustment => 'ማስተካከያውን አስቀምጥ';

  @override
  String get inventoryStockUpdated => 'ክምችቱ ተስተካክሏል';

  @override
  String get inventoryAllCategories => 'ሁሉም';

  @override
  String inventoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count እቃዎች',
      one: '1 እቃ',
    );
    return '$_temp0';
  }

  @override
  String get inventoryCategoryEmptyMessage => 'በዚህ ምድብ ውስጥ እስካሁን እቃ የለም።';

  @override
  String get inventoryPrintDialogTitle => 'የባርኮድ መለያዎችን አትም';

  @override
  String inventoryPrintDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መለያዎች በመዘጋጀት ላይ ናቸው። የመሸጫ ዋጋው አብሮ ይታተም?',
      one: '1 መለያ በመዘጋጀት ላይ ነው። የመሸጫ ዋጋው አብሮ ይታተም?',
    );
    return '$_temp0';
  }

  @override
  String get inventoryIncludePrice => 'የመሸጫ ዋጋውን አካትት';

  @override
  String get inventoryIncludePriceHint => 'ስሙን እና ባርኮዱን ብቻ ለማተም ያጥፉት';

  @override
  String get inventoryPrintAction => 'መለያዎችን አትም';

  @override
  String get inventoryPrintOneLabel => 'ባርኮድ አትም';

  @override
  String inventoryAddToRequested(String query) {
    return '«$query» ወደ ተጠየቁ እቃዎች ዝርዝር ጨምር';
  }

  @override
  String get inventoryRequestedTooltip => 'የደንበኛ ጥያቄዎች';

  @override
  String get legalTitle => 'ውልና ግላዊነት';

  @override
  String get legalTermsTab => 'የአጠቃቀም ውል';

  @override
  String get legalPrivacyTab => 'የግላዊነት ፖሊሲ';

  @override
  String get legalTileSubtitle => 'Koo እንዴት እንደሚሠራ እና መረጃዎን እንዴት እንደምንጠብቅ';

  @override
  String get authLegalNotice =>
      'መለያ በመፍጠር በKoo የአጠቃቀም ውል እና የግላዊነት ፖሊሲ ተስማምተዋል።';

  @override
  String get authLegalRead => 'ያንብቡ';

  @override
  String get lockLockedTitle => 'Koo ተቆልፏል';

  @override
  String get lockEnterPin => 'PINዎን ያስገቡ';

  @override
  String lockEnterPinFor(String account) {
    return 'የ$account PIN ያስገቡ';
  }

  @override
  String get lockWrongPin => 'የተሳሳተ PIN። እንደገና ይሞክሩ።';

  @override
  String lockTooManyTries(int seconds) {
    return 'ብዙ ጊዜ የተሳሳተ PIN ገብቷል። ከ$seconds ሰከንድ በኋላ እንደገና ይሞክሩ።';
  }

  @override
  String get lockForgotPinSignOut => 'PIN ረሱ? ውጣ';

  @override
  String get lockSignOutWarning => 'መውጣት PINን ያጠፋል። በመለያዎ የይለፍ ቃል እንደገና ይግቡ።';

  @override
  String get lockSignOut => 'ውጣ';

  @override
  String get lockAppLockTitle => 'የመተግበሪያ መቆለፊያ';

  @override
  String get lockRequirePin => 'Kooን ለመክፈት PIN ይጠየቅ';

  @override
  String lockPinOn(int length) {
    return 'ባለ $length አሃዝ PIN በርቷል';
  }

  @override
  String get lockOff => 'ጠፍቷል — ይህ ስልክ ያለው ማንኛውም ሰው Kooን መክፈት ይችላል';

  @override
  String get lockChangePin => 'PIN ቀይር';

  @override
  String get lockHelp =>
      'PIN የሚጠብቀው በዚህ ስልክ ላይ ያለውን Koo ብቻ ነው። Koo ሲከፈት እና ከ30 ሰከንድ በላይ ቆይተው ሲመለሱ ይቆለፋል።\n\nPINዎን ረሱ? በመቆለፊያ ገጹ ላይ \"PIN ረሱ? ውጣ\" የሚለውን ይምረጡና በመለያዎ የይለፍ ቃል እንደገና ይግቡ። መውጣት ሁልጊዜ PINን ያጠፋል።';

  @override
  String get lockAppLockOn => 'የመተግበሪያ መቆለፊያ በርቷል';

  @override
  String get lockAppLockOff => 'የመተግበሪያ መቆለፊያ ጠፍቷል';

  @override
  String get lockConfirmToTurnOff => 'የመተግበሪያ መቆለፊያን ለማጥፋት PINዎን ያስገቡ';

  @override
  String get lockEnterCurrentPin => 'የአሁኑን PINዎን ያስገቡ';

  @override
  String get lockPinChanged => 'PIN ተቀይሯል';

  @override
  String get lockPinsDidNotMatch => 'PINዎቹ አልተመሳሰሉም። PIN እንደገና ይምረጡ።';

  @override
  String get lockSetPinTitle => 'PIN አዘጋጅ';

  @override
  String lockChoosePin(int min, int max) {
    return 'ከ$min እስከ $max አሃዝ ያለው PIN ይምረጡ';
  }

  @override
  String get lockEnterSameAgain => 'ተመሳሳዩን PIN እንደገና ያስገቡ';

  @override
  String get lockConfirmPinTitle => 'PIN አረጋግጥ';

  @override
  String lockDigitsEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አሃዞች ገብተዋል',
      one: '1 አሃዝ ገብቷል',
    );
    return '$_temp0';
  }

  @override
  String get lockDeleteDigit => 'አሃዝ አጥፋ';

  @override
  String get moreStaffHeaderSubtitle => 'የሻጭ ሰራተኛ መግቢያ';

  @override
  String get moreSalesStaff => 'ሻጭ ሰራተኛ';

  @override
  String get moreHeaderSubtitle => 'ግዢ፣ ወጪ እና ቅንብሮች';

  @override
  String get moreShopOwner => 'የሱቅ ባለቤት';

  @override
  String get moreShopOperations => 'የሱቅ ስራዎች';

  @override
  String get moreReceivePurchase => 'ግዢ ተቀበል';

  @override
  String get moreReceivePurchaseSubtitle => 'የደረሱ እቃዎችን ወደ ክምችት ይጨምሩ';

  @override
  String get moreRecordExpense => 'ወጪ መዝግብ';

  @override
  String get moreRecordExpenseSubtitle => 'ኪራይ፣ ትራንስፖርት፣ መብራትና ውሃ እና ሌሎች';

  @override
  String get moreManageCategories => 'ምድቦችን አስተዳድር';

  @override
  String moreCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count የእቃ ምድቦች',
      one: '1 የእቃ ምድብ',
    );
    return '$_temp0';
  }

  @override
  String get moreStaffAccess => 'የሻጭ ሰራተኛ መግቢያ';

  @override
  String get moreStaffAccessSubtitle => 'ሽያጭ መመዝገብና ሪፖርት ማየት የሚችሉ ሰራተኞችን ይጨምሩ';

  @override
  String get moreStaffPerformance => 'የሰራተኞች አፈጻጸም';

  @override
  String get moreStaffPerformanceSubtitle =>
      'ሽያጭና ትርፍ በየሰው፣ ዛሬ፣ በዚህ ሳምንት እና በዚህ ወር';

  @override
  String get moreNoPurchasesMessage => 'የተቀበሉት ክምችት እዚህ ይታያል።';

  @override
  String get moreNoExpensesMessage => 'የተጣራ ትርፍን ለማወቅ የሱቁን የስራ ወጪዎች ይመዝግቡ።';

  @override
  String get moreExpenseGeneral => 'አጠቃላይ';

  @override
  String get moreAddProductsFirst => 'ክምችት ከመቀበልዎ በፊት እቃዎችን ይጨምሩ።';

  @override
  String get moreSupplierOptional => 'አቅራቢ (አማራጭ)';

  @override
  String get morePurchaseNotes => 'የግዢው መግለጫ (አማራጭ)';

  @override
  String get morePurchaseNotesHint => 'ስለዚህ ግዢ ወይም ስለደረሰው እቃ ዝርዝር ይጻፉ';

  @override
  String get moreDeliveredItems => 'የደረሱ እቃዎች';

  @override
  String get moreUnitCost => 'የአንዱ የግዢ ዋጋ';

  @override
  String get morePurchaseTotal => 'የግዢው ድምር';

  @override
  String get moreReceiveStock => 'ክምችት ተቀበል';

  @override
  String get moreEnterValidCost => 'ለተመረጠው እያንዳንዱ እቃ ትክክለኛ የግዢ ዋጋ ያስገቡ።';

  @override
  String get morePurchaseReceived => 'ግዢው ገብቷል፣ ክምችቱም ተዘምኗል';

  @override
  String get moreCategories => 'ምድቦች';

  @override
  String get moreNoCategories => 'ምድብ የለም';

  @override
  String get moreNoCategoriesMessage => 'እቃዎችዎን ለማደራጀት ምድብ ይፍጠሩ።';

  @override
  String get moreProductCategory => 'የእቃ ምድብ';

  @override
  String get moreDeleteCategoryTitle => 'ምድቡ ይጥፋ?';

  @override
  String moreDeleteCategoryMessage(String name) {
    return '$name ይጥፋ? ለእቃዎች የተሰጡ ምድቦች ሊጠፉ አይችሉም።';
  }

  @override
  String get moreCategoryDeleted => 'ምድቡ ጠፍቷል';

  @override
  String get moreAddSalesStaff => 'ሻጭ ሰራተኛ ጨምር';

  @override
  String get moreNoSalesStaff => 'እስካሁን ሻጭ ሰራተኛ የለም';

  @override
  String get moreNoSalesStaffMessage =>
      'ሽያጭ ለመመዝገብና የሽያጭ ሪፖርት ለማየት የሰራተኛ መግቢያ ይጨምሩ።';

  @override
  String get moreSalesAccess => 'የሽያጭ መግቢያ';

  @override
  String get moreFullNameOptional => 'ሙሉ ስም (አማራጭ)';

  @override
  String get morePhoneOrEmail => 'ስልክ ወይም ኢሜይል';

  @override
  String get morePhoneOrEmailHint => '0911 223 344 ወይም name@example.com';

  @override
  String get moreStaffSignInHelper => 'በዚህ ይገባሉ';

  @override
  String get moreStaffPassword => 'የሰራተኛው የይለፍ ቃል';

  @override
  String get morePasswordTooShort => 'ቢያንስ 10 ፊደላት ይጠቀሙ';

  @override
  String get moreCreateLogin => 'መግቢያ ፍጠር';

  @override
  String get moreStaffCreated => 'የሻጭ ሰራተኛ መግቢያ ተፈጥሯል';

  @override
  String get moreRemoveStaffTitle => 'ሻጭ ሰራተኛው ይወገድ?';

  @override
  String moreRemoveStaffMessage(String name) {
    return '$name ከሻጭ ሰራተኞች ይወገድ? ከዚህ በኋላ ይህን ሱቅ መጠቀም አይችሉም።';
  }

  @override
  String get moreThisPerson => 'ይህ ሰው';

  @override
  String get moreStaffRemoved => 'ሻጭ ሰራተኛው ተወግዷል';

  @override
  String get moreSignOut => 'ውጣ';

  @override
  String get moreTrialEnded => 'የነጻ ሙከራ ጊዜዎ አልቋል';

  @override
  String moreTrialDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ከነጻ ሙከራ ጊዜዎ $count ቀናት ቀርተዋል',
      one: 'ከነጻ ሙከራ ጊዜዎ 1 ቀን ቀርቷል',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptionActive => 'የደንበኝነት ክፍያዎ ንቁ ነው';

  @override
  String get moreSubscriptionEnded => 'የሙከራ ጊዜዎ ወይም የደንበኝነት ክፍያዎ አልቋል';

  @override
  String get moreSubscriptionUnavailable => 'የደንበኝነት ክፍያ መረጃ አይገኝም';

  @override
  String get moreShopPlan => 'የሱቅ ጥቅል';

  @override
  String get moreStatusTrial => 'የሙከራ ጊዜ';

  @override
  String get moreStatusActive => 'ንቁ';

  @override
  String get moreStatusExpired => 'ጊዜው አልፏል';

  @override
  String get moreYourShops => 'ሱቆችዎ';

  @override
  String get moreShopsSubtitleNone => 'ሱቅ ይቀይሩ ወይም አዲስ ይጨምሩ';

  @override
  String moreShopsSubtitle(String shop, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሱቆች',
      one: '1 ሱቅ',
    );
    return '$shop · $_temp0';
  }

  @override
  String get moreSignInDetails => 'የመግቢያ መረጃ';

  @override
  String get moreAddPhoneToo => 'ስልክ ቁጥርም ይጨምሩ';

  @override
  String get moreAddEmailToo => 'ኢሜይልም ይጨምሩ';

  @override
  String get moreAppLock => 'የመተግበሪያ መቆለፊያ';

  @override
  String get moreAppLockOn => 'PIN በርቷል · ከKoo ሲወጡ ይቆለፋል';

  @override
  String get moreAppLockOff => 'ጠፍቷል · በዚህ ስልክ Kooን ለመጠበቅ PIN ያስገቡ';

  @override
  String get moreRequired => 'ያስፈልጋል';

  @override
  String get moreAmountAboveZero => 'ከዜሮ በላይ የሆነ መጠን ያስገቡ';

  @override
  String get moreExpenseWhatFor => 'ለምን ነበር?';

  @override
  String get moreAmount => 'መጠን';

  @override
  String get moreCategoryOptional => 'ምድብ (አማራጭ)';

  @override
  String get moreExpenseCategoryHint => 'ኪራይ፣ ትራንስፖርት፣ መብራትና ውሃ';

  @override
  String get moreSaveExpense => 'ወጪውን አስቀምጥ';

  @override
  String get moreExpenseRecorded => 'ወጪው ተመዝግቧል';

  @override
  String get moreEditCategory => 'ምድብ አስተካክል';

  @override
  String get moreNewCategory => 'አዲስ ምድብ';

  @override
  String get moreCategoryName => 'የምድቡ ስም';

  @override
  String get moreDescriptionOptional => 'መግለጫ (አማራጭ)';

  @override
  String get moreSaveChanges => 'ለውጦቹን አስቀምጥ';

  @override
  String get moreSaveCategory => 'ምድቡን አስቀምጥ';

  @override
  String get moreCategoryUpdated => 'ምድቡ ተስተካክሏል';

  @override
  String get moreCategoryAdded => 'ምድቡ ተጨምሯል';

  @override
  String get moreCustomerRequests => 'የደንበኛ ጥያቄዎች';

  @override
  String moreCustomerRequestsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count እቃዎች እንዲገዙ ይጠብቃሉ',
      one: '1 እቃ እንዲገዛ ይጠብቃል',
      zero: 'ደንበኞች የጠየቁትን እቃ መዝግቡ',
    );
    return '$_temp0';
  }

  @override
  String get moreTransferProducts => 'እቃ ወደ ሌላ ሱቅ አዘዋውር';

  @override
  String get moreTransferProductsSubtitle => 'ክምችት ከዚህ ሱቅ ወደ ሌላ ሱቅ ይውሰዱ';

  @override
  String get morePurchaseRequestsTitle => 'የደንበኞች የተጠየቁ እቃዎች';

  @override
  String get morePurchaseRequestsHint => 'በዚህ ግዢ ውስጥ የተካተቱ የተጠየቁ እቃዎችን ይምረጡ';

  @override
  String get notificationView => 'ይመልከቱ';

  @override
  String get offlineBannerTitle => 'ከኢንተርኔት ውጪ ነዎት';

  @override
  String get offlineBannerBody =>
      'መሸጥ መቀጠል ይችላሉ። ሽያጮች በዚህ ስልክ ላይ ይቀመጣሉ፤ ኢንተርኔት ሲመለስ ይላካሉ።';

  @override
  String offlineLastUpdated(String time) {
    return 'መጨረሻ የተዘመነው $time';
  }

  @override
  String offlineWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሽያጮች ለመላክ እየጠበቁ ነው',
      one: '1 ሽያጭ ለመላክ እየጠበቀ ነው',
    );
    return '$_temp0';
  }

  @override
  String get offlineSyncing => 'ሽያጮች ወደ ሱቅዎ እየተላኩ ነው…';

  @override
  String offlineFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ከኢንተርኔት ውጪ የተደረጉ ሽያጮች ሊቀመጡ አልቻሉም',
      one: '1 ከኢንተርኔት ውጪ የተደረገ ሽያጭ ሊቀመጥ አልቻለም',
    );
    return '$_temp0';
  }

  @override
  String get offlineFailedHint => 'እንደገና ለመሞከር ወይም ለማስወገድ ሽያጭን ይክፈቱ።';

  @override
  String get offlineOpenSales => 'ሽያጭን ክፈት';

  @override
  String get offlineTryAgain => 'እንደገና ሞክር';

  @override
  String get offlineStillOffline => 'አሁንም ኢንተርኔት የለም። Koo በራሱ መሞከሩን ይቀጥላል።';

  @override
  String get offlineBackOnline => 'ኢንተርኔት ተመልሷል። ሁሉም ነገር ተዘምኗል።';

  @override
  String get offlineStillWaiting => 'ገና ኢንተርኔት የለም። ኢንተርኔት ሲመለስ ሽያጩ ይላካል።';

  @override
  String get offlineSaleLabel => 'ከኢንተርኔት ውጪ የተቀመጠ';

  @override
  String get offlineSavedSale => 'ኢንተርኔት የለም። ሽያጩ በዚህ ስልክ ላይ ተቀምጧል፤ በራሱ ይላካል።';

  @override
  String get offlinePendingChip => 'ለመላክ በመጠበቅ ላይ';

  @override
  String offlineSyncError(String reason) {
    return 'ሊቀመጥ አልቻለም፦ $reason';
  }

  @override
  String get offlineRemoveTitle => 'ይህን ሽያጭ ያስወግዱ?';

  @override
  String get offlineRemoveMessage => 'ወደ ሱቅዎ ፈጽሞ አልተቀመጠም። ዕቃዎቹ ወደ ክምችት ይመለሳሉ።';

  @override
  String get offlineRemoved => 'ሽያጩ ተወግዷል';

  @override
  String get offlineSyncDone => 'ሽያጩ ወደ ሱቅዎ ተቀምጧል';

  @override
  String get offlineSignOutTitle => 'አንዳንድ ሽያጮች ገና አልተላኩም';

  @override
  String offlineSignOutMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሽያጮች',
      one: '1 ሽያጭ',
    );
    return '$_temp0 አሁንም በዚህ ስልክ ላይ ናቸው። በሚቀጥለው ጊዜ በኢንተርኔት ወደዚህ መለያ ሲገቡ ይላካሉ።';
  }

  @override
  String get offlineSignOut => 'ውጣ';

  @override
  String get paymentAccountsTitle => 'የሚከፍሉበት ሂሳብ';

  @override
  String get paymentAccountsHint =>
      'የዕቅዱን ዋጋ ከእነዚህ ሂሳቦች ወደ አንዱ ይላኩ፤ ከዚያ በደረሰኝዎ ላይ ያለውን የግብይት ቁጥር ያስገቡ።';

  @override
  String get paymentCopy => 'ቁጥሩን ቅዳ';

  @override
  String paymentCopied(String name) {
    return 'የ$name ቁጥር ተቀድቷል';
  }

  @override
  String paymentSendTo(String amount) {
    return '$amount ወደዚህ ይላኩ፦';
  }

  @override
  String get paymentPaidWith => 'የከፈሉበት';

  @override
  String get paymentOther => 'ሌላ';

  @override
  String get adminPaymentAccountsSection => 'የክፍያ ሂሳቦች';

  @override
  String get adminPaymentAccountsHint => 'የሱቅ ባለቤቶች ለዕቅድ ሲከፍሉ የበሩትን ሂሳቦች ያያሉ።';

  @override
  String get adminAccountNotSet => 'ገና አልተዘጋጀም';

  @override
  String get adminAccountShown => 'ለባለቤቶች ይታያል';

  @override
  String get adminAccountHidden => 'ከባለቤቶች ተደብቋል';

  @override
  String adminAccountTitle(String name) {
    return 'የ$name ሂሳብ';
  }

  @override
  String get adminAccountNumberTelebirr => 'የቴሌብር ቁጥር ወይም የነጋዴ መለያ';

  @override
  String get adminAccountNumberCbe => 'የንግድ ባንክ (CBE) ሂሳብ ቁጥር';

  @override
  String get adminAccountName => 'የሂሳቡ ስም';

  @override
  String get adminAccountShow => 'ለሱቅ ባለቤቶች አሳይ';

  @override
  String get adminAccountNeedsDetails => 'መጀመሪያ የሂሳቡን ስም እና ቁጥር ያስገቡ።';

  @override
  String get adminSaveAccount => 'ሂሳቡን አስቀምጥ';

  @override
  String get adminAccountSaved => 'ሂሳቡ ተቀምጧል';

  @override
  String get moreViewPurchases => 'ግዢዎችን እይ';

  @override
  String get moreViewPurchasesSubtitle => 'የተቀበሉት እያንዳንዱ ግዢ በቀን';

  @override
  String get moreViewExpenses => 'ወጪዎችን እይ';

  @override
  String get moreViewExpensesSubtitle => 'የተመዘገበ እያንዳንዱ ወጪ በቀን';

  @override
  String get recordsToday => 'ዛሬ';

  @override
  String get recordsLast7Days => 'ያለፉት 7 ቀናት';

  @override
  String get recordsThisMonth => 'በዚህ ወር';

  @override
  String get recordsLastMonth => 'ያለፈው ወር';

  @override
  String get recordsPickDates => 'ቀን ምረጥ';

  @override
  String get purchasesTitle => 'ግዢዎች';

  @override
  String get expensesTitle => 'ወጪዎች';

  @override
  String get purchasesTotal => 'ጠቅላላ ግዢ';

  @override
  String get expensesTotal => 'ጠቅላላ ወጪ';

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ግዢዎች',
      one: '1 ግዢ',
      zero: 'ግዢ የለም',
    );
    return '$_temp0';
  }

  @override
  String expensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ወጪዎች',
      one: '1 ወጪ',
      zero: 'ወጪ የለም',
    );
    return '$_temp0';
  }

  @override
  String get purchasesEmpty => 'በዚህ ጊዜ ውስጥ ግዢ የለም';

  @override
  String get expensesEmpty => 'በዚህ ጊዜ ውስጥ ወጪ የለም';

  @override
  String get purchasesNoSupplier => 'አቅራቢ አልተጠቀሰም';

  @override
  String purchaseProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count እቃዎች',
      one: '1 እቃ',
    );
    return '$_temp0';
  }

  @override
  String recordsBy(String name) {
    return 'የመዘገበው፦ $name';
  }

  @override
  String get recordsVoided => 'ተሰርዟል';

  @override
  String get recordsVoidedNote => 'የተሰረዙ ግዢዎች በድምሩ አልተቆጠሩም።';

  @override
  String recordsLimitNote(int count) {
    return 'የቅርብ $count ብቻ ይታያሉ። ሁሉንም ለማየት አጠር ያለ ጊዜ ይምረጡ።';
  }

  @override
  String get expensesByCategory => 'በምድብ';

  @override
  String inventoryInShop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ሱቅ ውስጥ $count ቀን',
      one: 'ሱቅ ውስጥ 1 ቀን',
      zero: 'ዛሬ ገብቷል',
    );
    return '$_temp0';
  }

  @override
  String inventoryLastReceived(String date) {
    return 'ለመጨረሻ ጊዜ የገባው $date';
  }

  @override
  String inventoryAddedOn(String date) {
    return 'የተጨመረው $date፤ ከዚያ ወዲህ አልገባም';
  }

  @override
  String reportsOnlyYourSales(String range) {
    return 'እርስዎ የሸጡት ብቻ · $range';
  }

  @override
  String get reportsWeek => 'ሳምንት';

  @override
  String get reportsMonth => 'ወር';

  @override
  String get reportsYear => 'ዓመት';

  @override
  String get reportsCategory => 'ምድብ';

  @override
  String get reportsAllCategories => 'ሁሉም ምድቦች';

  @override
  String get reportsProduct => 'እቃ';

  @override
  String get reportsAllProducts => 'ሁሉም እቃዎች';

  @override
  String get reportsTotals => 'ድምር';

  @override
  String get reportsByProduct => 'በእቃ';

  @override
  String get reportsByCategory => 'በምድብ';

  @override
  String get reportsLoadError => 'ሪፖርቱን መጫን አልተቻለም';

  @override
  String get reportsProductBreakdown => 'ሽያጭ በእቃ';

  @override
  String reportsItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count እቃዎች',
      one: '1 እቃ',
    );
    return '$_temp0';
  }

  @override
  String get reportsCategoryBreakdown => 'ሽያጭ በምድብ';

  @override
  String reportsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ምድቦች',
      one: '1 ምድብ',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoSalesInPeriod => 'በዚህ ጊዜ ውስጥ ሽያጭ የለም';

  @override
  String get reportsProductsEmpty => 'ሽያጭ ሲጠናቀቅ እቃዎች እዚህ ይታያሉ።';

  @override
  String get reportsCategoriesEmpty => 'ሽያጭ ሲጠናቀቅ ምድቦች እዚህ ይታያሉ።';

  @override
  String get reportsWeekdaysShort => 'ሰኞ ማክሰ ረቡዕ ሐሙስ ዓርብ ቅዳሜ እሑድ';

  @override
  String get reportsSalesByStaff => 'ሽያጭ በሰራተኛ';

  @override
  String get reportsSalesByStaffSubtitle => 'ማን ምን እንደሸጠ እና ትርፉ';

  @override
  String get reportsChartTitleOwner => 'ሽያጭ እና የተጣራ ትርፍ';

  @override
  String get reportsChartTitle => 'ሽያጭ';

  @override
  String get reportsChartTapHint => 'ቁጥሮቹን ለማየት አንድ አምድ ይንኩ';

  @override
  String get reportsTotalSales => 'ጠቅላላ ሽያጭ';

  @override
  String get reportsNetProfit => 'የተጣራ ትርፍ';

  @override
  String get reportsSalesRevenue => 'የሽያጭ ገቢ';

  @override
  String get reportsUnitsSold => 'የተሸጠ ብዛት';

  @override
  String get reportsTransactions => 'ግብይቶች';

  @override
  String get reportsDiscounts => 'ቅናሾች';

  @override
  String get reportsCostOfGoods => 'የእቃዎቹ የግዢ ዋጋ';

  @override
  String get reportsGrossProfit => 'ጠቅላላ ትርፍ';

  @override
  String get reportsExpenses => 'ወጪዎች';

  @override
  String get reportsUncategorised => 'ምድብ የሌለው';

  @override
  String get reportsUnits => 'ብዛት';

  @override
  String get reportsRevenue => 'ገቢ';

  @override
  String get reportsCost => 'የግዢ ዋጋ';

  @override
  String get requestsTitle => 'የደንበኛ ጥያቄዎች';

  @override
  String get requestsSubtitle => 'ደንበኞች የጠየቋቸውና በክምችት ያልነበሩ እቃዎች';

  @override
  String get requestsFilterPending => 'በመጠባበቅ ላይ';

  @override
  String get requestsFilterPurchased => 'የተገዙ';

  @override
  String get requestsFilterAll => 'ሁሉም';

  @override
  String get requestsEmptyTitle => 'ምንም የተጠየቀ እቃ የለም';

  @override
  String get requestsEmptyMessage =>
      'ደንበኛ ያልተገኘ እቃ ሲጠይቅ፣ ባለቤቱ እንዲገዛው እዚህ ይጨምሩት።';

  @override
  String get requestsAddButton => 'ጥያቄ ጨምር';

  @override
  String get requestsDialogTitle => 'የተጠየቀ እቃ መዝግብ';

  @override
  String get requestsEditDialogTitle => 'የተጠየቀ እቃ አስተካክል';

  @override
  String get requestsNameLabel => 'የእቃው ስም';

  @override
  String get requestsNameHint => 'ምሳሌ፦ ባትሪ፣ የወይራ ዘይት';

  @override
  String get requestsNotesLabel => 'ማስታወሻ (አማራጭ)';

  @override
  String get requestsNotesHint => 'ብራንድ፣ መጠን ወይም የደንበኛ ዝርዝር';

  @override
  String get requestsSaved => 'ጥያቄው ተቀምጧል';

  @override
  String get requestsUpdated => 'ጥያቄው ተስተካክሏል';

  @override
  String get requestsDeleted => 'ጥያቄው ተወግዷል';

  @override
  String requestsAskedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ጊዜ ተጠይቋል',
      one: '1 ጊዜ ተጠይቋል',
    );
    return '$_temp0';
  }

  @override
  String requestsAskedBy(String person, String date) {
    return 'በ$person · $date';
  }

  @override
  String get requestsAskAgain => '+1 ተጠይቋል';

  @override
  String get requestsAskAgainDone => 'የጥያቄ ብዛቱ ተዘምኗል';

  @override
  String get requestsAddProduct => 'እንደ አዲስ እቃ ጨምር';

  @override
  String get requestsMarkPurchased => 'ተገዝቷል በል';

  @override
  String get requestsDismiss => 'አሰናብት';

  @override
  String get requestsReopen => 'ዳግም ክፈት';

  @override
  String get requestsStatusPending => 'በመጠባበቅ ላይ';

  @override
  String get requestsStatusPurchased => 'ተገዝቷል';

  @override
  String get requestsStatusDismissed => 'ተሰናብቷል';

  @override
  String requestsLinkedProduct(String name) {
    return 'እንደ $name ተጨምሯል';
  }

  @override
  String salesTodaySummary(int count, String total) {
    return 'ዛሬ $count · $total';
  }

  @override
  String get salesNewSale => 'አዲስ ሽያጭ';

  @override
  String get salesFilterAll => 'ሁሉም';

  @override
  String get salesFilterCompleted => 'የተጠናቀቀ';

  @override
  String get salesFilterVoided => 'የተሰረዘ';

  @override
  String get salesEmptyTitle => 'እስካሁን ሽያጭ የለም';

  @override
  String get salesEmptyMessage => 'ደንበኛ ለመክፈል ሲዘጋጅ «አዲስ ሽያጭ»ን ይንኩ።';

  @override
  String get salesStartSale => 'ሽያጭ ጀምር';

  @override
  String get salesNeedProducts => 'ሽያጭ ከመፍጠርዎ በፊት እቃዎችን ወደ ክምችት ይጨምሩ።';

  @override
  String get salesVoidTitle => 'ይህ ሽያጭ ይሰረዝ?';

  @override
  String salesVoidMessage(String receipt) {
    return '$receipt ከትርፍ ድምር ይወጣል፤ እቃዎቹም ወደ ክምችት ይመለሳሉ።';
  }

  @override
  String get salesKeepSale => 'ሽያጩን አቆይ';

  @override
  String get salesVoidSale => 'ሽያጭ ሰርዝ';

  @override
  String get salesVoidDone => 'ሽያጩ ተሰርዟል፤ እቃዎቹ ወደ ክምችት ተመልሰዋል';

  @override
  String salesDateSoldBy(String date, String seller) {
    return '$date · የሸጠው $seller';
  }

  @override
  String get salesDiscount => 'ቅናሽ';

  @override
  String get salesVoid => 'ሰርዝ';

  @override
  String get salesAllOutOfStock => 'ሁሉም እቃ አልቋል';

  @override
  String get salesReceiveStockFirst => 'ከመሸጥዎ በፊት ክምችት ይቀበሉ።';

  @override
  String get salesSearchProducts => 'እቃ ፈልግ';

  @override
  String get salesSearchHint => 'የእቃ ስም ወይም የእቃ ኮድ';

  @override
  String get salesClearSearch => 'ፍለጋውን አጽዳ';

  @override
  String get salesProductsInStock => 'በክምችት ያሉ እቃዎች';

  @override
  String get salesBestSellers => 'በብዛት የሚሸጡ';

  @override
  String get salesSearchPrompt => 'እቃ ለመጨመር በእቃ ስም ወይም በእቃ ኮድ ይፈልጉ።';

  @override
  String salesNoMatch(String query) {
    return 'ከ\"$query\" ጋር የሚመሳሰል በክምችት ያለ እቃ የለም።';
  }

  @override
  String salesProductLine(String sku, String price, String stock) {
    return '$sku · $price · $stock በክምችት';
  }

  @override
  String get salesPayment => 'ክፍያ';

  @override
  String get salesPaymentCash => 'ጥሬ ገንዘብ';

  @override
  String get salesPaymentCard => 'ካርድ';

  @override
  String get salesPaymentMobileMoney => 'የሞባይል ገንዘብ';

  @override
  String get salesPaymentCredit => 'ዱቤ';

  @override
  String get salesPaymentOther => 'ሌላ';

  @override
  String get salesSubtotal => 'ንዑስ ድምር';

  @override
  String get salesTotalDue => 'የሚከፈል ጠቅላላ';

  @override
  String get salesCompleteSale => 'ሽያጩን ጨርስ';

  @override
  String get salesCompleted => 'ሽያጩ ተጠናቋል';

  @override
  String get salesScanTooltip => 'ባርኮድ ቃኝ';

  @override
  String get salesScanTitle => 'እቃዎችን ቃኝ';

  @override
  String get salesScanHint =>
      'ካሜራውን ወደ እቃው ባርኮድ ያዙሩ። እያንዳንዱ ቅኝት አንድ ወደ ሽያጩ ይጨምራል።';

  @override
  String get salesScanDone => 'ጨርሻለሁ';

  @override
  String salesScanAdded(String name, int count) {
    return '$name ተጨምሯል · በዚህ ሽያጭ $count';
  }

  @override
  String salesScanNotFound(String code) {
    return '$code ኮድ ያለው እቃ አልተገኘም';
  }

  @override
  String salesScanOutOfStock(String name) {
    return '$name አልቋል';
  }

  @override
  String salesScanMaxInSale(String name, int count) {
    return 'ከ$name $count ብቻ ነው ያለው';
  }

  @override
  String get salesScanCameraError =>
      'ካሜራውን መክፈት አልተቻለም። በስልኩ ቅንብር ውስጥ ለKoo የካሜራ ፈቃድ ይስጡ።';

  @override
  String get salesNotFoundRecordRequest => 'እቃው አልተገኘም? ወደ ደንበኛ ጥያቄዎች ጨምር';

  @override
  String salesRequestAdded(String name) {
    return '«$name» ወደ ደንበኛ ጥያቄዎች ተጨምሯል';
  }

  @override
  String get shopsTitle => 'ሱቆችዎ';

  @override
  String get shopsAdd => 'ሱቅ ጨምር';

  @override
  String shopsOwnerSummary(int owned, int max) {
    return 'ከ$max ሱቆች ውስጥ $owned የእርስዎ ናቸው። እያንዳንዱ ሱቅ የራሱ ክምችት፣ ሰራተኞች እና የደንበኝነት ክፍያ አለው።';
  }

  @override
  String get shopsStaffSummary =>
      'የሚሰሩባቸው ሱቆች። ሱቅ መጨመር የሚችሉት የሱቅ ባለቤቶች ብቻ ናቸው።';

  @override
  String get shopsNoneFound => 'ምንም ሱቅ አልተገኘም';

  @override
  String get shopsPullToRefresh => 'ለማደስ ወደ ታች ይጎትቱ።';

  @override
  String shopsSwitchedTo(String name) {
    return 'ወደ $name ተቀይሯል';
  }

  @override
  String shopsLimitReached(int max) {
    return 'እስከ $max ሱቆች ብቻ ሊኖርዎት ይችላል።';
  }

  @override
  String get shopsAddDialogTitle => 'ሱቅ ጨምር';

  @override
  String get shopsNameLabel => 'የሱቅ ስም';

  @override
  String get shopsNameEmpty => 'የሱቅ ስም ያስገቡ';

  @override
  String shopsNameTooLong(int max) {
    return 'ከ$max ፊደላት አይብለጥ';
  }

  @override
  String get shopsNewShopNote =>
      'አዲስ ሱቅ ክምችት ወይም ሽያጭ ከመመዝገቡ በፊት የደንበኝነት ክፍያ ያስፈልገዋል። ሱቁን እንደፈጠሩ ወዲያው ጥቅል መምረጥ ይችላሉ።';

  @override
  String get shopsCreate => 'ሱቅ ፍጠር';

  @override
  String shopsCreated(String name) {
    return '$name ተፈጥሯል። መጠቀም ለመጀመር ጥቅል ይምረጡ።';
  }

  @override
  String get shopsRoleOwner => 'ባለቤት';

  @override
  String get shopsRoleSales => 'ሻጭ ሰራተኛ';

  @override
  String get shopsPlanTrial => 'የነጻ ሙከራ ጊዜ';

  @override
  String get shopsPlanActive => 'ንቁ ጥቅል';

  @override
  String get shopsPlanOverdue => 'ክፍያው ዘግይቷል';

  @override
  String get shopsPlanCanceled => 'ተሰርዟል';

  @override
  String get shopsPlanUnknown => 'ጥቅሉ አይታወቅም';

  @override
  String get shopsCurrent => 'የአሁኑ';

  @override
  String get staffPerfTitle => 'የሰራተኞች አፈጻጸም';

  @override
  String get staffPerfToday => 'ዛሬ';

  @override
  String get staffPerfThisWeek => 'በዚህ ሳምንት';

  @override
  String get staffPerfThisMonth => 'በዚህ ወር';

  @override
  String get staffPerfMonths =>
      'ጃንዋሪ ፌብሩዋሪ ማርች ኤፕሪል ሜይ ጁን ጁላይ ኦገስት ሴፕቴምበር ኦክቶበር ኖቬምበር ዲሴምበር';

  @override
  String staffPerfRangeToday(String date) {
    return 'ዛሬ፣ $date';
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
  String get staffPerfCouldNotLoad => 'መጫን አልተቻለም';

  @override
  String staffPerfErrorPullDown(String error) {
    return '$error\nእንደገና ለመሞከር ወደ ታች ይጎትቱ።';
  }

  @override
  String get staffPerfSales => 'ሽያጭ';

  @override
  String get staffPerfProfit => 'ትርፍ';

  @override
  String staffPerfSaleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሽያጮች',
      one: '1 ሽያጭ',
    );
    return '$_temp0';
  }

  @override
  String get staffPerfAfterCosts => 'የእቃው የግዢ ዋጋ ከተቀነሰ በኋላ';

  @override
  String get staffPerfByPerson => 'በሰው';

  @override
  String get staffPerfNoSalesToday => 'ዛሬ እስካሁን ሽያጭ የለም።';

  @override
  String get staffPerfNoSalesWeek => 'በዚህ ሳምንት እስካሁን ሽያጭ የለም።';

  @override
  String get staffPerfNoSalesMonth => 'በዚህ ወር እስካሁን ሽያጭ የለም።';

  @override
  String get staffPerfAddStaffHint =>
      'እዚህ ለማወዳደር ሻጭ ሰራተኞችን በ«ተጨማሪ → የሻጭ ሰራተኛ መግቢያ» ውስጥ ይጨምሩ።';

  @override
  String get staffPerfYou => 'እርስዎ';

  @override
  String get staffPerfLeftShop => 'ሱቁን ለቀዋል';

  @override
  String get staffPerfOwner => 'ባለቤት';

  @override
  String staffPerfPersonProfit(String amount) {
    return 'ትርፍ $amount';
  }

  @override
  String staffPerfShareOfSales(int percent) {
    return 'ከሁሉም ሽያጭ $percent በመቶ';
  }

  @override
  String get subscriptionTitle => 'የደንበኝነት ክፍያ';

  @override
  String get subscriptionYourShop => 'ሱቅዎ';

  @override
  String get subscriptionChoosePlan => 'ጥቅል ይምረጡ';

  @override
  String get subscriptionPlansConfiguring => 'ጥቅሎች እየተዘጋጁ ነው';

  @override
  String get subscriptionPlansConfiguringMessage =>
      'የመድረኩ አስተዳዳሪ ዋጋዎችን እና የክፍያ መመሪያዎችን እዚህ ያወጣል።';

  @override
  String get subscriptionPaymentRequests => 'የክፍያ ጥያቄዎች';

  @override
  String get subscriptionNoRequests => 'እስካሁን የክፍያ ጥያቄ የለም።';

  @override
  String get subscriptionSafetyNote =>
      'የከፋዩን ስም፣ ባንኩን ወይም የሞባይል ገንዘብ አገልግሎቱን እና የግብይት ቁጥሩን ብቻ ያስገቡ። PIN፣ የይለፍ ቃል፣ የካርድ ቁጥር ወይም የባንክ መግቢያ በፍጹም አያስገቡ።';

  @override
  String get subscriptionTrialEnded => 'የነጻ ሙከራ ጊዜው አልቋል';

  @override
  String subscriptionTrialDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ከነጻ ሙከራ ጊዜዎ $days ቀናት ቀርተዋል',
      one: 'ከነጻ ሙከራ ጊዜዎ 1 ቀን ቀርቷል',
    );
    return '$_temp0';
  }

  @override
  String subscriptionPaidThrough(String date) {
    return 'እስከ $date ተከፍሏል';
  }

  @override
  String get subscriptionStatusTrialing => 'የነጻ ሙከራ ጊዜ';

  @override
  String get subscriptionStatusActive => 'ንቁ';

  @override
  String get subscriptionStatusExpired => 'ጊዜው አልፏል';

  @override
  String get subscriptionStatusPastDue => 'ክፍያው ዘግይቷል';

  @override
  String get subscriptionStatusCanceled => 'ተሰርዟል';

  @override
  String get subscriptionCurrentPlan => 'የአሁኑ ጥቅል';

  @override
  String subscriptionPlanMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months ወራት',
      one: '1 ወር',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionAwaitingReview => 'ጥያቄው እየተገመገመ ነው';

  @override
  String get subscriptionIHavePaid => 'ከፍያለሁ';

  @override
  String subscriptionRequestTitle(String months, String amount) {
    return 'የ$months ወር ጥቅል · $amount';
  }

  @override
  String get subscriptionRequestPending => 'በመጠባበቅ ላይ';

  @override
  String get subscriptionRequestApproved => 'ጸድቋል';

  @override
  String get subscriptionRequestRejected => 'ውድቅ ተደርጓል';

  @override
  String subscriptionTransaction(String number) {
    return 'የግብይት ቁጥር፦ $number';
  }

  @override
  String subscriptionNote(String note) {
    return 'ማስታወሻ፦ $note';
  }

  @override
  String get subscriptionRequestSent => 'የክፍያ ጥያቄው ለግምገማ ተልኳል';

  @override
  String get subscriptionSubmitPayment => 'ክፍያ አስገባ';

  @override
  String subscriptionPlanTotal(String amount) {
    return 'የጥቅሉ ጠቅላላ ዋጋ፦ $amount';
  }

  @override
  String get subscriptionPayerName => 'የከፋዩ ስም';

  @override
  String get subscriptionPaymentChannel => 'የክፍያ መንገድ';

  @override
  String get subscriptionChannelBank => 'የባንክ ዝውውር';

  @override
  String get subscriptionChannelMobileMoney => 'የሞባይል ገንዘብ';

  @override
  String get subscriptionChannelOther => 'ሌላ';

  @override
  String get subscriptionProviderName => 'የባንኩ ወይም የአገልግሎት ሰጪው ስም';

  @override
  String get subscriptionTransactionNumber => 'የግብይት ቁጥር / ማጣቀሻ';

  @override
  String get subscriptionNoSecrets => 'የባንክ የይለፍ ቃል፣ PIN ወይም የካርድ መረጃ አያስገቡ።';

  @override
  String get subscriptionSendForReview => 'ለግምገማ ላክ';

  @override
  String get subscriptionRequired => 'ያስፈልጋል';

  @override
  String get summaryTile => 'የንግድ ማጠቃለያ';

  @override
  String get summaryTileSubtitle => 'የወር ወይም የዓመት ሽያጭ፣ ወጪና ትርፍ';

  @override
  String get summarySales => 'ሽያጭ';

  @override
  String summarySalesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሽያጮች',
      one: '1 ሽያጭ',
      zero: 'ሽያጭ የለም',
    );
    return '$_temp0';
  }

  @override
  String get summaryCostOfGoods => 'የሸጧቸው እቃዎች የግዢ ዋጋ';

  @override
  String get summaryProfit => 'ትርፍ';

  @override
  String get summaryStockBought => 'የገዙት ክምችት';

  @override
  String get summaryStockBoughtNote =>
      'ለአዲስ ክምችት የወጣ ገንዘብ። ክምችቱ እስኪሸጥ ድረስ ከትርፍ አይቀነስም።';

  @override
  String get summaryStockBoughtTooMany =>
      'ከ500 በላይ ግዢዎች። ትክክለኛ ድምር ለማግኘት አንድ ወር ይምረጡ።';

  @override
  String get summaryEstimateNote => 'ለራስዎ መዝገብ የሚሆን ግምት ነው። የታክስ ሪፖርት አይደለም።';

  @override
  String get summaryShare => 'ማጠቃለያውን አጋራ';

  @override
  String summaryShareTitle(String period) {
    return 'የKoo ማጠቃለያ፣ $period';
  }

  @override
  String summaryTaxLine(String rate) {
    return 'በሽያጭ ላይ ታክስ ($rate%)';
  }

  @override
  String get summaryTaxTitle => 'ታክስ';

  @override
  String get summaryTaxSetup => 'ታክስ ያዘጋጁ';

  @override
  String get summaryTaxChange => 'ታክስ ይለውጡ';

  @override
  String get summaryTaxSwitch => 'የታክሴን ግምት አሳይ';

  @override
  String get summaryTaxRate => 'የታክስ መጠን (%)';

  @override
  String get summaryTaxHelp =>
      'መጠኑን ከታክስ ቢሮዎ ይጠይቁ። Koo ከሽያጭ ድምርዎ ላይ በመቶኛ ያሰላዋል።';

  @override
  String get summaryTaxInvalid => 'ከ0 በላይ እስከ 100 ያለ መጠን ያስገቡ።';

  @override
  String summaryTaxLineProfit(String rate) {
    return 'በትርፍ ላይ ታክስ ($rate%)';
  }

  @override
  String get summaryTaxBaseQuestion => 'ታክሴ በመቶኛ የሚሰላው ከ';

  @override
  String get summaryTaxHelpProfit =>
      'መጠኑን ከታክስ ቢሮዎ ይጠይቁ። Koo ከትርፍዎ ላይ በመቶኛ ያሰላዋል፤ ኪሳራ እንደ ዜሮ ይቆጠራል። የትርፍ ታክስ ብዙውን ጊዜ ለአንድ ዓመት ሙሉ ይሰላል፣ ስለዚህ የዓመቱን እይታ ይመልከቱ።';

  @override
  String get transfersTitle => 'የክምችት ዝውውሮች';

  @override
  String get transfersNew => 'አዲስ ዝውውር';

  @override
  String get transfersNeedTwoShops => 'እቃ ከማዘዋወርዎ በፊት በ«ሱቆችዎ» ውስጥ ሌላ ሱቅ ይፍጠሩ።';

  @override
  String get transfersEmptyTitle => 'እስካሁን ምንም ዝውውር የለም';

  @override
  String get transfersEmptyMessage => 'ክምችቱን ለማመጣጠን በሱቆችዎ መካከል እቃዎችን ያዘዋውሩ።';

  @override
  String transfersSentTo(String shop) {
    return 'ወደ $shop ተልኳል';
  }

  @override
  String transfersReceivedFrom(String shop) {
    return 'ከ $shop መጥቷል';
  }

  @override
  String transfersBy(String person, String date) {
    return 'በ$person · $date';
  }

  @override
  String get transfersFromShop => 'ከዚህ ሱቅ';

  @override
  String get transfersToShop => 'የሚሄድበት ሱቅ';

  @override
  String get transfersSelectShop => 'የሚሄድበትን ሱቅ ይምረጡ';

  @override
  String get transfersNotesLabel => 'የዝውውር ማስታወሻ (አማራጭ)';

  @override
  String get transfersNotesHint => 'ምክንያት ወይም የማስረከቢያ ማስታወሻ';

  @override
  String get transfersSelectProducts => 'የሚዘዋወሩ እቃዎች';

  @override
  String get transfersSearchHint => 'በክምችት ያሉ እቃዎችን ይፈልጉ';

  @override
  String get transfersNoStock => 'ለማዘዋወር በክምችት ያለ እቃ የለም።';

  @override
  String transfersAvailable(int count) {
    return '$count አለ';
  }

  @override
  String transfersSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count እቃዎችን አዘዋውር',
      one: '1 እቃ አዘዋውር',
    );
    return '$_temp0';
  }

  @override
  String get transfersDone => 'እቃዎቹ ተዘዋውረዋል';

  @override
  String get welcomeSkip => 'ዝለል';

  @override
  String get welcomeStart => 'ጀምር';

  @override
  String welcomePageOf(int current, int total) {
    return 'ገጽ $current ከ$total';
  }

  @override
  String get welcomeAboutTile => 'Koo እንዴት ይሰራል';

  @override
  String get welcomeAboutSubtitle => 'Koo የሚሰራውን በአጭሩ ይመልከቱ';

  @override
  String get welcomeIntroTitle => 'እንኳን ወደ Koo በደህና መጡ';

  @override
  String get welcomeIntroBody =>
      'ሱቅዎን ከስልክዎ ያስተዳድሩ፦ ክምችት፣ ሽያጭ እና ትርፍ በአንድ ቀላል መተግበሪያ።';

  @override
  String get welcomeIntroPoint1 => 'ለትንሽም ለሚያድግም ሱቅ ይሆናል';

  @override
  String get welcomeIntroPoint2 => 'በነጻ የሙከራ ጊዜ ይጀምሩ';

  @override
  String get welcomeIntroPoint3 => 'በአማርኛ፣ በአፋን ኦሮሞ እና በእንግሊዝኛ';

  @override
  String get welcomeStockTitle => 'ክምችትዎን ሁልጊዜ ይወቁ';

  @override
  String get welcomeStockBody => 'ያለዎትን፣ ሊያልቅ የተቃረበውን እና ቀጥሎ የሚገዙትን ይመልከቱ።';

  @override
  String get welcomeStockPoint1 => 'ክምችት ሲያንስ ማሳሰቢያ';

  @override
  String get welcomeStockPoint2 => 'የእቃ ፎቶ እና የእቃ ኮድ';

  @override
  String get welcomeStockPoint3 => 'የገባ ግዢን ወደ ክምችት ይጨምሩ';

  @override
  String get welcomeSellTitle => 'በሰከንዶች ይሽጡ';

  @override
  String get welcomeSellBody =>
      'እቃን በስም ወይም በኮድ ያግኙ፤ በብዛት የሚሸጡት ቀድመው ይታያሉ። እያንዳንዱ ሽያጭ ክምችቱን ያስተካክላል።';

  @override
  String get welcomeSellPoint1 => 'በብዛት የሚሸጡ እቃዎች ከላይ';

  @override
  String get welcomeSellPoint2 => 'ለእያንዳንዱ ሽያጭ ደረሰኝ';

  @override
  String get welcomeSellPoint3 => 'ስህተት ሲፈጠር ሽያጩን ይሰርዙ';

  @override
  String get welcomeProfitTitle => 'እውነተኛ ትርፍዎን ይመልከቱ';

  @override
  String get welcomeProfitBody =>
      'ዛሬ፣ በዚህ ሳምንት ወይም በዚህ ወር፦ ሽያጭ፣ የግዢ ዋጋ፣ ወጪ እና በእርግጥ ያገኙት ትርፍ።';

  @override
  String get welcomeProfitPoint1 => 'ከግዢ ዋጋና ከወጪ በኋላ ያለ ትርፍ';

  @override
  String get welcomeProfitPoint2 => 'በብዛት የተሸጡ እቃዎችዎ';

  @override
  String get welcomeProfitPoint3 => 'የእያንዳንዱ ሰራተኛ ሽያጭ';

  @override
  String get welcomeTeamTitle => 'ቡድንዎ፣ ደህንነቱ ተጠብቆ';

  @override
  String get welcomeTeamBody =>
      'ለእያንዳንዱ ሻጭ የራሱን መግቢያ ይስጡ። ሻጮች ይሸጣሉ፣ የራሳቸውን ሽያጭም ያያሉ፤ እርስዎ ሁሉንም ያያሉ።';

  @override
  String get welcomeTeamPoint1 => 'ሻጭ ሰራተኞች ክምችትና ዋጋ መቀየር አይችሉም';

  @override
  String get welcomeTeamPoint2 => 'ከአንድ በላይ ሱቅ ያስተዳድሩ';

  @override
  String get welcomeTeamPoint3 => 'የPIN መቆለፊያ Kooን ከሌሎች ይጠብቃል';
}
