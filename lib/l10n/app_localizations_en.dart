// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Doodh Hisaab';

  @override
  String get milkIconDescription => 'Milk drop';

  @override
  String get homeGreeting => 'Your milk account,\nmade simple';

  @override
  String get welcomeMessage =>
      'Keep track of daily deliveries, payments and your monthly balance — all in one place.';

  @override
  String get offlineMessage =>
      'Your records stay on this phone. The app works without an internet connection.';

  @override
  String get tabToday => 'Today';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get quickActions => 'Quick actions';

  @override
  String monthProgress(int delivered, int days) {
    return '$delivered of $days days delivered';
  }

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get tabVendors => 'Vendors';

  @override
  String get tabPayments => 'Payments';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabSettings => 'Settings';

  @override
  String get settings => 'Settings';

  @override
  String get addVendor => 'Add vendor';

  @override
  String get editVendor => 'Edit vendor';

  @override
  String get vendorName => 'Vendor name';

  @override
  String get vendorNameHint => 'For example, Ramesh Dairy';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get milkType => 'Milk type';

  @override
  String get cowMilk => 'Cow';

  @override
  String get buffaloMilk => 'Buffalo';

  @override
  String get mixedMilk => 'Mixed';

  @override
  String get otherMilk => 'Other';

  @override
  String get defaultQuantity => 'Default daily quantity';

  @override
  String get ratePerLitre => 'Rate per litre';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get deliveryTime => 'Delivery time';

  @override
  String get notes => 'Notes';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get exitApp => 'Close app';

  @override
  String get exitAppQuestion => 'Are you sure you want to close the app?';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get archiveVendor => 'Archive vendor';

  @override
  String archiveVendorQuestion(Object vendorName) {
    return 'Archive $vendorName? Their history will be kept.';
  }

  @override
  String get deleteVendor => 'Delete vendor';

  @override
  String deleteVendorQuestion(Object vendorName) {
    return 'Are you sure you want to permanently delete $vendorName? All vendor details and history will be deleted.';
  }

  @override
  String get vendorSaved => 'Vendor saved';

  @override
  String get vendorArchived => 'Vendor archived';

  @override
  String get vendorDeleted => 'Vendor deleted';

  @override
  String get vendorDetails => 'Vendor details';

  @override
  String get rateHistory => 'Rate history';

  @override
  String get changeRate => 'Change rate';

  @override
  String get effectiveFrom => 'Effective from';

  @override
  String get rateSaved => 'Rate saved';

  @override
  String get noRateHistory => 'No rates have been added yet.';

  @override
  String get noVendors => 'No milk vendors yet';

  @override
  String get addFirstVendor => 'Add your milk vendor to get started.';

  @override
  String get callVendor => 'Call vendor';

  @override
  String get messageVendor => 'Message on WhatsApp';

  @override
  String get today => 'Today';

  @override
  String get delivered => 'Milk delivered';

  @override
  String get skipped => 'No delivery';

  @override
  String get customQuantity => 'Custom quantity';

  @override
  String get markDelivered => 'Milk came';

  @override
  String get markSkipped => 'No milk';

  @override
  String get changeQuantity => 'Change quantity';

  @override
  String get undo => 'Undo';

  @override
  String get entrySaved => 'Today\'s entry saved';

  @override
  String get entryUndone => 'Change undone';

  @override
  String get deleteEntryQuestion => 'Delete this day\'s milk entry?';

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get currentMonth => 'This month';

  @override
  String get totalLitres => 'Total milk';

  @override
  String get totalAmount => 'Milk amount';

  @override
  String get deliveredDays => 'Delivery days';

  @override
  String get skippedDays => 'Skipped days';

  @override
  String get unmarked => 'Not marked';

  @override
  String get markUnmarked => 'Mark unmarked days as delivered';

  @override
  String get bulkEntry => 'Bulk entry';

  @override
  String get backdateEntry => 'Add past entry';

  @override
  String get bulkMarkQuestion =>
      'Add the default daily amount to all unmarked days in the selected date range?';

  @override
  String get bulkEntryMissingRate =>
      'A milk rate is missing for one or more dates. Add rates covering the full date range, then try again.';

  @override
  String bulkMarkDone(int count) {
    return '$count days marked';
  }

  @override
  String get month => 'Month';

  @override
  String get paymentsThisMonth => 'Paid this month';

  @override
  String get paid => 'Paid';

  @override
  String get balance => 'Balance due';

  @override
  String get advance => 'Advance';

  @override
  String get openingBalanceCaption => 'Starting balance';

  @override
  String get calendar => 'Calendar';

  @override
  String get addPayment => 'Add payment';

  @override
  String get paymentAmount => 'Amount paid';

  @override
  String get paymentDate => 'Payment date';

  @override
  String get paymentMode => 'Payment method';

  @override
  String get cash => 'Cash';

  @override
  String get upi => 'UPI';

  @override
  String get bank => 'Bank transfer';

  @override
  String get otherPayment => 'Other';

  @override
  String get paymentNote => 'Note (optional)';

  @override
  String get paymentSaved => 'Payment saved';

  @override
  String get paymentDeleted => 'Payment deleted';

  @override
  String get payFullBalance => 'Pay full balance';

  @override
  String get advancePaymentHint =>
      'Any payment above the balance will remain as an advance.';

  @override
  String addAdvanceAmount(Object amount) {
    return 'Add $amount as advance';
  }

  @override
  String get noPayments => 'No payments recorded yet.';

  @override
  String get paymentHistory => 'Payment history';

  @override
  String get report => 'Monthly bill';

  @override
  String get selectVendor => 'Choose a vendor';

  @override
  String get selectMonth => 'Choose a month';

  @override
  String get carriedForward => 'Previous balance';

  @override
  String get closingBalance => 'Closing balance';

  @override
  String get dayByDay => 'Day-by-day details';

  @override
  String get rate => 'Rate';

  @override
  String get quantity => 'Quantity';

  @override
  String get amount => 'Amount';

  @override
  String get sharePdf => 'Share bill as PDF';

  @override
  String get shareWhatsApp => 'Share on WhatsApp';

  @override
  String get noReportData => 'No entries for this month.';

  @override
  String get language => 'Language';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get english => 'English';

  @override
  String get theme => 'Appearance';

  @override
  String get systemTheme => 'Use device setting';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get enableReminder => 'Remind me if milk is unmarked';

  @override
  String get enablePaymentReminder => 'Monthly payment reminder';

  @override
  String get paymentReminderDay => 'Remind me on day';

  @override
  String get paymentReminderTitle => 'Milk payment reminder';

  @override
  String get paymentReminderBody =>
      'Check your milk account and pay any amount due.';

  @override
  String get notificationPermission =>
      'Allow notifications in Android settings to receive reminders.';

  @override
  String get backup => 'Back up data';

  @override
  String get restore => 'Restore from backup';

  @override
  String get automaticBackup => 'Automatic backup';

  @override
  String get automaticBackupHint =>
      'Saved on this phone; Android may delay it. Keeps the latest 7 copies.';

  @override
  String get automaticBackupFrequency => 'Backup frequency';

  @override
  String get backupDaily => 'Daily';

  @override
  String get backupWeekly => 'Weekly';

  @override
  String get backupMonthly => 'Monthly';

  @override
  String get automaticBackupTime => 'Backup time';

  @override
  String get automaticBackups => 'Restore automatic backup';

  @override
  String get noAutomaticBackups => 'No automatic backups are available yet.';

  @override
  String get selectAutomaticBackup => 'Choose an automatic backup';

  @override
  String get backupCreated => 'Backup ready to share';

  @override
  String get restoreSuccess => 'Backup restored';

  @override
  String get restoreConfirm =>
      'Restoring replaces the current ledger. Continue?';

  @override
  String get appLock => 'App lock';

  @override
  String get enableAppLock => 'Use fingerprint or device lock';

  @override
  String get lockUnavailable => 'No device authentication is set up.';

  @override
  String get about => 'About Doodh Hisaab';

  @override
  String get insights => 'Insights';

  @override
  String get monthlySpend => 'Milk spend by month';

  @override
  String get monthlyLitres => 'Milk by month';

  @override
  String get spendingLastSixMonths => 'Spending over the last 6 months';

  @override
  String get litresLastSixMonths => 'Milk over the last 6 months';

  @override
  String get onboardingTitle => 'A simple, clear milk account';

  @override
  String get onboardingBody =>
      'Record deliveries and payments. Your account stays on this phone and works offline.';

  @override
  String get skip => 'Do this later';

  @override
  String get continueLabel => 'Continue';

  @override
  String get requiredField => 'Please fill in this field.';

  @override
  String get invalidAmount => 'Enter a valid amount.';

  @override
  String get invalidQuantity => 'Enter a valid quantity.';

  @override
  String get errorOccurred => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get confirm => 'Confirm';

  @override
  String reportMonth(Object month, int year) {
    return '$month $year';
  }

  @override
  String get appDescription =>
      'An offline milk delivery ledger for your household.';

  @override
  String get litreUnit => 'L';

  @override
  String get reminderTitle => 'Milk delivery check';

  @override
  String get reminderBody => 'Mark today’s milk delivery in your ledger.';

  @override
  String get reminderChannel => 'Milk ledger reminders';

  @override
  String get reminderChannelDescription =>
      'A daily reminder to update today’s milk entry.';

  @override
  String get authReason => 'Unlock Doodh Hisaab';

  @override
  String get backupUnavailable => 'Backup could not be completed.';

  @override
  String get deletePaymentQuestion => 'Delete this payment?';

  @override
  String get unlock => 'Unlock';

  @override
  String get appLocked => 'Your ledger is locked.';

  @override
  String get totalDue => 'Total due';

  @override
  String get totalAdvance => 'Total advance';

  @override
  String get markAllDelivered => 'Mark all delivered';

  @override
  String get allDoneToday => 'All done for today';

  @override
  String pendingToday(int count) {
    return '$count left to mark today';
  }

  @override
  String get editTodayEntry => 'Edit today\'s entry';

  @override
  String get date => 'Date';

  @override
  String get status => 'Status';

  @override
  String get printBill => 'Print or save PDF';

  @override
  String get averagePerDay => 'Average per day';

  @override
  String get archivedVendors => 'Removed vendors';

  @override
  String get restoreVendor => 'Bring back';

  @override
  String get vendorRestored => 'Vendor restored';

  @override
  String get deleteRateQuestion =>
      'Delete this rate? Days it covered will be priced at the earlier rate.';

  @override
  String get cannotDeleteOnlyRate => 'At least one rate is needed.';

  @override
  String get rateDeleted => 'Rate deleted';

  @override
  String get currentRate => 'Current rate';

  @override
  String get generalSection => 'General';

  @override
  String get remindersSection => 'Reminders';

  @override
  String get dataSection => 'Backup';

  @override
  String get securitySection => 'Security';

  @override
  String get quantityStep => 'Quantity step';

  @override
  String get quantityStepHint => 'How much + and − change the quantity';

  @override
  String get notSet => 'Not set';

  @override
  String get clear => 'Clear';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get supplyStartDate => 'Rate applies from';

  @override
  String get supplyStartDateHint =>
      'You can record deliveries from this date onwards.';

  @override
  String get futureDeliveryHint =>
      'This date is in the future. You can only mark it as no delivery.';

  @override
  String get rateRepriceHint =>
      'Entries from this date are re-priced at the new rate.';

  @override
  String get noArchivedVendors => 'No removed vendors';

  @override
  String get archivedVendorsHint =>
      'Removed vendors keep their full history. Bring one back to keep recording for them.';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String markedQuantity(Object quantity) {
    return '$quantity received';
  }

  @override
  String get thisMonthShort => 'This month';

  @override
  String get markRangeTitle => 'Fill many days at once';

  @override
  String get markRangeDelivered => 'Milk came on all unmarked days';

  @override
  String get markRangeSkipped => 'No milk on unmarked days (holiday)';

  @override
  String get bulkSkipQuestion =>
      'Mark all unmarked days in the selected range as no delivery?';

  @override
  String billGeneratedOn(Object date) {
    return 'Generated on $date';
  }

  @override
  String get upiId => 'UPI ID';

  @override
  String get upiIdHint => 'e.g. mohan@okaxis or 98765…@ybl';

  @override
  String get upiIdHelper => 'Optional. Lets you pay this vendor from the app.';

  @override
  String get invalidUpiId => 'Enter a valid UPI ID, like name@bank';

  @override
  String get payWithUpi => 'Pay with UPI';

  @override
  String payWithUpiApp(Object amount) {
    return 'Pay $amount with UPI app';
  }

  @override
  String get justRecordPayment => 'Already paid? Just save';

  @override
  String upiMissingId(Object name) {
    return 'Add $name\'s UPI ID to pay from here.';
  }

  @override
  String get addUpiId => 'Add UPI ID';

  @override
  String get upiNoApp => 'No UPI app found on this phone.';

  @override
  String get upiFailed =>
      'The UPI app says the payment failed. Nothing was saved.';

  @override
  String get upiConfirmTitle => 'Did the payment go through?';

  @override
  String upiConfirmMessage(Object amount, Object name) {
    return 'The UPI app did not confirm it. If $amount was sent to $name, save it now.';
  }

  @override
  String get upiYesPaid => 'Yes, save it';

  @override
  String get upiNotSaved => 'Payment not saved.';

  @override
  String get upiSavedAuto => 'UPI payment saved';

  @override
  String upiReference(Object id) {
    return 'UPI ref $id';
  }

  @override
  String get upiOpenError => 'Could not open the UPI app.';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get allSettled => 'All settled';

  @override
  String get milkEachDay => 'Milk each day';

  @override
  String averageDaily(Object quantity) {
    return 'Avg $quantity a day';
  }

  @override
  String get noMilkThisMonth => 'No milk recorded this month yet.';
}
