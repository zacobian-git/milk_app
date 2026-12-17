# Doodh Hisaab user guide

## First use

1. Choose Hindi or English in **Settings** (the last tab).
2. Add your milk vendor. Enter the current rate per litre and the usual daily
   quantity, and the date the rate applies from (the first of this month by
   default) so earlier days can still be recorded. Add an opening balance if
   money was already owed.
3. Tap the vendor on **Today** or **Vendors** to open their calendar, then tap
   a date to record whether milk came. A small milk bottle drops into the date
   when milk is added (not shown if the phone has animations turned off).

## Daily records and rates

- Tap a vendor on **Today** or **Vendors** to open their calendar, then tap any
  day to record, edit or remove that day's entry.
- Use **Mark unmarked days as delivered** to fill a selected date range. Existing
  delivered or skipped days are left unchanged.
- Future days can only be marked as no delivery, for example to plan a
  holiday.
- In the vendor's **Rate history**, choose the date the new rate starts.
  Entries before that date keep their rate; entries on or after it are
  re-priced at the new rate. Deleting a rate re-prices its days at the earlier
  rate.

## Vendors

- To stop a vendor without losing their history, open the vendor's menu and
  choose **Archive vendor**. Find archived vendors with the box icon at the
  top of **Vendors**, where you can bring them back or delete them for good.
- **Delete vendor** permanently removes the vendor and all their entries and
  payments.

## Navigation

- Back on any tab returns to **Today**. On **Today**, press Back twice to
  close the app.
- Deleting an entry or payment changes the balance immediately. Use the undo
  action shown after deletion to restore it.

## Payments and monthly bills

- Add a payment from **Payments**; select its date, amount and payment mode.

### Paying through a UPI app (Android)

1. Add the vendor's **UPI ID** (for example `mohan@okaxis`) in the vendor's
   details. It is printed under their UPI QR code.
2. On **Payments**, tap **Pay with UPI** next to the balance, or pick the UPI
   mode when adding a payment, then tap **Pay ₹… with UPI app**.
3. Choose GPay, PhonePe, Paytm, BHIM or any UPI app. The vendor, amount and
   note are already filled in; enter your UPI PIN there.
4. When you come back:
   - If the UPI app reports success, the payment is saved automatically with
     its UPI reference number in the note.
   - If the app reports a failure, nothing is saved.
   - Many UPI apps report nothing back. Doodh Hisaab then asks
     **Did the payment go through?**; tap **Yes, save it** only if the money
     was sent. Check your UPI app's history if unsure.

Some UPI apps limit payments started from another app to personal UPI IDs.
If your app refuses, pay from the UPI app directly and use
**Already paid? Just save** to record it.
- **Reports** shows monthly litres, milk amount, payments, carried-forward
  balance and closing balance.
- Tap **Share PDF** to create and share the bill using the Android share sheet.
  WhatsApp is available there when installed.

## Settings, reminders and backups

- Pick a light, dark or system theme and switch the app language in Settings.
- Enable **Remind me if milk is unmarked** in Settings → Reminders and allow
  Android notifications when prompted. The default time is 8:00 PM; change it
  there if needed. Android may deliver the reminder a little later.
- Turn on **Automatic backup** to save copies inside the app on this phone.
  Choose daily, weekly or monthly and a preferred time. Android may defer the
  run; the app keeps the latest seven copies.
- **Backup** shares a JSON copy of the complete ledger. Save it somewhere safe.
- **Restore** replaces the ledger on this phone with the selected backup.
  Confirm the replacement only when you intend to overwrite the current data.
- **Restore automatic backup** lets you choose one of the retained local copies.
- App lock uses the device's biometric or screen-lock authentication when
  supported.

## Build a signed Android release

Keep the signing key and passwords private and backed up. From the project
directory, create a keystore (choose your own secure passwords):

```powershell
keytool -genkey -v -keystore doodh-hisaab-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias doodh-hisaab
```

Store the keystore outside source control, then create
`android/key.properties`:

```properties
storeFile=C:/secure/path/doodh-hisaab-release.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=doodh-hisaab
keyPassword=YOUR_KEY_PASSWORD
```

The file is ignored by Git. Build the Play Store bundle or a release APK:

```powershell
flutter build appbundle --release
flutter build apk --release
```

The output is under `build/app/outputs/`. Keep the same signing key for every
update to the published app.
