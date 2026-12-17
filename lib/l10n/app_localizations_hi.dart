// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'दूध हिसाब';

  @override
  String get milkIconDescription => 'दूध की बूँद';

  @override
  String get homeGreeting => 'दूध का हिसाब,\nअब आसान';

  @override
  String get welcomeMessage =>
      'रोज़ का दूध, भुगतान और महीने का बाकी हिसाब — सब एक ही जगह।';

  @override
  String get offlineMessage =>
      'आपका हिसाब इसी फ़ोन में सुरक्षित रहता है। ऐप बिना इंटरनेट के भी चलता है।';

  @override
  String get tabToday => 'आज';

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String get goodAfternoon => 'नमस्ते';

  @override
  String get goodEvening => 'शुभ संध्या';

  @override
  String get quickActions => 'झटपट काम';

  @override
  String monthProgress(int delivered, int days) {
    return '$days में से $delivered दिन दूध आया';
  }

  @override
  String get tabCalendar => 'कैलेंडर';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String get tabVendors => 'दूधवाले';

  @override
  String get tabPayments => 'भुगतान';

  @override
  String get tabReports => 'बिल';

  @override
  String get tabSettings => 'सेटिंग';

  @override
  String get settings => 'सेटिंग';

  @override
  String get addVendor => 'दूधवाला जोड़ें';

  @override
  String get editVendor => 'दूधवाले की जानकारी बदलें';

  @override
  String get vendorName => 'दूधवाले का नाम';

  @override
  String get vendorNameHint => 'जैसे, रमेश डेयरी';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get milkType => 'दूध का प्रकार';

  @override
  String get cowMilk => 'गाय';

  @override
  String get buffaloMilk => 'भैंस';

  @override
  String get mixedMilk => 'मिश्रित';

  @override
  String get otherMilk => 'अन्य';

  @override
  String get defaultQuantity => 'रोज़ की मात्रा';

  @override
  String get ratePerLitre => 'एक लीटर का भाव';

  @override
  String get openingBalance => 'पहले का बाकी';

  @override
  String get deliveryTime => 'दूध आने का समय';

  @override
  String get notes => 'नोट';

  @override
  String get save => 'सेव करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get yes => 'हाँ';

  @override
  String get no => 'नहीं';

  @override
  String get exitApp => 'ऐप बंद करें';

  @override
  String get exitAppQuestion => 'क्या आप वाकई ऐप बंद करना चाहते हैं?';

  @override
  String get delete => 'हटाएँ';

  @override
  String get edit => 'बदलें';

  @override
  String get archiveVendor => 'दूधवाले को सूची से हटाएँ';

  @override
  String archiveVendorQuestion(Object vendorName) {
    return '$vendorName को सूची से हटाएँ? उनका पुराना हिसाब सुरक्षित रहेगा।';
  }

  @override
  String get deleteVendor => 'दूधवाले को हटाएँ';

  @override
  String deleteVendorQuestion(Object vendorName) {
    return 'क्या आप वाकई $vendorName को हमेशा के लिए हटाना चाहते हैं? दूधवाले की सारी जानकारी और पुराना हिसाब मिट जाएगा।';
  }

  @override
  String get vendorSaved => 'जानकारी सेव हो गई';

  @override
  String get vendorArchived => 'दूधवाला सूची से हटाया गया';

  @override
  String get vendorDeleted => 'दूधवाला हमेशा के लिए हटा दिया गया';

  @override
  String get vendorDetails => 'दूधवाले की जानकारी';

  @override
  String get rateHistory => 'भाव का इतिहास';

  @override
  String get changeRate => 'भाव बदलें';

  @override
  String get effectiveFrom => 'किस तारीख़ से';

  @override
  String get rateSaved => 'नया भाव सेव हो गया';

  @override
  String get noRateHistory => 'अभी कोई भाव नहीं जोड़ा गया।';

  @override
  String get noVendors => 'अभी कोई दूधवाला नहीं';

  @override
  String get addFirstVendor => 'शुरू करने के लिए अपना दूधवाला जोड़ें।';

  @override
  String get callVendor => 'फ़ोन करें';

  @override
  String get messageVendor => 'WhatsApp पर संदेश भेजें';

  @override
  String get today => 'आज';

  @override
  String get delivered => 'दूध आया';

  @override
  String get skipped => 'दूध नहीं आया';

  @override
  String get customQuantity => 'बदली हुई मात्रा';

  @override
  String get markDelivered => 'दूध आया';

  @override
  String get markSkipped => 'दूध नहीं आया';

  @override
  String get changeQuantity => 'मात्रा बदलें';

  @override
  String get undo => 'वापस करें';

  @override
  String get entrySaved => 'आज का हिसाब सेव हो गया';

  @override
  String get entryUndone => 'बदलाव वापस हो गया';

  @override
  String get deleteEntryQuestion => 'क्या इस दिन का दूध का हिसाब हटाएँ?';

  @override
  String get entryDeleted => 'दिन का हिसाब हट गया';

  @override
  String get currentMonth => 'इस महीने';

  @override
  String get totalLitres => 'कुल दूध';

  @override
  String get totalAmount => 'दूध का कुल भाव';

  @override
  String get deliveredDays => 'दूध आने के दिन';

  @override
  String get skippedDays => 'दूध न आने के दिन';

  @override
  String get unmarked => 'हिसाब नहीं लिखा';

  @override
  String get markUnmarked => 'बाकी दिनों में दूध आया लिखें';

  @override
  String get bulkEntry => 'एक साथ हिसाब जोड़ें';

  @override
  String get backdateEntry => 'पुराने दिन का हिसाब जोड़ें';

  @override
  String get bulkMarkQuestion =>
      'चुनी गई तारीख़ों में जिन दिनों का हिसाब नहीं है, उनमें रोज़ की तय मात्रा जोड़ें?';

  @override
  String get bulkEntryMissingRate =>
      'कुछ तारीख़ों का दूध का भाव दर्ज नहीं है। पूरी तारीख़ों के लिए भाव जोड़कर फिर कोशिश करें।';

  @override
  String bulkMarkDone(int count) {
    return '$count दिनों का हिसाब लिखा गया';
  }

  @override
  String get month => 'महीना';

  @override
  String get paymentsThisMonth => 'इस महीने जमा';

  @override
  String get paid => 'जमा';

  @override
  String get balance => 'बाकी रकम';

  @override
  String get advance => 'अग्रिम जमा';

  @override
  String get openingBalanceCaption => 'पहले का बाकी';

  @override
  String get calendar => 'कैलेंडर';

  @override
  String get addPayment => 'भुगतान जोड़ें';

  @override
  String get paymentAmount => 'जमा की गई रकम';

  @override
  String get paymentDate => 'भुगतान की तारीख़';

  @override
  String get paymentMode => 'भुगतान का तरीका';

  @override
  String get cash => 'नकद';

  @override
  String get upi => 'UPI';

  @override
  String get bank => 'बैंक ट्रांसफ़र';

  @override
  String get otherPayment => 'अन्य';

  @override
  String get paymentNote => 'नोट (ज़रूरी नहीं)';

  @override
  String get paymentSaved => 'भुगतान सेव हो गया';

  @override
  String get paymentDeleted => 'भुगतान हटाया गया';

  @override
  String get payFullBalance => 'पूरा बाकी जमा करें';

  @override
  String get advancePaymentHint =>
      'बाकी रकम से ज़्यादा जमा करने पर अतिरिक्त रकम अग्रिम में रहेगी।';

  @override
  String addAdvanceAmount(Object amount) {
    return '$amount अग्रिम जमा करें';
  }

  @override
  String get noPayments => 'अभी कोई भुगतान दर्ज नहीं है।';

  @override
  String get paymentHistory => 'भुगतान का इतिहास';

  @override
  String get report => 'महीने का बिल';

  @override
  String get selectVendor => 'दूधवाला चुनें';

  @override
  String get selectMonth => 'महीना चुनें';

  @override
  String get carriedForward => 'पिछला बाकी';

  @override
  String get closingBalance => 'महीने के अंत का बाकी';

  @override
  String get dayByDay => 'हर दिन का हिसाब';

  @override
  String get rate => 'भाव';

  @override
  String get quantity => 'मात्रा';

  @override
  String get amount => 'रकम';

  @override
  String get sharePdf => 'PDF बिल साझा करें';

  @override
  String get shareWhatsApp => 'WhatsApp पर भेजें';

  @override
  String get noReportData => 'इस महीने का कोई हिसाब नहीं है।';

  @override
  String get language => 'भाषा';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get english => 'English';

  @override
  String get theme => 'दिखावट';

  @override
  String get systemTheme => 'फ़ोन की सेटिंग के अनुसार';

  @override
  String get lightTheme => 'हल्की';

  @override
  String get darkTheme => 'गहरी';

  @override
  String get dailyReminder => 'रोज़ की याद दिलाएँ';

  @override
  String get reminderTime => 'याद दिलाने का समय';

  @override
  String get enableReminder => 'दूध का हिसाब न लिखने पर याद दिलाएँ';

  @override
  String get enablePaymentReminder => 'हर महीने भुगतान की याद दिलाएँ';

  @override
  String get paymentReminderDay => 'किस तारीख़ को याद दिलाएँ';

  @override
  String get paymentReminderTitle => 'दूध के भुगतान की याद';

  @override
  String get paymentReminderBody => 'दूध का हिसाब देखें और बाकी रकम जमा करें।';

  @override
  String get notificationPermission =>
      'याद दिलाने के लिए Android सेटिंग में सूचनाएँ चालू करें।';

  @override
  String get backup => 'हिसाब का बैकअप लें';

  @override
  String get restore => 'बैकअप से हिसाब वापस लाएँ';

  @override
  String get automaticBackup => 'अपने आप बैकअप लें';

  @override
  String get automaticBackupHint =>
      'बैकअप इसी फ़ोन में सुरक्षित रहेगा। Android समय बदल सकता है; पिछले ७ बैकअप रखे जाएँगे।';

  @override
  String get automaticBackupFrequency => 'बैकअप कितनी बार लें';

  @override
  String get backupDaily => 'रोज़';

  @override
  String get backupWeekly => 'हर हफ़्ते';

  @override
  String get backupMonthly => 'हर महीने';

  @override
  String get automaticBackupTime => 'बैकअप का समय';

  @override
  String get automaticBackups => 'ऑटोमैटिक बैकअप वापस लाएँ';

  @override
  String get noAutomaticBackups => 'अभी कोई ऑटोमैटिक बैकअप उपलब्ध नहीं है।';

  @override
  String get selectAutomaticBackup => 'ऑटोमैटिक बैकअप चुनें';

  @override
  String get backupCreated => 'बैकअप साझा करने के लिए तैयार है';

  @override
  String get restoreSuccess => 'बैकअप वापस आ गया';

  @override
  String get restoreConfirm =>
      'बैकअप लाने पर अभी का हिसाब बदल जाएगा। जारी रखें?';

  @override
  String get appLock => 'ऐप लॉक';

  @override
  String get enableAppLock => 'फ़िंगरप्रिंट या फ़ोन लॉक से खोलें';

  @override
  String get lockUnavailable => 'फ़ोन में कोई लॉक तरीका सेट नहीं है।';

  @override
  String get about => 'दूध हिसाब के बारे में';

  @override
  String get insights => 'जानकारी';

  @override
  String get monthlySpend => 'हर महीने दूध का खर्च';

  @override
  String get monthlyLitres => 'हर महीने दूध की मात्रा';

  @override
  String get spendingLastSixMonths => 'पिछले ६ महीनों का खर्च';

  @override
  String get litresLastSixMonths => 'पिछले ६ महीनों का दूध';

  @override
  String get onboardingTitle => 'दूध का साफ़ और आसान हिसाब';

  @override
  String get onboardingBody =>
      'दूध और भुगतान लिखें। आपका हिसाब इसी फ़ोन में रहेगा और बिना इंटरनेट चलेगा।';

  @override
  String get skip => 'बाद में करेंगे';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get requiredField => 'कृपया यह जानकारी भरें।';

  @override
  String get invalidAmount => 'सही रकम लिखें।';

  @override
  String get invalidQuantity => 'सही मात्रा लिखें।';

  @override
  String get errorOccurred => 'कुछ गड़बड़ हुई। कृपया फिर कोशिश करें।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get confirm => 'पक्का करें';

  @override
  String reportMonth(Object month, int year) {
    return '$month $year';
  }

  @override
  String get appDescription => 'घर के दूध का ऑफ़लाइन हिसाब रखने वाला ऐप।';

  @override
  String get litreUnit => 'लीटर';

  @override
  String get reminderTitle => 'दूध का हिसाब लिखें';

  @override
  String get reminderBody => 'आज के दूध की जानकारी अपने हिसाब में लिखें।';

  @override
  String get reminderChannel => 'दूध हिसाब की याद दिलाना';

  @override
  String get reminderChannelDescription =>
      'आज के दूध का हिसाब लिखने की रोज़ की याद।';

  @override
  String get authReason => 'दूध हिसाब खोलें';

  @override
  String get backupUnavailable => 'बैकअप पूरा नहीं हो सका।';

  @override
  String get deletePaymentQuestion => 'यह भुगतान हटाएँ?';

  @override
  String get unlock => 'खोलें';

  @override
  String get appLocked => 'आपका हिसाब लॉक है।';

  @override
  String get totalDue => 'कुल बकाया';

  @override
  String get totalAdvance => 'कुल एडवांस';

  @override
  String get markAllDelivered => 'सबका दूध आ गया';

  @override
  String get allDoneToday => 'आज का सारा हिसाब लिख दिया';

  @override
  String pendingToday(int count) {
    return 'आज $count का हिसाब बाकी';
  }

  @override
  String get editTodayEntry => 'आज की एंट्री बदलें';

  @override
  String get date => 'तारीख';

  @override
  String get status => 'स्थिति';

  @override
  String get printBill => 'प्रिंट या PDF सेव करें';

  @override
  String get averagePerDay => 'रोज़ का औसत';

  @override
  String get archivedVendors => 'हटाए गए दूधवाले';

  @override
  String get restoreVendor => 'वापस लाएँ';

  @override
  String get vendorRestored => 'दूधवाला वापस जोड़ा गया';

  @override
  String get deleteRateQuestion =>
      'यह रेट हटाएँ? इसके समय की एंट्री पिछले रेट से गिनी जाएँगी।';

  @override
  String get cannotDeleteOnlyRate => 'कम से कम एक रेट ज़रूरी है।';

  @override
  String get rateDeleted => 'रेट हटाया गया';

  @override
  String get currentRate => 'अभी का रेट';

  @override
  String get generalSection => 'सामान्य';

  @override
  String get remindersSection => 'याद दिलाना';

  @override
  String get dataSection => 'बैकअप';

  @override
  String get securitySection => 'सुरक्षा';

  @override
  String get quantityStep => 'मात्रा का अंतर';

  @override
  String get quantityStepHint => '+ और − दबाने पर मात्रा कितनी बदले';

  @override
  String get notSet => 'तय नहीं';

  @override
  String get clear => 'हटाएँ';

  @override
  String get pressBackAgainToExit => 'बाहर निकलने के लिए फिर से वापस दबाएँ';

  @override
  String get supplyStartDate => 'रेट कब से लागू है';

  @override
  String get supplyStartDateHint => 'इस तारीख से दूध का हिसाब लिखा जा सकेगा।';

  @override
  String get futureDeliveryHint =>
      'यह आने वाली तारीख है। इस पर सिर्फ़ \"दूध नहीं आया\" लिखा जा सकता है।';

  @override
  String get rateRepriceHint =>
      'इस तारीख से आगे की एंट्री नए रेट से गिनी जाएँगी।';

  @override
  String get noArchivedVendors => 'कोई हटाया गया दूधवाला नहीं';

  @override
  String get archivedVendorsHint =>
      'हटाए गए दूधवालों का पूरा हिसाब सुरक्षित रहता है। फिर से हिसाब लिखने के लिए उन्हें वापस लाएँ।';

  @override
  String get deletePermanently => 'हमेशा के लिए हटाएँ';

  @override
  String markedQuantity(Object quantity) {
    return '$quantity आया';
  }

  @override
  String get thisMonthShort => 'इस महीने';

  @override
  String get markRangeTitle => 'कई दिन एक साथ भरें';

  @override
  String get markRangeDelivered =>
      'जिन दिनों का हिसाब नहीं लिखा, उनमें दूध आया';

  @override
  String get markRangeSkipped =>
      'जिन दिनों का हिसाब नहीं लिखा, उनमें दूध नहीं आया (छुट्टी)';

  @override
  String get bulkSkipQuestion =>
      'चुने गए दिनों में जिन दिनों का हिसाब नहीं लिखा, उन्हें \'दूध नहीं आया\' लिखें?';

  @override
  String billGeneratedOn(Object date) {
    return '$date को बनाया गया';
  }

  @override
  String get upiId => 'UPI ID';

  @override
  String get upiIdHint => 'जैसे mohan@okaxis या 98765…@ybl';

  @override
  String get upiIdHelper => 'ज़रूरी नहीं। इससे आप ऐप से ही भुगतान कर सकेंगे।';

  @override
  String get invalidUpiId => 'सही UPI ID डालें, जैसे name@bank';

  @override
  String get payWithUpi => 'UPI से भुगतान';

  @override
  String payWithUpiApp(Object amount) {
    return 'UPI ऐप से $amount भेजें';
  }

  @override
  String get justRecordPayment => 'पहले ही दे दिया? सिर्फ़ सेव करें';

  @override
  String upiMissingId(Object name) {
    return 'यहाँ से भुगतान के लिए $name की UPI ID जोड़ें।';
  }

  @override
  String get addUpiId => 'UPI ID जोड़ें';

  @override
  String get upiNoApp => 'इस फ़ोन में कोई UPI ऐप नहीं मिला।';

  @override
  String get upiFailed =>
      'UPI ऐप के अनुसार भुगतान नहीं हुआ। कुछ सेव नहीं किया गया।';

  @override
  String get upiConfirmTitle => 'क्या भुगतान हो गया?';

  @override
  String upiConfirmMessage(Object amount, Object name) {
    return 'UPI ऐप ने पुष्टि नहीं की। अगर $name को $amount भेज दिए गए हैं, तो अभी सेव करें।';
  }

  @override
  String get upiYesPaid => 'हाँ, सेव करें';

  @override
  String get upiNotSaved => 'भुगतान सेव नहीं हुआ।';

  @override
  String get upiSavedAuto => 'UPI भुगतान सेव हो गया';

  @override
  String upiReference(Object id) {
    return 'UPI रेफ़ $id';
  }

  @override
  String get upiOpenError => 'UPI ऐप नहीं खुल सका।';

  @override
  String get greetingMorning => 'सुप्रभात';

  @override
  String get greetingAfternoon => 'नमस्कार';

  @override
  String get greetingEvening => 'शुभ संध्या';

  @override
  String get allSettled => 'सब चुकता';

  @override
  String get milkEachDay => 'रोज़ का दूध';

  @override
  String averageDaily(Object quantity) {
    return 'औसत $quantity रोज़';
  }

  @override
  String get noMilkThisMonth => 'इस महीने अभी कोई दूध दर्ज नहीं हुआ।';
}
