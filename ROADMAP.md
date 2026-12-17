# Doodh Hisaab roadmap

Features planned for later updates. Released so far: **1.0.0+1**.

Before each release, raise `version` in `pubspec.yaml` (the number after `+`
must go up every upload), then follow
[play_store/PUBLISHING_CHECKLIST.md](play_store/PUBLISHING_CHECKLIST.md).

## Version 1.1.0: easier UPI payments

### 1. Scan the vendor's UPI QR code

- **What:** On the vendor form, a scan button next to the UPI ID field.
  Scanning the vendor's printed QR fills in the UPI ID, and the name if it
  is empty.
- **Why:** Typing a UPI ID is slow and error-prone. Every doodhwala who
  takes UPI already has a QR code.
- **How:**
  - Add a camera scanning package (for example `mobile_scanner`) and the
    `CAMERA` permission.
  - A UPI QR holds a `upi://pay?pa=...&pn=...` link. Read `pa` (UPI ID) and
    `pn` (name) from it, check them with `isValidUpiId` in
    `lib/features/payments/application/upi_payment.dart`, then fill the
    fields.
  - Update the privacy policy and the Play permissions answers for the
    camera.

### 2. Send the bill on WhatsApp with a payment link

- **What:** From Reports, "Send to vendor" opens WhatsApp to the vendor's
  saved phone number with a short message: month, litres, amount due and
  the PDF bill.
- **Why:** It saves forwarding the PDF by hand and searching for the
  contact, and the vendor sees exactly how the amount was worked out.
- **How:**
  - Use the vendor's `phone` field.
  - Open `https://wa.me/91XXXXXXXXXX?text=...` with `url_launcher` for the
    text; share the PDF with `share_plus` as today.
  - If the vendor has no phone number, ask for one first.

## Version 1.2.0: quicker daily use

### 3. Home screen widget

- **What:** An Android home screen widget showing today's status for each
  vendor and the total due, with a button to mark today's milk.
- **Why:** Marking milk takes one tap without opening the app, so fewer
  days are missed.
- **How:**
  - Use the `home_widget` package with a native Android widget layout.
  - The app writes today's summary to the widget after every change.
  - The widget's mark button starts a background callback that saves
    today's entry with the vendor's default quantity.

### 4. Spending alert

- **What:** A notice on Home, and optionally a notification, when this
  month's spend is clearly above the usual (for example more than 15 % over
  the average of the last three months), or when a vendor's rate changed.
- **Why:** It catches price increases and extra deliveries early.
- **How:** The monthly totals already exist for Reports insights
  (`monthly_insights.dart`); compare the current month, scaled to a full
  month, with the earlier ones.

## Version 1.3.0: beyond milk

### 5. Other daily deliveries

- **What:** Track newspaper, water cans, bread, flowers or any daily
  delivery, each with its own unit and rate.
- **Why:** Families pay several daily vendors the same way, so one app can
  hold every daily bill.
- **How:**
  - Add an item type and unit to the vendor (litre, piece, can, copy). Show
    the unit instead of "L" in the calendar, reports and PDF.
  - Needs a database migration to schema version 3. See how version 2
    added `upiId` in `lib/data/database/milk_database.dart`, and keep old
    backups restorable.

## Version 1.4.0: safety of data

### 6. Google Drive backup

- **What:** Optional automatic backup to the person's own Google Drive, and
  restore on a new phone.
- **Why:** If the phone is lost or reset, local backups are lost with it.
- **How:**
  - Use Google Sign-In with the Drive "app data" scope, so the app sees
    only its own backup files. Upload the same JSON the current backup
    creates.
  - Adds the `INTERNET` permission. Update the privacy policy and the Play
    Data safety answers: the data is stored in the user's own Drive, not
    collected by the developer.

### 7. Statement the vendor can confirm

- **What:** A clean month statement, as PDF or image, listing each day's
  quantity, for the vendor to check and confirm before payment.
- **Why:** It settles "milk did come that day" arguments before money
  changes hands.
- **How:** Start as a shareable day-by-day statement built from the PDF bill
  code. Vendor confirmation inside the app would need a server, so leave
  that for later.

## Smaller improvements

- On the Reports screen, the "Share on WhatsApp" button label is cut off on
  narrow phones. Shorten it or stack the two buttons.
- Show the UPI reference number more clearly in payment history.
- Let the person pick which vendor is shown first on Home.
