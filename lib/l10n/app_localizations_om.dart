// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get deleteAccountTile => 'Herrega haqi';

  @override
  String get deleteAccountTileSubtitle => 'Herregaa fi suuqota keessan cufaa';

  @override
  String get deleteAccountIntro =>
      'Herrega keessan haquun herrega sanaa fi suuqota isin qabdan hunda cufa.';

  @override
  String get deleteAccountPointSignOut =>
      'Isinii fi hojjettoonni gurgurtaa keessan hundi ni ba\'u; suuqota kana sana booda banuu hin dandeessan.';

  @override
  String get deleteAccountPointKept =>
      'Galmeewwan keessan cufamanii olkaa\'amu malee hin haqaman; yoo nu quunnamtan Koon herrega deebisee banuu danda\'a.';

  @override
  String get deleteAccountPointRefund =>
      'Maallaqni duraan kaffaltii tajaajilaatiif kaffaltan hin deebi\'u.';

  @override
  String get deleteAccountPointContact =>
      'Lakkoofsi bilbilaa fi imeeliin keessan herrega haaraaf bilisa ta\'u.';

  @override
  String get deleteAccountShops => 'Suuqota cufaman';

  @override
  String get deleteAccountDownloadHint =>
      'Jalqaba garagalcha barbaadduu? Gurgurtaa fi bittaa keessan faayilii Excel tiin buufadhaa.';

  @override
  String deleteAccountUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Gurgurtaan interneetii malee galmaa\'an $count ammallee hin ergamne.',
      one: 'Gurgurtaan interneetii malee galmaa\'e 1 ammallee hin ergamne.',
    );
    return '$_temp0 Osoo herrega keessan hin haqin dura interneetii walqunnamsiisaatii akka ergaman eegaa.';
  }

  @override
  String get deleteAccountConfirm =>
      'Herregni fi suuqonni koo akka cufaman hubadheera.';

  @override
  String get deleteAccountConfirmNeeded => 'Mirkaneessuuf saanduqa filadhaa';

  @override
  String get deleteAccountPasswordHelper =>
      'Herrega keessan haquuf barbaachisa';

  @override
  String get deleteAccountButton => 'Herrega koo haqi';

  @override
  String get deleteAccountDialogTitle => 'Herrega keessan haqxuu?';

  @override
  String get deleteAccountDialogMessage =>
      'Amma ni baatu. Kana deebisuuf Koo quunnamaa.';

  @override
  String get deleteAccountDialogConfirm => 'Haqi';

  @override
  String get deleteAccountDone => 'Herregni keessan haqameera.';

  @override
  String get adminTitle => 'Ilaalcha kaffaltii tajaajilaa';

  @override
  String get adminSubtitle => 'Karoorota fi kaffaltii harkaan mirkanaa\'u';

  @override
  String get adminSignOut => 'Ba\'i';

  @override
  String get adminPlansSection => 'Gatii karooraa fi qajeelfama kaffaltii';

  @override
  String get adminPendingSection => 'Gaaffii kaffaltii eegaa jiran';

  @override
  String get adminNoPending => 'Gaaffiin kaffaltii ilaalamuu eegu hin jiru.';

  @override
  String get adminPriceNotSet => 'Hin murtoofne';

  @override
  String adminPlanLine(int months, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Ji\'a $months · $price',
      one: 'Ji\'a 1 · $price',
    );
    return '$_temp0';
  }

  @override
  String get adminPlanAvailable => 'Maamiltootaaf ni argama';

  @override
  String get adminPlanHidden =>
      'Hanga qophaa\'ee hojii irra oolutti dhokateera';

  @override
  String get adminEditPlan => 'Karoora gulaali';

  @override
  String adminRequestTitle(String shop, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$shop · Ji\'a $months',
      one: '$shop · Ji\'a 1',
    );
    return '$_temp0';
  }

  @override
  String get adminChannelBank => 'Dabarsa baankii';

  @override
  String get adminChannelMobileMoney => 'Maallaqa moobaayilaa';

  @override
  String get adminChannelOther => 'Kan biraa';

  @override
  String adminProviderAndTransaction(String provider, String number) {
    return 'Baankii/dhiyeessaa: $provider · Lakkoofsa daldalaa: $number';
  }

  @override
  String adminOwner(String name) {
    return 'Abbaa suuqii: $name';
  }

  @override
  String get adminReject => 'Didi';

  @override
  String get adminApprove => 'Mirkaneessi';

  @override
  String get adminApproveTitle => 'Kaffaltii mirkaneessuu?';

  @override
  String get adminRejectTitle => 'Kaffaltii diduu?';

  @override
  String get adminReviewNote => 'Yaadannoo ilaalchaa (dirqama miti)';

  @override
  String get adminApprovePlan => 'Karoora mirkaneessi';

  @override
  String get adminRejectRequest => 'Gaaffii didi';

  @override
  String get adminPlanActivated => 'Karoorri hojii irra oole';

  @override
  String get adminRequestRejected => 'Gaaffiin kaffaltii didameera';

  @override
  String adminConfigureTitle(String months) {
    return 'Karoora ji\'a $months qopheessi';
  }

  @override
  String get adminPrice => 'Gatii';

  @override
  String get adminCurrencyCode => 'Koodii maallaqaa';

  @override
  String get adminPaymentInstructions => 'Qajeelfama kaffaltii';

  @override
  String get adminMakeAvailable => 'Maamiltootaaf dhiyeessi';

  @override
  String get adminSavePlan => 'Karoora olkaa\'i';

  @override
  String get authTitleSignIn => 'Baga nagaan dhuftan';

  @override
  String get authTitleRegister => 'Suuqii keessan qopheessaa';

  @override
  String get authSubtitleSignIn =>
      'Waan suuqii keessan keessatti ta\'aa jiru ilaaluuf seenaa.';

  @override
  String get authSubtitleRegister =>
      'Jalqabuuf herrega abbaa suuqii keessanii uumaa.';

  @override
  String get authNameLabel => 'Maqaa keessan';

  @override
  String get authNameEmpty => 'Maqaa keessan galchaa';

  @override
  String get authShopNameLabel => 'Maqaa suuqii';

  @override
  String get authIdentifierLabel => 'Bilbila ykn imeelii';

  @override
  String get authIdentifierHint => '0911 223 344 ykn name@example.com';

  @override
  String get authIdentifierHelperRegister => 'Isa kaan booda dabaluu dandeessu';

  @override
  String get authPasswordLabel => 'Jecha icciitii';

  @override
  String get authPasswordTooShort => 'Yoo xiqqaate qubee 10 fayyadamaa';

  @override
  String get authForgotPassword => 'Jecha icciitii keessan irraanfattanii?';

  @override
  String get authCreateAccountButton => 'Herrega suuqii uumi';

  @override
  String get authSignInButton => 'Seeni';

  @override
  String get authSwitchToSignIn => 'Herrega qabduu? Seeni';

  @override
  String get authSwitchToRegister => 'Yeroo jalqabaatii? Herrega suuqii uumi';

  @override
  String get authFreeTrialNote =>
      'Suuqiin keessan yeroo yaalii bilisaatiin jalqaba.';

  @override
  String get signupTelegramTitle => 'Galmee Telegram keessatti xumuri';

  @override
  String get signupTelegramBody =>
      'Botii Koo banaa Start tuqi. Akkasumaan herregni kee ammuma uumama. Linkiin daqiiqaa 30 hojjeta.';

  @override
  String get signupOpenTelegram => 'Telegram bani';

  @override
  String get signupCheckButton => 'Start tuqe';

  @override
  String get signupWaiting =>
      'Herregni kee hanga ammaatti hin qophaane. Botii Koo keessatti Start tuqi, booda kanaan deebi\'ii tuqi.';

  @override
  String get signupBackToForm => 'Gara foormii deebi\'i';

  @override
  String get appTitle => 'Koo';

  @override
  String get save => 'Olkaa\'i';

  @override
  String get cancel => 'Dhiisi';

  @override
  String get delete => 'Haqi';

  @override
  String get remove => 'Balleessi';

  @override
  String get add => 'Dabali';

  @override
  String get edit => 'Gulaali';

  @override
  String get done => 'Xumurame';

  @override
  String get close => 'Cufi';

  @override
  String get back => 'Duubatti';

  @override
  String get next => 'Itti aanu';

  @override
  String get confirm => 'Mirkaneessi';

  @override
  String get search => 'Barbaadi';

  @override
  String get retry => 'Irra deebi\'ii yaali';

  @override
  String get loading => 'Fe\'aa jira…';

  @override
  String get optional => 'Dirqama miti';

  @override
  String get saved => 'Olkaa\'ameera';

  @override
  String get unknown => 'Hin beekamu';

  @override
  String get showPassword => 'Jecha icciitii agarsiisi';

  @override
  String get hidePassword => 'Jecha icciitii dhoksi';

  @override
  String get tabOverview => 'Walii galaa';

  @override
  String get tabStock => 'Kuusaa';

  @override
  String get tabSales => 'Gurgurtaa';

  @override
  String get tabReports => 'Gabaasa';

  @override
  String get tabMore => 'Dabalata';

  @override
  String get tabMySales => 'Gurgurtaa koo';

  @override
  String get tabAccount => 'Herrega';

  @override
  String get shopBarActive => 'Suuqii ammaa';

  @override
  String get shopBarLoading => 'Suuqiin fe\'amaa jira…';

  @override
  String get shopBarNoPlan => 'Karoorri hojii irra jiru hin jiru';

  @override
  String get shopBarSwitch => 'Jijjiiri';

  @override
  String get shopBarShops => 'Suuqiiwwan';

  @override
  String get monthsShort => 'Ama Gur Bit Eeb Caa Wax Ado Hag Ful Onk Sad Mud';

  @override
  String get saleFallback => 'Gurgurtaa';

  @override
  String get itemFallback => 'Meeshaa';

  @override
  String get errorNetwork =>
      'Sarvarii qaqqabuu hin dandeenye. Walqunnamtii interneetii keessan ilaalaatii irra deebi\'aa yaalaa.';

  @override
  String get errorTimeout =>
      'Gaaffiin yeroon isaa darbeera. Maaloo irra deebi\'aa yaalaa.';

  @override
  String get errorBadResponse =>
      'Sarvariin deebii Koo dubbisuu hin dandeenye erge.';

  @override
  String errorRequestFailed(int status) {
    return 'Rakkoon uumameera (dogoggora $status). Maaloo irra deebi\'aa yaalaa.';
  }

  @override
  String get identifierEmpty =>
      'Lakkoofsa bilbilaa ykn imeelii keessan galchaa';

  @override
  String get identifierBadEmail => 'Imeelii sirrii galchaa';

  @override
  String get identifierBadPhone =>
      'Lakkoofsa bilbilaa sirrii galchaa, fakkeenyaaf 0911 223 344';

  @override
  String get language => 'Afaan';

  @override
  String get languageFollowPhone => 'Akkuma bilbilaa';

  @override
  String get languageSubtitle =>
      'Afaan Koo bilbila kana irratti fayyadamu filadhaa';

  @override
  String get contactTitle => 'Odeeffannoo seensaa';

  @override
  String get contactIntro =>
      'Isa kamiinuu seenuu dandeessu. Koodiin haaromsaa SMS dhaan bilbila keessanitti ykn imeeliin ergama.';

  @override
  String get contactPhoneLabel => 'Lakkoofsa bilbilaa';

  @override
  String get contactKeepOne =>
      'Lakkoofsa bilbilaa ykn imeelii tokko qabaachuu qabdu';

  @override
  String get contactEmailLabel => 'Imeelii';

  @override
  String get contactCurrentPasswordLabel => 'Jecha icciitii ammaa';

  @override
  String get contactCurrentPasswordHelper =>
      'Akkaataa itti seentan jijjiiruuf barbaachisa';

  @override
  String get contactCurrentPasswordEmpty =>
      'Jecha icciitii keessan ammaa galchaa';

  @override
  String get contactSaved => 'Odeeffannoon seensaa olkaa\'ameera';

  @override
  String get dashboardSubtitle => 'Suuqii keessan gabaabinaan';

  @override
  String get dashboardSignOut => 'Ba\'i';

  @override
  String get dashboardTodaysSales => 'Gurgurtaa har\'aa';

  @override
  String get dashboardTodayBadge => 'HAR\'A';

  @override
  String get dashboardGrossProfit => 'Bu\'aa waliigalaa';

  @override
  String get dashboardNetProfit => 'Bu\'aa qulqulluu';

  @override
  String get dashboardQuickActions => 'Hojiiwwan saffisaa';

  @override
  String get dashboardNewSale => 'Gurgurtaa haaraa';

  @override
  String get dashboardAddProduct => 'Meeshaa dabali';

  @override
  String get dashboardReceiveStock => 'Kuusaa fudhadhu';

  @override
  String get dashboardStockSnapshot => 'Haala kuusaa';

  @override
  String get dashboardViewAll => 'Hunda ilaali';

  @override
  String get dashboardUnitsInStock => 'Baay\'ina kuusaa keessa jiru';

  @override
  String get dashboardStockCostValue => 'Gatii bittaa kuusaa';

  @override
  String get dashboardAtReorderLevel => 'Irra deebi\'anii bitamuu qaban';

  @override
  String get dashboardRecentSales => 'Gurgurtaa dhiyoo';

  @override
  String get dashboardNoSales => 'Ammaaf gurgurtaan hin jiru';

  @override
  String get dashboardNoSalesMessage =>
      'Gurgurtaan keessan xumurame asitti mul\'ata.';

  @override
  String get dashboardVoided => 'Haqameera';

  @override
  String get exportTile => 'Gurgurtaa fi bittaa buufadhu';

  @override
  String get exportTileSubtitle => 'Faayilii Excel hanga ji\'a tokkoo';

  @override
  String get exportTitle => 'Gara Excel tti buufadhu';

  @override
  String get exportIntro =>
      'Yeroo hanga ji\'a tokkoo (guyyaa 31) filadhaa. Faayiliin cuunfaa, gurgurtaa hunda gurguraa isaa waliin, meeshaa gurgurame hunda fi bittaa hunda qaba.';

  @override
  String get exportFrom => 'Irraa';

  @override
  String get exportTo => 'Hanga';

  @override
  String get exportThisMonth => 'Ji\'a kana';

  @override
  String get exportLastMonth => 'Ji\'a darbe';

  @override
  String get exportLast7Days => 'Guyyoota 7 darban';

  @override
  String exportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guyyoota $count',
      one: 'Guyyaa 1',
    );
    return '$_temp0';
  }

  @override
  String get exportTooLong =>
      'Yeroo ji\'a tokko (guyyaa 31) ykn isaa gadi filadhaa.';

  @override
  String get exportButton => 'Excel buufadhu';

  @override
  String exportShareText(String from, String to) {
    return 'Gurgurtaa fi bittaa Koo, $from – $to';
  }

  @override
  String get exportOfflineNote =>
      'Interneetii barbaachisa. Gurgurtaan interneetii malee galmaa\'e erga ergamee booda mul\'ata.';

  @override
  String get forgotTitle => 'Jecha icciitii haaromsi';

  @override
  String get forgotHeading => 'Jecha icciitii keessan irraanfattanii?';

  @override
  String get forgotIntro =>
      'Lakkoofsa bilbilaa ykn imeelii ittiin seentan galchaa. Koodii lakkoofsa 6 qabu SMS ykn imeeliin isiniif ergina.';

  @override
  String get forgotSendCode => 'Koodii ergi';

  @override
  String get forgotCodeSentFallback =>
      'Koodii lakkoofsa 6 qabuuf ergaa keessan ilaalaa.';

  @override
  String get forgotPasswordChanged => 'Jechi icciitii jijjiirameera';

  @override
  String get forgotCheckPhone => 'Bilbila keessan ilaalaa';

  @override
  String get forgotCheckEmail => 'Imeelii keessan ilaalaa';

  @override
  String forgotEnterCodeFor(String identifier) {
    return 'Koodii gara $identifier ergine galchaatii jecha icciitii haaraa filadhaa.';
  }

  @override
  String get forgotCodeLabel => 'Koodii lakkoofsa 6';

  @override
  String get forgotCodeInvalid => 'Lakkoofsota 6 isiniif ergine galchaa';

  @override
  String get forgotNewPasswordLabel => 'Jecha icciitii haaraa';

  @override
  String get forgotNewPasswordHelper => 'Yoo xiqqaate qubee 10';

  @override
  String get forgotPasswordTooLong => 'Yoo baay\'ate qubee 128 fayyadamaa';

  @override
  String get forgotSetNewPassword => 'Jecha icciitii haaraa olkaa\'i';

  @override
  String forgotResendIn(int seconds) {
    return 'Sekondii $seconds booda koodii haaraa ergi';
  }

  @override
  String get forgotResend => 'Koodii haaraa ergi';

  @override
  String get forgotChangePhone => 'Bilbila jijjiiri';

  @override
  String get forgotChangeEmail => 'Imeelii jijjiiri';

  @override
  String get inventoryTitleOwner => 'Kuusaa meeshaa';

  @override
  String inventorySummary(int products, int low) {
    String _temp0 = intl.Intl.pluralLogic(
      products,
      locale: localeName,
      other: 'Meeshaalee $products',
      one: 'Meeshaa 1',
    );
    return '$_temp0 · $low xiyyeeffannaa barbaadu';
  }

  @override
  String get inventoryAddProduct => 'Meeshaa dabali';

  @override
  String get inventoryPrintLabels => 'Mallattoo meeshaa maxxansi';

  @override
  String get inventoryLabelsShareText => 'Mallattoo meeshaa Koo';

  @override
  String get inventorySearchHint => 'Maqaa ykn koodii meeshaatiin barbaadaa';

  @override
  String get inventoryLowStock => 'Kuusaan gadi bu\'e';

  @override
  String get inventoryEmptyTitle => 'Ammaaf meeshaan hin jiru';

  @override
  String get inventoryNothingFound => 'Homtuu hin argamne';

  @override
  String get inventoryNothingFoundMessage =>
      'Maqaa ykn koodii meeshaa biraa yaalaa.';

  @override
  String get inventoryEmptyOwnerMessage =>
      'Kuusaa keessan hordofuuf meeshaalee keessan galchaa.';

  @override
  String get inventoryEmptyStaffMessage =>
      'Abbaan suuqii ammaaf meeshaa hin galchine.';

  @override
  String get inventoryNeedCategory =>
      'Jalqaba Dabalata → Gosoota qindeessi keessatti gosa dabalaa';

  @override
  String inventorySkuLabel(String sku) {
    return 'Koodii meeshaa $sku';
  }

  @override
  String get inventoryOnHand => 'Kuusaa jiru';

  @override
  String get inventorySellPrice => 'Gatii gurgurtaa';

  @override
  String get inventoryCost => 'Gatii bittaa';

  @override
  String get inventoryReorderAt => 'Daangaa bittaa';

  @override
  String inventoryCategoryLine(String category) {
    return 'Gosa · $category';
  }

  @override
  String get inventoryUncategorised => 'Gosa hin qabne';

  @override
  String get inventoryRunningLow =>
      'Kuusaan dhumaa jira. Akka guutamuuf abbaa suuqii beeksisaa.';

  @override
  String get inventoryInStock => 'Kuusaa keessa jira.';

  @override
  String get inventoryEditProduct => 'Meeshaa gulaali';

  @override
  String get inventoryAdjustStock => 'Kuusaa sirreessi';

  @override
  String get inventoryViewHistory => 'Seenaa kuusaa ilaali';

  @override
  String get inventoryHistoryTitle => 'Seenaa kuusaa';

  @override
  String inventoryHistorySubtitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sochiiwwan dhiyoo $count',
      one: 'Sochii dhiyoo 1',
    );
    return '$name · $_temp0';
  }

  @override
  String get inventoryNoMovements => 'Sochiin hin jiru';

  @override
  String get inventoryNoMovementsMessage => 'Sochiin kuusaa asitti mul\'ata.';

  @override
  String get inventoryReasonSale => 'Gurgurtaa';

  @override
  String get inventoryReasonPurchase => 'Bittaan fudhatame';

  @override
  String inventoryReasonVoid(String receipt) {
    return 'Gurgurtaa haqame $receipt';
  }

  @override
  String get inventoryMovementIn => 'Kuusaa gale';

  @override
  String get inventoryMovementOut => 'Kuusaa ba\'e';

  @override
  String get inventoryMovementAdjustment => 'Sirreeffama';

  @override
  String get inventoryNoCategory => 'Gosa hin qabu';

  @override
  String get inventoryBadgeLow => 'GADI BU\'E';

  @override
  String get inventoryBadgeInStock => 'NI JIRA';

  @override
  String get inventoryRequired => 'Barbaachisaa dha';

  @override
  String get inventoryInvalidAmount => 'Hanga sirrii galchaa';

  @override
  String get inventoryWholeNumber => 'Lakkoofsa guutuu galchaa';

  @override
  String inventoryPhotoCameraError(String error) {
    return 'Kaameraa banuu hin dandeenye: $error';
  }

  @override
  String inventoryPhotoGalleryError(String error) {
    return 'Suuraalee banuu hin dandeenye: $error';
  }

  @override
  String get inventoryPhotoOptional => 'Suuraa (dirqama miti)';

  @override
  String get inventoryPhotoTake => 'Kaameraa';

  @override
  String get inventoryPhotoGallery => 'Gaalarii';

  @override
  String get inventoryAddAProduct => 'Meeshaa dabali';

  @override
  String get inventoryProductName => 'Maqaa meeshaa';

  @override
  String get inventorySkuField => 'Koodii meeshaa';

  @override
  String get inventoryCategory => 'Gosa';

  @override
  String get inventoryCostPrice => 'Gatii bittaa';

  @override
  String get inventorySellingPrice => 'Gatii gurgurtaa';

  @override
  String get inventoryLowStockAlert => 'Baay\'ina akeekkachiisni itti kennamu';

  @override
  String get inventoryOpeningStock => 'Kuusaa jalqabaa';

  @override
  String get inventorySaveChanges => 'Jijjiirama olkaa\'i';

  @override
  String get inventorySaveProduct => 'Meeshaa olkaa\'i';

  @override
  String get inventoryProductUpdated => 'Meeshaan gulaalameera';

  @override
  String get inventoryProductAdded => 'Meeshaan dabalameera';

  @override
  String inventoryPhotoNotSaved(String error) {
    return 'Meeshaan olkaa\'ameera, suuraan garuu hin olkaa\'amne: $error';
  }

  @override
  String inventoryAdjustSubtitle(String name, String quantity) {
    return '$name · $quantity jira';
  }

  @override
  String get inventoryAddStock => 'Kuusaa dabali';

  @override
  String get inventoryQuantity => 'Baay\'ina';

  @override
  String get inventoryReason => 'Sababa';

  @override
  String get inventorySaveAdjustment => 'Sirreeffama olkaa\'i';

  @override
  String get inventoryStockUpdated => 'Kuusaan haaromeera';

  @override
  String get inventoryAllCategories => 'Hunda';

  @override
  String inventoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meeshaalee $count',
      one: 'Meeshaa 1',
    );
    return '$_temp0';
  }

  @override
  String get inventoryCategoryEmptyMessage =>
      'Gosa kana keessa ammaaf meeshaan hin jiru.';

  @override
  String get inventoryPrintDialogTitle => 'Mallattoo baarkoodii maxxansi';

  @override
  String inventoryPrintDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mallattoon $count qophaa\'aa jira. Gatiin gurgurtaa irratti haa maxxanfamuu?',
      one:
          'Mallattoon 1 qophaa\'aa jira. Gatiin gurgurtaa irratti haa maxxanfamuu?',
    );
    return '$_temp0';
  }

  @override
  String get inventoryIncludePrice => 'Gatii gurgurtaa dabali';

  @override
  String get inventoryIncludePriceHint =>
      'Maqaa fi baarkoodii qofa maxxansuuf cufi';

  @override
  String get inventoryPrintAction => 'Mallattoo maxxansi';

  @override
  String get inventoryPrintOneLabel => 'Baarkoodii maxxansi';

  @override
  String inventoryAddToRequested(String query) {
    return '\"$query\" gara tarree gaaffii maamiltootaatti dabali';
  }

  @override
  String get inventoryRequestedTooltip => 'Gaaffii maamiltootaa';

  @override
  String get legalTitle => 'Haala fi iccitii';

  @override
  String get legalTermsTab => 'Haala itti fayyadamaa';

  @override
  String get legalPrivacyTab => 'Imaammata iccitii';

  @override
  String get legalTileSubtitle =>
      'Koon akkamitti akka hojjetu fi odeeffannoo keessan akkamitti akka eegnu';

  @override
  String get authLegalNotice =>
      'Herrega uumuun, Haala Itti Fayyadamaa fi Imaammata Iccitii Koo irratti walii galtu.';

  @override
  String get authLegalRead => 'Dubbisaa';

  @override
  String get lockLockedTitle => 'Koo cufameera';

  @override
  String get lockEnterPin => 'PIN keessan galchaa';

  @override
  String lockEnterPinFor(String account) {
    return 'PIN $account galchaa';
  }

  @override
  String get lockWrongPin => 'PIN dogoggoraa. Irra deebi\'aa yaalaa.';

  @override
  String lockTooManyTries(int seconds) {
    return 'PIN dogoggoraa baay\'ee galchitaniittu. Sekondii $seconds booda irra deebi\'aa yaalaa.';
  }

  @override
  String get lockForgotPinSignOut => 'PIN irraanfattanii? Ba\'i';

  @override
  String get lockSignOutWarning =>
      'Ba\'uun PIN ni haqa. Jecha icciitii herrega keessaniitiin irra deebi\'aa seenaa.';

  @override
  String get lockSignOut => 'Ba\'i';

  @override
  String get lockAppLockTitle => 'Cufaa appii';

  @override
  String get lockRequirePin => 'Koo banuuf PIN haa barbaachisu';

  @override
  String lockPinOn(int length) {
    return 'PIN lakkoofsa $length hojii irra jira';
  }

  @override
  String get lockOff =>
      'Dhaabbateera — namni bilbila kana qabu kamiyyuu Koo banuu danda\'a';

  @override
  String get lockChangePin => 'PIN jijjiiri';

  @override
  String get lockHelp =>
      'PIN-ichi Koo bilbila kana irra jiru qofa eega. Koo yeroo banamuu fi yeroo sekondii 30 caalaa turtanii deebitan ni cufama.\n\nPIN keessan irraanfattanii? Fuula cufaa irratti \"PIN irraanfattanii? Ba\'i\" filadhaatii jecha icciitii herrega keessaniitiin irra deebi\'aa seenaa. Ba\'uun yeroo hunda PIN ni haqa.';

  @override
  String get lockAppLockOn => 'Cufaan appii hojii irra jira';

  @override
  String get lockAppLockOff => 'Cufaan appii dhaabbateera';

  @override
  String get lockConfirmToTurnOff => 'Cufaa appii dhaabuuf PIN keessan galchaa';

  @override
  String get lockEnterCurrentPin => 'PIN keessan ammaa galchaa';

  @override
  String get lockPinChanged => 'PIN jijjiirameera';

  @override
  String get lockPinsDidNotMatch =>
      'PIN-oonni wal hin simne. Irra deebi\'aa PIN filadhaa.';

  @override
  String get lockSetPinTitle => 'PIN qopheessi';

  @override
  String lockChoosePin(int min, int max) {
    return 'PIN lakkoofsa $min hanga $max qabu filadhaa';
  }

  @override
  String get lockEnterSameAgain => 'PIN sana irra deebi\'aa galchaa';

  @override
  String get lockConfirmPinTitle => 'PIN mirkaneessi';

  @override
  String lockDigitsEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lakkoofsonni $count galaniiru',
      one: 'Lakkoofsi 1 galeera',
    );
    return '$_temp0';
  }

  @override
  String get lockDeleteDigit => 'Lakkoofsa haqi';

  @override
  String get moreStaffHeaderSubtitle => 'Seensa hojjetaa gurgurtaa';

  @override
  String get moreSalesStaff => 'Hojjetaa gurgurtaa';

  @override
  String get moreHeaderSubtitle => 'Bittaa, baasii fi qindaa\'ina';

  @override
  String get moreShopOwner => 'Abbaa suuqii';

  @override
  String get moreShopOperations => 'Hojii suuqii';

  @override
  String get moreReceivePurchase => 'Bittaa fudhadhu';

  @override
  String get moreReceivePurchaseSubtitle =>
      'Meeshaalee dhufan kuusaatti dabalaa';

  @override
  String get moreRecordExpense => 'Baasii galmeessi';

  @override
  String get moreRecordExpenseSubtitle =>
      'Kiraa, geejjiba, ibsaa fi bishaan, kkf';

  @override
  String get moreManageCategories => 'Gosoota qindeessi';

  @override
  String moreCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gosa meeshaa $count',
      one: 'Gosa meeshaa 1',
    );
    return '$_temp0';
  }

  @override
  String get moreStaffAccess => 'Seensa hojjetaa gurgurtaa';

  @override
  String get moreStaffAccessSubtitle =>
      'Hojjettoota gurgurtaa galmeessuu fi gabaasa ilaaluu danda\'an dabalaa';

  @override
  String get moreStaffPerformance => 'Raawwii hojjettootaa';

  @override
  String get moreStaffPerformanceSubtitle =>
      'Gurgurtaa fi bu\'aa nama namaan, har\'aa hanga ji\'a kanaatti';

  @override
  String get moreNoPurchasesMessage => 'Kuusaan fudhatame asitti mul\'ata.';

  @override
  String get moreNoExpensesMessage =>
      'Bu\'aa qulqulluu beekuuf baasii hojii suuqii galmeessaa.';

  @override
  String get moreExpenseGeneral => 'Waliigalaa';

  @override
  String get moreAddProductsFirst =>
      'Kuusaa fudhachuu dura meeshaalee dabalaa.';

  @override
  String get moreSupplierOptional => 'Dhiyeessaa (dirqama miti)';

  @override
  String get morePurchaseNotes => 'Ibsa bittaa (dirqama miti)';

  @override
  String get morePurchaseNotesHint =>
      'Waa\'ee bittaa ykn meeshaa dhufe kanaa bal\'inaan barreessaa';

  @override
  String get moreDeliveredItems => 'Meeshaalee dhufan';

  @override
  String get moreUnitCost => 'Gatii bittaa tokkoo';

  @override
  String get morePurchaseTotal => 'Waliigala bittaa';

  @override
  String get moreReceiveStock => 'Kuusaa fudhadhu';

  @override
  String get moreEnterValidCost =>
      'Meeshaa filatame hundaaf gatii bittaa sirrii galchaa.';

  @override
  String get morePurchaseReceived =>
      'Bittaan fudhatameera, kuusaanis haaromfameera';

  @override
  String get moreCategories => 'Gosoota';

  @override
  String get moreNoCategories => 'Gosni hin jiru';

  @override
  String get moreNoCategoriesMessage =>
      'Meeshaalee keessan qindeessuuf gosa uumaa.';

  @override
  String get moreProductCategory => 'Gosa meeshaa';

  @override
  String get moreDeleteCategoryTitle => 'Gosni kun haqamu?';

  @override
  String moreDeleteCategoryMessage(String name) {
    return '$name haqamu? Gosoonni meeshaaleef kennaman haqamuu hin danda\'an.';
  }

  @override
  String get moreCategoryDeleted => 'Gosni haqameera';

  @override
  String get moreAddSalesStaff => 'Hojjetaa gurgurtaa dabali';

  @override
  String get moreNoSalesStaff => 'Ammaaf hojjetaan gurgurtaa hin jiru';

  @override
  String get moreNoSalesStaffMessage =>
      'Gurgurtaa galmeessuu fi gabaasa gurgurtaa ilaaluuf seensa hojjetaa dabalaa.';

  @override
  String get moreSalesAccess => 'Seensa gurgurtaa';

  @override
  String get moreFullNameOptional => 'Maqaa guutuu (dirqama miti)';

  @override
  String get morePhoneOrEmail => 'Bilbila ykn imeelii';

  @override
  String get morePhoneOrEmailHint => '0911 223 344 ykn name@example.com';

  @override
  String get moreStaffSignInHelper => 'Kanaan seenu';

  @override
  String get moreStaffPassword => 'Jecha icciitii hojjetaaf';

  @override
  String get morePasswordTooShort => 'Yoo xiqqaate qubee 10 fayyadamaa';

  @override
  String get moreCreateLogin => 'Seensa uumi';

  @override
  String get moreStaffCreated => 'Seensi hojjetaa gurgurtaa uumameera';

  @override
  String get moreRemoveStaffTitle => 'Hojjetaan gurgurtaa kun balleeffamu?';

  @override
  String moreRemoveStaffMessage(String name) {
    return '$name hojjettoota gurgurtaa keessaa balleeffamu? Kana booda suuqii kana seenuu hin danda\'u.';
  }

  @override
  String get moreThisPerson => 'nama kana';

  @override
  String get moreStaffRemoved => 'Hojjetaan gurgurtaa balleeffameera';

  @override
  String get moreSignOut => 'Ba\'i';

  @override
  String get moreTrialEnded => 'Yeroon yaalii bilisaa keessan dhumeera';

  @override
  String moreTrialDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yeroo yaalii bilisaa keessan keessaa guyyaan $count hafeera',
      one: 'Yeroo yaalii bilisaa keessan keessaa guyyaan 1 hafeera',
    );
    return '$_temp0';
  }

  @override
  String get moreSubscriptionActive =>
      'Kaffaltiin tajaajilaa keessan hojii irra jira';

  @override
  String get moreSubscriptionEnded =>
      'Yeroon yaalii ykn kaffaltiin tajaajilaa keessan dhumeera';

  @override
  String get moreSubscriptionUnavailable =>
      'Odeeffannoon kaffaltii tajaajilaa hin argamu';

  @override
  String get moreShopPlan => 'Karoora suuqii';

  @override
  String get moreStatusTrial => 'Yeroo yaalii';

  @override
  String get moreStatusActive => 'Hojii irra jira';

  @override
  String get moreStatusExpired => 'Yeroon darbeera';

  @override
  String get moreYourShops => 'Suuqiiwwan keessan';

  @override
  String get moreShopsSubtitleNone => 'Suuqii jijjiiraa ykn haaraa dabalaa';

  @override
  String moreShopsSubtitle(String shop, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suuqii $count',
      one: 'Suuqii 1',
    );
    return '$shop · $_temp0';
  }

  @override
  String get moreSignInDetails => 'Odeeffannoo seensaa';

  @override
  String get moreAddPhoneToo => 'Lakkoofsa bilbilaas dabalaa';

  @override
  String get moreAddEmailToo => 'Imeelii illee dabalaa';

  @override
  String get moreAppLock => 'Cufaa appii';

  @override
  String get moreAppLockOn =>
      'PIN hojii irra jira · yeroo Koo keessaa baatan ni cufama';

  @override
  String get moreAppLockOff =>
      'Dhaabbateera · Koo bilbila kana irratti eeguuf PIN dabalaa';

  @override
  String get moreRequired => 'Barbaachisaa dha';

  @override
  String get moreAmountAboveZero => 'Hanga zeeroo ol galchaa';

  @override
  String get moreExpenseWhatFor => 'Maaliif ture?';

  @override
  String get moreAmount => 'Hanga';

  @override
  String get moreCategoryOptional => 'Gosa (dirqama miti)';

  @override
  String get moreExpenseCategoryHint => 'Kiraa, geejjiba, ibsaa fi bishaan';

  @override
  String get moreSaveExpense => 'Baasii olkaa\'i';

  @override
  String get moreExpenseRecorded => 'Baasiin galmeeffameera';

  @override
  String get moreEditCategory => 'Gosa gulaali';

  @override
  String get moreNewCategory => 'Gosa haaraa';

  @override
  String get moreCategoryName => 'Maqaa gosaa';

  @override
  String get moreDescriptionOptional => 'Ibsa (dirqama miti)';

  @override
  String get moreSaveChanges => 'Jijjiirama olkaa\'i';

  @override
  String get moreSaveCategory => 'Gosa olkaa\'i';

  @override
  String get moreCategoryUpdated => 'Gosni haaromfameera';

  @override
  String get moreCategoryAdded => 'Gosni dabalameera';

  @override
  String get moreCustomerRequests => 'Gaaffii maamiltootaa';

  @override
  String moreCustomerRequestsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meeshaaleen $count bitamuu eegaa jiru',
      one: 'Meeshaan 1 bitamuu eegaa jira',
      zero: 'Meeshaalee maamiltoonni gaafatan galmeessaa',
    );
    return '$_temp0';
  }

  @override
  String get moreTransferProducts => 'Meeshaa gara suuqii biraatti dabarsi';

  @override
  String get moreTransferProductsSubtitle =>
      'Kuusaa suuqii kana irraa gara suuqii biraatti geessaa';

  @override
  String get morePurchaseRequestsTitle => 'Gaaffii maamiltootaa ilaalamu';

  @override
  String get morePurchaseRequestsHint =>
      'Meeshaalee gaafataman bittaa kana keessatti hammataman filadhaa';

  @override
  String get notificationView => 'Ilaali';

  @override
  String get offlineBannerTitle => 'Interneetii hin qabdan';

  @override
  String get offlineBannerBody =>
      'Gurguruu itti fufuu dandeessu. Gurgurtaan bilbila kana irratti olkaa\'amee yeroo interneetiin deebi\'u ergama.';

  @override
  String offlineLastUpdated(String time) {
    return 'Yeroo dhumaaf kan haaromfame $time';
  }

  @override
  String offlineWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gurgurtaa $count erguuf eegaa jira',
      one: 'Gurgurtaa 1 erguuf eegaa jira',
    );
    return '$_temp0';
  }

  @override
  String get offlineSyncing =>
      'Gurgurtaan gara suuqii keessaniitti ergamaa jira…';

  @override
  String offlineFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gurgurtaa interneetii malee $count olkaa\'uun hin danda\'amne',
      one: 'Gurgurtaa interneetii malee 1 olkaa\'uun hin danda\'amne',
    );
    return '$_temp0';
  }

  @override
  String get offlineFailedHint =>
      'Irra deebi\'anii yaaluuf ykn haquuf Gurgurtaa banaa.';

  @override
  String get offlineOpenSales => 'Gurgurtaa bani';

  @override
  String get offlineTryAgain => 'Irra deebi\'ii yaali';

  @override
  String get offlineStillOffline =>
      'Ammallee interneetiin hin jiru. Koo ofumaan yaaluu itti fufa.';

  @override
  String get offlineBackOnline =>
      'Interneetiin deebi\'eera. Wanti hundi haaromfameera.';

  @override
  String get offlineStillWaiting =>
      'Ammallee interneetiin hin jiru. Yeroo interneetiin deebi\'u gurgurtaan ni ergama.';

  @override
  String get offlineSaleLabel => 'Interneetii malee olkaa\'ame';

  @override
  String get offlineSavedSale =>
      'Interneetiin hin jiru. Gurgurtaan bilbila kana irratti olkaa\'ameera, ofumaan ni ergama.';

  @override
  String get offlinePendingChip => 'Erguuf eegaa jira';

  @override
  String offlineSyncError(String reason) {
    return 'Olkaa\'uun hin danda\'amne: $reason';
  }

  @override
  String get offlineRemoveTitle => 'Gurgurtaa kana haqxuu?';

  @override
  String get offlineRemoveMessage =>
      'Gara suuqii keessaniitti gonkumaa hin olkaa\'amne. Meeshaaleen isaa gara kuusaatti deebi\'u.';

  @override
  String get offlineRemoved => 'Gurgurtaan haqameera';

  @override
  String get offlineSyncDone =>
      'Gurgurtaan gara suuqii keessaniitti olkaa\'ameera';

  @override
  String get offlineSignOutTitle =>
      'Gurgurtaaleen tokko tokko ammallee hin ergamne';

  @override
  String offlineSignOutMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gurgurtaaleen $count',
      one: 'Gurgurtaan 1',
    );
    return '$_temp0 ammallee bilbila kana irra jiru. Yeroo itti aanu interneetiin herrega kanaan seentan ni ergamu.';
  }

  @override
  String get offlineSignOut => 'Ba\'i';

  @override
  String get paymentAccountsTitle => 'Herrega itti kaffaltan';

  @override
  String get paymentAccountsHint =>
      'Gatii karooraa herrega kana keessaa tokkotti ergaa, achiis lakkoofsa daldalaa nagahee keessan irraa galchaa.';

  @override
  String get paymentCopy => 'Lakkoofsa garagalchi';

  @override
  String paymentCopied(String name) {
    return 'Lakkoofsi $name garagalfameera';
  }

  @override
  String paymentSendTo(String amount) {
    return '$amount asitti ergaa:';
  }

  @override
  String get paymentPaidWith => 'Kan ittiin kaffaltan';

  @override
  String get paymentOther => 'Kan biraa';

  @override
  String get adminPaymentAccountsSection => 'Herrega kaffaltii';

  @override
  String get adminPaymentAccountsHint =>
      'Abbootiin suuqii yeroo karoora kaffalan herrega banaa ta\'e ni argu.';

  @override
  String get adminAccountNotSet => 'Ammallee hin qophoofne';

  @override
  String get adminAccountShown => 'Abbootiif ni mul\'ata';

  @override
  String get adminAccountHidden => 'Abbootii jalaa dhokateera';

  @override
  String adminAccountTitle(String name) {
    return 'Herrega $name';
  }

  @override
  String get adminAccountNumberTelebirr => 'Lakkoofsa Telebirr ykn ID daldalaa';

  @override
  String get adminAccountNumberCbe => 'Lakkoofsa herrega CBE';

  @override
  String get adminAccountName => 'Maqaa herregaa';

  @override
  String get adminAccountShow => 'Abbootii suuqiitiif agarsiisi';

  @override
  String get adminAccountNeedsDetails =>
      'Dura maqaa fi lakkoofsa herregaa galchaa.';

  @override
  String get adminSaveAccount => 'Herrega olkaa\'i';

  @override
  String get adminAccountSaved => 'Herregni olkaa\'ameera';

  @override
  String get moreViewPurchases => 'Bittaa ilaali';

  @override
  String get moreViewPurchasesSubtitle => 'Bittaa fudhatame hunda, guyyaan';

  @override
  String get moreViewExpenses => 'Baasii ilaali';

  @override
  String get moreViewExpensesSubtitle => 'Baasii galmaa\'e hunda, guyyaan';

  @override
  String get recordsToday => 'Har\'a';

  @override
  String get recordsLast7Days => 'Guyyoota 7 darban';

  @override
  String get recordsThisMonth => 'Ji\'a kana';

  @override
  String get recordsLastMonth => 'Ji\'a darbe';

  @override
  String get recordsPickDates => 'Guyyaa filadhu';

  @override
  String get purchasesTitle => 'Bittaa';

  @override
  String get expensesTitle => 'Baasiiwwan';

  @override
  String get purchasesTotal => 'Bittaa waliigalaa';

  @override
  String get expensesTotal => 'Baasii waliigalaa';

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bittaa $count',
      one: 'Bittaa 1',
      zero: 'Bittaan hin jiru',
    );
    return '$_temp0';
  }

  @override
  String expensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Baasii $count',
      one: 'Baasii 1',
      zero: 'Baasiin hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get purchasesEmpty => 'Yeroo kana keessa bittaan hin jiru';

  @override
  String get expensesEmpty => 'Yeroo kana keessa baasiin hin jiru';

  @override
  String get purchasesNoSupplier => 'Dhiyeessaan hin ibsamne';

  @override
  String purchaseProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oomishaalee $count',
      one: 'Oomisha 1',
    );
    return '$_temp0';
  }

  @override
  String recordsBy(String name) {
    return 'Kan galmeesse: $name';
  }

  @override
  String get recordsVoided => 'Haqameera';

  @override
  String get recordsVoidedNote =>
      'Bittaan haqame ida\'ama keessatti hin lakkaa\'amne.';

  @override
  String recordsLimitNote(int count) {
    return 'Kan dhiyoo $count qofatu mul\'ata. Hunda arguuf yeroo gabaabaa filadhu.';
  }

  @override
  String get expensesByCategory => 'Akaakuun';

  @override
  String inventoryInShop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suuqii keessa guyyaa $count',
      one: 'Suuqii keessa guyyaa 1',
      zero: 'Har\'a gale',
    );
    return '$_temp0';
  }

  @override
  String inventoryLastReceived(String date) {
    return 'Yeroo dhumaaf kan gale $date';
  }

  @override
  String inventoryAddedOn(String date) {
    return 'Kan dabalame $date, sana booda hin galle';
  }

  @override
  String reportsOnlyYourSales(String range) {
    return 'Gurgurtaa isin raawwattan qofa · $range';
  }

  @override
  String get reportsWeek => 'Torban';

  @override
  String get reportsMonth => 'Ji\'a';

  @override
  String get reportsYear => 'Waggaa';

  @override
  String get reportsCategory => 'Gosa';

  @override
  String get reportsAllCategories => 'Gosoota hunda';

  @override
  String get reportsProduct => 'Meeshaa';

  @override
  String get reportsAllProducts => 'Meeshaalee hunda';

  @override
  String get reportsTotals => 'Waliigala';

  @override
  String get reportsByProduct => 'Meeshaadhaan';

  @override
  String get reportsByCategory => 'Gosaan';

  @override
  String get reportsLoadError => 'Gabaasa fe\'uun hin danda\'amne';

  @override
  String get reportsProductBreakdown => 'Gurgurtaa meeshaadhaan';

  @override
  String reportsItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meeshaalee $count',
      one: 'Meeshaa 1',
    );
    return '$_temp0';
  }

  @override
  String get reportsCategoryBreakdown => 'Gurgurtaa gosaan';

  @override
  String reportsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gosoota $count',
      one: 'Gosa 1',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoSalesInPeriod => 'Yeroo kana keessa gurgurtaan hin jiru';

  @override
  String get reportsProductsEmpty =>
      'Gurgurtaan erga xumuramee booda meeshaaleen asitti ni mul\'atu.';

  @override
  String get reportsCategoriesEmpty =>
      'Gurgurtaan erga xumuramee booda gosoonni asitti ni mul\'atu.';

  @override
  String get reportsWeekdaysShort => 'Wix Qib Rob Kam Jim San Dil';

  @override
  String get reportsSalesByStaff => 'Gurgurtaa hojjettootaan';

  @override
  String get reportsSalesByStaffSubtitle =>
      'Eenyu maal akka gurgure, fi bu\'aa isaa';

  @override
  String get reportsChartTitleOwner => 'Gurgurtaa fi bu\'aa qulqulluu';

  @override
  String get reportsChartTitle => 'Gurgurtaa';

  @override
  String get reportsChartTapHint =>
      'Lakkoofsota isaa ilaaluuf utubaa tokko tuqaa';

  @override
  String get reportsTotalSales => 'Gurgurtaa waliigalaa';

  @override
  String get reportsNetProfit => 'Bu\'aa qulqulluu';

  @override
  String get reportsSalesRevenue => 'Galii gurgurtaa';

  @override
  String get reportsUnitsSold => 'Baay\'ina gurgurame';

  @override
  String get reportsTransactions => 'Daldaloota';

  @override
  String get reportsDiscounts => 'Hir\'isawwan';

  @override
  String get reportsCostOfGoods => 'Gatii bittaa meeshaalee';

  @override
  String get reportsGrossProfit => 'Bu\'aa waliigalaa';

  @override
  String get reportsExpenses => 'Baasiiwwan';

  @override
  String get reportsUncategorised => 'Gosa hin qabne';

  @override
  String get reportsUnits => 'Baay\'ina';

  @override
  String get reportsRevenue => 'Galii';

  @override
  String get reportsCost => 'Gatii bittaa';

  @override
  String get requestsTitle => 'Gaaffii maamiltootaa';

  @override
  String get requestsSubtitle =>
      'Meeshaalee maamiltoonni gaafatanii kuusaa keessatti hin argamne';

  @override
  String get requestsFilterPending => 'Eegaa jira';

  @override
  String get requestsFilterPurchased => 'Bitameera';

  @override
  String get requestsFilterAll => 'Hunda';

  @override
  String get requestsEmptyTitle => 'Meeshaan gaafatame hin jiru';

  @override
  String get requestsEmptyMessage =>
      'Maamilli meeshaa hin argamne yoo gaafate, abbaan suuqii akka bituuf asitti dabalaa.';

  @override
  String get requestsAddButton => 'Gaaffii dabali';

  @override
  String get requestsDialogTitle => 'Meeshaa gaafatame galmeessi';

  @override
  String get requestsEditDialogTitle => 'Meeshaa gaafatame gulaali';

  @override
  String get requestsNameLabel => 'Maqaa meeshaa';

  @override
  String get requestsNameHint => 'Fkn: Baatirii AA, Zayita ejersaa';

  @override
  String get requestsNotesLabel => 'Yaadannoo (dirqama miti)';

  @override
  String get requestsNotesHint => 'Gosa, hanga ykn odeeffannoo maamilaa';

  @override
  String get requestsSaved => 'Gaaffiin olkaa\'ameera';

  @override
  String get requestsUpdated => 'Gaaffiin haaromfameera';

  @override
  String get requestsDeleted => 'Gaaffiin haqameera';

  @override
  String requestsAskedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yeroo $count gaafatame',
      one: 'Yeroo 1 gaafatame',
    );
    return '$_temp0';
  }

  @override
  String requestsAskedBy(String person, String date) {
    return '$person · $date';
  }

  @override
  String get requestsAskAgain => '+1 Gaafatame';

  @override
  String get requestsAskAgainDone => 'Baay\'inni gaaffii haaromeera';

  @override
  String get requestsAddProduct => 'Akka meeshaa haaraatti dabali';

  @override
  String get requestsMarkPurchased => 'Bitameera jedhi';

  @override
  String get requestsDismiss => 'Dhiisi';

  @override
  String get requestsReopen => 'Deebisi';

  @override
  String get requestsStatusPending => 'Eegaa jira';

  @override
  String get requestsStatusPurchased => 'Bitameera';

  @override
  String get requestsStatusDismissed => 'Dhiifameera';

  @override
  String requestsLinkedProduct(String name) {
    return 'Akka ${name}tti dabalameera';
  }

  @override
  String salesTodaySummary(int count, String total) {
    return 'Har\'a $count · $total';
  }

  @override
  String get salesNewSale => 'Gurgurtaa haaraa';

  @override
  String get salesFilterAll => 'Hunda';

  @override
  String get salesFilterCompleted => 'Xumurame';

  @override
  String get salesFilterVoided => 'Haqame';

  @override
  String get salesEmptyTitle => 'Ammaaf gurgurtaan hin jiru';

  @override
  String get salesEmptyMessage =>
      'Maamilli kaffaluuf yeroo qophaa\'u, Gurgurtaa haaraa tuqaa.';

  @override
  String get salesStartSale => 'Gurgurtaa jalqabi';

  @override
  String get salesNeedProducts =>
      'Gurgurtaa uumuu dura meeshaalee kuusaatti dabalaa.';

  @override
  String get salesVoidTitle => 'Gurgurtaan kun haqamu?';

  @override
  String salesVoidMessage(String receipt) {
    return '$receipt ida\'ama bu\'aa keessaa ni ba\'a, meeshaaleen isaas gara kuusaatti ni deebi\'u.';
  }

  @override
  String get salesKeepSale => 'Gurgurtaa hin haqin';

  @override
  String get salesVoidSale => 'Gurgurtaa haqi';

  @override
  String get salesVoidDone =>
      'Gurgurtaan haqameera, meeshaaleen kuusaatti deebi\'aniiru';

  @override
  String salesDateSoldBy(String date, String seller) {
    return '$date · Kan gurgure $seller';
  }

  @override
  String get salesDiscount => 'Hir\'isa';

  @override
  String get salesVoid => 'Haqi';

  @override
  String get salesAllOutOfStock => 'Meeshaaleen hundi dhumaniiru';

  @override
  String get salesReceiveStockFirst => 'Gurguruu dura kuusaa fudhadhaa.';

  @override
  String get salesSearchProducts => 'Meeshaa barbaadi';

  @override
  String get salesSearchHint => 'Maqaa meeshaa ykn koodii meeshaa';

  @override
  String get salesClearSearch => 'Barbaacha qulqulleessi';

  @override
  String get salesProductsInStock => 'Meeshaalee kuusaa keessa jiran';

  @override
  String get salesBestSellers => 'Kan baay\'ee gurguraman';

  @override
  String get salesSearchPrompt =>
      'Meeshaa dabaluuf maqaa ykn koodii meeshaatiin barbaadaa.';

  @override
  String salesNoMatch(String query) {
    return 'Meeshaan kuusaa keessa jiru \"$query\" waliin wal simu hin jiru.';
  }

  @override
  String salesProductLine(String sku, String price, String stock) {
    return '$sku · $price · $stock kuusaa keessa';
  }

  @override
  String get salesPayment => 'Kaffaltii';

  @override
  String get salesPaymentCash => 'Maallaqa callaa';

  @override
  String get salesPaymentCard => 'Kaardii';

  @override
  String get salesPaymentMobileMoney => 'Maallaqa moobaayilaa';

  @override
  String get salesPaymentCredit => 'Liqii';

  @override
  String get salesPaymentOther => 'Kan biraa';

  @override
  String get salesSubtotal => 'Ida\'ama xiqqaa';

  @override
  String get salesTotalDue => 'Waliigala kaffalamu';

  @override
  String get salesCompleteSale => 'Gurgurtaa xumuri';

  @override
  String get salesCompleted => 'Gurgurtaan xumurameera';

  @override
  String get salesScanTooltip => 'Baarkoodii iskaan godhi';

  @override
  String get salesScanTitle => 'Meeshaalee iskaan godhi';

  @override
  String get salesScanHint =>
      'Kaameraa baarkoodii meeshaa irratti qabi. Iskaanii hundi gurgurtaatti tokko dabala.';

  @override
  String get salesScanDone => 'Xumureera';

  @override
  String salesScanAdded(String name, int count) {
    return '$name dabalameera · gurgurtaa kana keessatti $count';
  }

  @override
  String salesScanNotFound(String code) {
    return 'Meeshaan koodii $code qabu hin argamne';
  }

  @override
  String salesScanOutOfStock(String name) {
    return '$name dhumeera';
  }

  @override
  String salesScanMaxInSale(String name, int count) {
    return '$name irraa $count qofa jira';
  }

  @override
  String get salesScanCameraError =>
      'Kaameraan banamuu hin dandeenye. Qindaa\'ina bilbilaa keessatti Koo\'f eeyyama kaameraa kenni.';

  @override
  String get salesNotFoundRecordRequest =>
      'Meeshaan hin argamnee? Gara gaaffii maamiltootaatti dabali';

  @override
  String salesRequestAdded(String name) {
    return '\"$name\" gara gaaffii maamiltootaatti dabalameera';
  }

  @override
  String get shopsTitle => 'Suuqiiwwan keessan';

  @override
  String get shopsAdd => 'Suuqii dabali';

  @override
  String shopsOwnerSummary(int owned, int max) {
    return 'Suuqiiwwan $max keessaa $owned kan keessanii dha. Suuqiin hundi kuusaa, hojjettootaa fi kaffaltii tajaajilaa mataa isaa qaba.';
  }

  @override
  String get shopsStaffSummary =>
      'Suuqiiwwan isin keessa hojjettan. Suuqii dabaluu kan danda\'an abbootii suuqii qofa.';

  @override
  String get shopsNoneFound => 'Suuqiin hin argamne';

  @override
  String get shopsPullToRefresh => 'Haaromsuuf gadi harkisaa.';

  @override
  String shopsSwitchedTo(String name) {
    return 'Gara $name jijjiirameera';
  }

  @override
  String shopsLimitReached(int max) {
    return 'Hanga suuqii $max qofa qabaachuu dandeessu.';
  }

  @override
  String get shopsAddDialogTitle => 'Suuqii dabali';

  @override
  String get shopsNameLabel => 'Maqaa suuqii';

  @override
  String get shopsNameEmpty => 'Maqaa suuqii galchaa';

  @override
  String shopsNameTooLong(int max) {
    return 'Qubee $max hin caalchisinaa';
  }

  @override
  String get shopsNewShopNote =>
      'Suuqiin haaraan kuusaa ykn gurgurtaa galmeessuu dura kaffaltii tajaajilaa barbaada. Erga uumtanii booda battalumatti karoora filachuu dandeessu.';

  @override
  String get shopsCreate => 'Suuqii uumi';

  @override
  String shopsCreated(String name) {
    return '$name uumameera. Fayyadamuu jalqabuuf karoora filadhaa.';
  }

  @override
  String get shopsRoleOwner => 'Abbaa suuqii';

  @override
  String get shopsRoleSales => 'Hojjetaa gurgurtaa';

  @override
  String get shopsPlanTrial => 'Yeroo yaalii bilisaa';

  @override
  String get shopsPlanActive => 'Karoora hojii irra jiru';

  @override
  String get shopsPlanOverdue => 'Kaffaltiin turgeera';

  @override
  String get shopsPlanCanceled => 'Haqameera';

  @override
  String get shopsPlanUnknown => 'Karoorri hin beekamu';

  @override
  String get shopsCurrent => 'Kan ammaa';

  @override
  String get staffPerfTitle => 'Raawwii hojjettootaa';

  @override
  String get staffPerfToday => 'Har\'a';

  @override
  String get staffPerfThisWeek => 'Torban kana';

  @override
  String get staffPerfThisMonth => 'Ji\'a kana';

  @override
  String get staffPerfMonths =>
      'Amajjii Guraandhala Bitootessa Eebila Caamsaa Waxabajjii Adoolessa Hagayya Fuulbana Onkoloolessa Sadaasa Muddee';

  @override
  String staffPerfRangeToday(String date) {
    return 'Har\'a, $date';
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
  String get staffPerfCouldNotLoad => 'Fe\'uu hin dandeenye';

  @override
  String staffPerfErrorPullDown(String error) {
    return '$error\nIrra deebi\'uuf gadi harkisaa.';
  }

  @override
  String get staffPerfSales => 'Gurgurtaa';

  @override
  String get staffPerfProfit => 'Bu\'aa';

  @override
  String staffPerfSaleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gurgurtaa $count',
      one: 'Gurgurtaa 1',
    );
    return '$_temp0';
  }

  @override
  String get staffPerfAfterCosts =>
      'Gatiin bittaa meeshaa erga hir\'atee booda';

  @override
  String get staffPerfByPerson => 'Nama namaan';

  @override
  String get staffPerfNoSalesToday => 'Har\'a ammaaf gurgurtaan hin jiru.';

  @override
  String get staffPerfNoSalesWeek => 'Torban kana ammaaf gurgurtaan hin jiru.';

  @override
  String get staffPerfNoSalesMonth => 'Ji\'a kana ammaaf gurgurtaan hin jiru.';

  @override
  String get staffPerfAddStaffHint =>
      'Asitti wal bira qabuuf, hojjettoota gurgurtaa Dabalata → Seensa hojjetaa gurgurtaa keessatti dabalaa.';

  @override
  String get staffPerfYou => 'Isin';

  @override
  String get staffPerfLeftShop => 'Suuqii gadhiise';

  @override
  String get staffPerfOwner => 'Abbaa suuqii';

  @override
  String staffPerfPersonProfit(String amount) {
    return 'Bu\'aa $amount';
  }

  @override
  String staffPerfShareOfSales(int percent) {
    return 'Gurgurtaa hunda keessaa dhibbeentaa $percent';
  }

  @override
  String get subscriptionTitle => 'Kaffaltii tajaajilaa';

  @override
  String get subscriptionYourShop => 'Suuqii keessan';

  @override
  String get subscriptionChoosePlan => 'Karoora filadhaa';

  @override
  String get subscriptionPlansConfiguring => 'Karoorri qophaa\'aa jira';

  @override
  String get subscriptionPlansConfiguringMessage =>
      'Bulchaan waltajjii gatii fi qajeelfama kaffaltii asitti maxxansa.';

  @override
  String get subscriptionPaymentRequests => 'Gaaffii kaffaltii';

  @override
  String get subscriptionNoRequests => 'Ammaaf gaaffiin kaffaltii hin jiru.';

  @override
  String get subscriptionSafetyNote =>
      'Maqaa kaffalaa, baankii ykn dhiyeessaa maallaqa moobaayilaa, fi lakkoofsa daldalaa qofa galchaa. PIN, jecha icciitii, lakkoofsa kaardii ykn seensa baankii gonkumaa hin galchinaa.';

  @override
  String get subscriptionTrialEnded => 'Yeroon yaalii bilisaa dhumeera';

  @override
  String subscriptionTrialDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Yeroo yaalii bilisaa keessan keessaa guyyaan $days hafeera',
      one: 'Yeroo yaalii bilisaa keessan keessaa guyyaan 1 hafeera',
    );
    return '$_temp0';
  }

  @override
  String subscriptionPaidThrough(String date) {
    return 'Hanga $date kaffalameera';
  }

  @override
  String get subscriptionStatusTrialing => 'Yeroo yaalii bilisaa';

  @override
  String get subscriptionStatusActive => 'Hojii irra jira';

  @override
  String get subscriptionStatusExpired => 'Yeroon darbeera';

  @override
  String get subscriptionStatusPastDue => 'Kaffaltiin turgeera';

  @override
  String get subscriptionStatusCanceled => 'Haqameera';

  @override
  String get subscriptionCurrentPlan => 'Karoora ammaa';

  @override
  String subscriptionPlanMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Ji\'a $months',
      one: 'Ji\'a 1',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionAwaitingReview => 'Gaaffiin ilaalamuu eegaa jira';

  @override
  String get subscriptionIHavePaid => 'Kaffaleera';

  @override
  String subscriptionRequestTitle(String months, String amount) {
    return 'Karoora ji\'a $months · $amount';
  }

  @override
  String get subscriptionRequestPending => 'Eegaa jira';

  @override
  String get subscriptionRequestApproved => 'Mirkanaa\'eera';

  @override
  String get subscriptionRequestRejected => 'Didameera';

  @override
  String subscriptionTransaction(String number) {
    return 'Lakkoofsa daldalaa: $number';
  }

  @override
  String subscriptionNote(String note) {
    return 'Yaadannoo: $note';
  }

  @override
  String get subscriptionRequestSent =>
      'Gaaffiin kaffaltii akka ilaalamuuf ergameera';

  @override
  String get subscriptionSubmitPayment => 'Kaffaltii galchi';

  @override
  String subscriptionPlanTotal(String amount) {
    return 'Gatii karoora waliigalaa: $amount';
  }

  @override
  String get subscriptionPayerName => 'Maqaa kaffalaa';

  @override
  String get subscriptionPaymentChannel => 'Karaa kaffaltii';

  @override
  String get subscriptionChannelBank => 'Dabarsa baankii';

  @override
  String get subscriptionChannelMobileMoney => 'Maallaqa moobaayilaa';

  @override
  String get subscriptionChannelOther => 'Kan biraa';

  @override
  String get subscriptionProviderName => 'Maqaa baankii ykn dhiyeessaa';

  @override
  String get subscriptionTransactionNumber => 'Lakkoofsa daldalaa / ragaa';

  @override
  String get subscriptionNoSecrets =>
      'Jecha icciitii baankii, PIN ykn odeeffannoo kaardii hin galchinaa.';

  @override
  String get subscriptionSendForReview => 'Akka ilaalamuuf ergi';

  @override
  String get subscriptionRequired => 'Barbaachisaa dha';

  @override
  String get summaryTile => 'Cuunfaa daldalaa';

  @override
  String get summaryTileSubtitle =>
      'Gurgurtaa, baasii fi bu\'aa ji\'aa ykn waggaa';

  @override
  String get summarySales => 'Gurgurtaa';

  @override
  String summarySalesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gurgurtaa $count',
      one: 'Gurgurtaa 1',
      zero: 'Gurgurtaan hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get summaryCostOfGoods => 'Gatii bittaa meeshaa gurgurtan';

  @override
  String get summaryProfit => 'Bu\'aa';

  @override
  String get summaryStockBought => 'Kuufama bitattan';

  @override
  String get summaryStockBoughtNote =>
      'Maallaqa kuufama haaraaf baasame. Hanga kuufamni gurguramutti bu\'aa irraa hin hir\'atu.';

  @override
  String get summaryStockBoughtTooMany =>
      'Bittaan 500 ol. Ida\'ama sirrii argachuuf ji\'a tokko filadhu.';

  @override
  String get summaryEstimateNote =>
      'Madaallii galmee mataa keessaniif. Gabaasa taaksii miti.';

  @override
  String get summaryShare => 'Cuunfaa qoodi';

  @override
  String summaryShareTitle(String period) {
    return 'Cuunfaa Koo, $period';
  }

  @override
  String summaryTaxLine(String rate) {
    return 'Taaksii gurgurtaa irratti ($rate%)';
  }

  @override
  String get summaryTaxTitle => 'Taaksii';

  @override
  String get summaryTaxSetup => 'Taaksii qopheessi';

  @override
  String get summaryTaxChange => 'Taaksii jijjiiri';

  @override
  String get summaryTaxSwitch => 'Madaallii taaksii koo agarsiisi';

  @override
  String get summaryTaxRate => 'Safartuu taaksii (%)';

  @override
  String get summaryTaxHelp =>
      'Safartuu ofiisii taaksii keessanii gaafadhaa. Koo ida\'ama gurgurtaa keessan irraa dhibbeentaan herregaa.';

  @override
  String get summaryTaxInvalid => 'Safartuu 0 ol hanga 100 galchaa.';

  @override
  String summaryTaxLineProfit(String rate) {
    return 'Taaksii bu\'aa irratti ($rate%)';
  }

  @override
  String get summaryTaxBaseQuestion =>
      'Taaksiin koo dhibbeentaan kan herregamu irraa';

  @override
  String get summaryTaxHelpProfit =>
      'Safartuu ofiisii taaksii keessanii gaafadhaa. Koo bu\'aa keessan irraa dhibbeentaan herregaa; hanqinni akka zeeroo ilaalama. Taaksiin bu\'aa yeroo baay\'ee waggaa guutuuf herregama, kanaaf kan waggaa ilaalaa.';

  @override
  String get transfersTitle => 'Dabarsa kuusaa';

  @override
  String get transfersNew => 'Dabarsa haaraa';

  @override
  String get transfersNeedTwoShops =>
      'Meeshaa dabarsuu dura Suuqiiwwan keessan keessatti suuqii biraa uumaa.';

  @override
  String get transfersEmptyTitle => 'Ammaaf dabarsi hin jiru';

  @override
  String get transfersEmptyMessage =>
      'Kuusaa wal madaalchisuuf suuqiiwwan keessan gidduutti meeshaa dabarsaa.';

  @override
  String transfersSentTo(String shop) {
    return 'Gara ${shop}tti ergame';
  }

  @override
  String transfersReceivedFrom(String shop) {
    return '$shop irraa dhufe';
  }

  @override
  String transfersBy(String person, String date) {
    return '$person · $date';
  }

  @override
  String get transfersFromShop => 'Suuqii kana irraa';

  @override
  String get transfersToShop => 'Suuqii itti ergamu';

  @override
  String get transfersSelectShop => 'Suuqii itti ergamu filadhaa';

  @override
  String get transfersNotesLabel => 'Yaadannoo dabarsaa (dirqama miti)';

  @override
  String get transfersNotesHint => 'Sababa ykn yaadannoo geessuu';

  @override
  String get transfersSelectProducts => 'Meeshaalee dabarsaman';

  @override
  String get transfersSearchHint => 'Meeshaalee kuusaa keessa jiran barbaadaa';

  @override
  String get transfersNoStock => 'Meeshaan dabarsamu kuusaa keessa hin jiru.';

  @override
  String transfersAvailable(int count) {
    return '$count jira';
  }

  @override
  String transfersSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meeshaalee $count dabarsi',
      one: 'Meeshaa 1 dabarsi',
    );
    return '$_temp0';
  }

  @override
  String get transfersDone => 'Meeshaaleen dabarsamaniiru';

  @override
  String get welcomeSkip => 'Irra darbi';

  @override
  String get welcomeStart => 'Jalqabi';

  @override
  String welcomePageOf(int current, int total) {
    return 'Fuula $current $total keessaa';
  }

  @override
  String get welcomeAboutTile => 'Koon akkamitti hojjeta';

  @override
  String get welcomeAboutSubtitle => 'Waan Koon hojjetu gabaabinaan ilaalaa';

  @override
  String get welcomeIntroTitle => 'Baga gara Koo dhuftan';

  @override
  String get welcomeIntroBody =>
      'Suuqii keessan bilbila keessan irraa bulchaa: kuusaa, gurgurtaa fi bu\'aa appii salphaa tokko keessatti.';

  @override
  String get welcomeIntroPoint1 =>
      'Suuqii xiqqaa fi kan guddachaa jiruuf ni ta\'a';

  @override
  String get welcomeIntroPoint2 => 'Yeroo yaalii bilisaatiin jalqabaa';

  @override
  String get welcomeIntroPoint3 => 'Afaan Oromoo, Amaariffaa fi Ingiliffaan';

  @override
  String get welcomeStockTitle => 'Kuusaa keessan yeroo hunda beekaa';

  @override
  String get welcomeStockBody =>
      'Waan qabdan, waan dhumuuf jiru fi waan itti aantanii bitattan ilaalaa.';

  @override
  String get welcomeStockPoint1 => 'Akeekkachiisa yeroo kuusaan gadi bu\'u';

  @override
  String get welcomeStockPoint2 => 'Suuraa fi koodii meeshaa';

  @override
  String get welcomeStockPoint3 => 'Bittaa gale kuusaatti dabalaa';

  @override
  String get welcomeSellTitle => 'Sekondii keessatti gurguraa';

  @override
  String get welcomeSellBody =>
      'Meeshaa maqaan ykn koodiin argadhaa; kanneen baay\'ee gurguraman dursanii mul\'atu. Gurgurtaan hundi kuusaa keessan ni sirreessa.';

  @override
  String get welcomeSellPoint1 => 'Meeshaaleen baay\'ee gurguraman olitti';

  @override
  String get welcomeSellPoint2 => 'Gurgurtaa hundaaf nagahee';

  @override
  String get welcomeSellPoint3 =>
      'Dogoggora yoo raawwattan gurgurtaa haquu dandeessu';

  @override
  String get welcomeProfitTitle => 'Bu\'aa dhugaa keessan ilaalaa';

  @override
  String get welcomeProfitBody =>
      'Har\'a, torban kana ykn ji\'a kana: gurgurtaa, gatii bittaa, baasii fi bu\'aa dhugumaan argattan.';

  @override
  String get welcomeProfitPoint1 => 'Bu\'aa gatii bittaa fi baasii booda';

  @override
  String get welcomeProfitPoint2 => 'Meeshaalee keessan baay\'ee gurguraman';

  @override
  String get welcomeProfitPoint3 => 'Gurgurtaa hojjetaa tokkoon tokkoo';

  @override
  String get welcomeTeamTitle => 'Garee keessan, nageenyaan';

  @override
  String get welcomeTeamBody =>
      'Gurguraa hundaaf seensa mataa isaa kennaa. Isaan ni gurguru, gurgurtaa ofii isaanii ni ilaalu; isin hunda ni ilaaltu.';

  @override
  String get welcomeTeamPoint1 =>
      'Hojjettoonni gurgurtaa kuusaa fi gatii jijjiiruu hin danda\'an';

  @override
  String get welcomeTeamPoint2 => 'Suuqii tokkoo ol bulchaa';

  @override
  String get welcomeTeamPoint3 => 'Cufaan PIN Koo dhuunfaa keessan taasisa';
}
