# CarBell Mobile Design — Image Generation Prompts

These are the exact prompts used to generate the six visual design boards.

## 01 — Authentication and onboarding

```text
Use case: ui-mockup
Asset type: CarBell Android mobile app UX board 1 of 6 — authentication and onboarding
Primary request: Create a polished high-fidelity landscape presentation board showing four separate Android phone screens at equal size: 1) splash, 2) welcome/onboarding, 3) sign in, 4) create account.
Brand/system: CarBell is “a doorbell for your car,” private and confrontation-free. Visual language from the existing landing page: warm off-white #F7F6F2 background, white surfaces, ink #111318, electric blue #1469F6, amber #FFB340, deep navy #101724, mint success #DFF6EE. Manrope-like bold headings and DM Sans-like body. Friendly bell-in-a-blue-circle mark, spacious layout, 20–28px rounded cards/buttons, subtle borders and shadows, Android-first Material 3 ergonomics.
Screen details and exact visible copy:
1 Splash: centered CarBell mark and word “CarBell”, subtitle “A doorbell for your car”.
2 Welcome: headline “A kinder way to reach a driver”, short copy “No phone numbers. No awkward notes. Just a helpful nudge.”, illustration of car windshield QR and notification, primary “Get started”, secondary “I already have an account”.
3 Sign in: title “Welcome back”, fields “Email address”, “Password”, primary “Sign in”, text link “Create an account”; do not show social login.
4 Create account: title “Create your CarBell”, fields “Email address”, “Password”, password hint “At least 10 characters”, primary “Create account”, consent text “By continuing, you agree to our Terms and Privacy Policy.”
Composition: clean product design presentation on a pale neutral board, four straight-on Pixel-style phone frames, clearly labeled above each frame: SPLASH, WELCOME, SIGN IN, CREATE ACCOUNT.
Constraints: consistent components and spacing across screens, realistic mobile UI, legible text, no status bar clutter, no iOS styling, no free chat, no phone number, no gradients, no watermark.
```

## 02 — Home and vehicles

```text
Use case: ui-mockup
Asset type: CarBell Android mobile app UX board 2 of 6 — home and vehicles
Primary request: Create a polished high-fidelity landscape presentation board with four equal Android phone screens: 1) empty home, 2) populated home, 3) add vehicle, 4) vehicle detail.
Brand/system: warm off-white #F7F6F2, white cards, ink #111318, electric blue #1469F6, amber #FFB340, deep navy #101724, mint #DFF6EE. Bold Manrope-like headlines, DM Sans-like body, bell-in-blue-circle logo, soft rounded cards, privacy-first calm tone, Android Material 3 ergonomics.
Exact screen content:
1 HOME — EMPTY: top greeting “Good morning”, title “Your vehicles”, friendly empty illustration, “Add your first vehicle”, body “Create a vehicle, then place its CarBell QR inside the windshield.”, primary “Add vehicle”. Bottom navigation Home selected, Requests, Activity, Settings.
2 HOME — ACTIVE: greeting “Good morning”, notification bell, title “Your vehicles”, two vehicle cards “Family car” with “Toyota Corolla” and blue Active QR badge, “City car” with “QR not set up”; compact “Recent activity” item “Someone requested that you move Family car”; floating or prominent add button.
3 ADD VEHICLE: app bar “Add vehicle”, fields “Vehicle nickname” with “Family car”, “Make (optional)” with “Toyota”, “Model (optional)” with “Corolla”, helpful privacy note “Only you can see these details.”, primary “Save vehicle”.
4 VEHICLE DETAIL: app bar “Family car”, vehicle summary “Toyota Corolla”, active QR card with status “Active”, buttons “Show QR” and “Replace”, stats “3 requests” and “Last activity 2h ago”, menu actions “Edit details”, “View timeline”, “Archive vehicle”.
Composition: pale presentation board, four straight-on Pixel-style phone frames labeled HOME EMPTY, HOME ACTIVE, ADD VEHICLE, VEHICLE DETAIL.
Constraints: coherent reusable design system, legible text, no license plate, no owner PII, no free chat, no maps, no gradients, no watermark.
```

## 03 — QR lifecycle

```text
Use case: ui-mockup
Asset type: CarBell Android mobile app UX board 3 of 6 — QR lifecycle
Primary request: Create a polished high-fidelity landscape presentation board with four equal Android phone screens: 1) QR setup, 2) active QR management, 3) fullscreen QR, 4) QR history and replacement confirmation.
Brand/system: warm off-white #F7F6F2, white cards, ink #111318, electric blue #1469F6, amber #FFB340, deep navy #101724, mint #DFF6EE. Bold Manrope-like headings, DM Sans-like body, rounded Material 3 components.
Exact screens:
1 QR SETUP: app bar “Set up CarBell QR”, simple windshield sticker illustration, steps “Generate your QR”, “Print or display it”, “Place it inside the windshield”, primary “Generate QR”, safety note “Your identity and contact details stay hidden.”
2 ACTIVE QR: title “Your CarBell QR”, vehicle pill “Family car”, status pill “Active”, large QR preview card, buttons “View full screen” and “Save for printing”, secondary actions “Replace QR” and “Deactivate”; note “Only the newest QR works.”
3 FULLSCREEN QR: mostly white full-screen display, large crisp QR placeholder, CarBell mark, exact text “Ring my CarBell” and “Scan to notify the driver”, vehicle shown only to owner in small text “Family car”, close button.
4 HISTORY: title “QR history”, timeline rows “Active — Today”, “Replaced — 12 Sep”, “Deactivated — 03 Aug”; overlay bottom confirmation sheet titled “Replace this QR?” with body “The current QR will stop working immediately. A new QR will be created.” buttons “Replace QR” and “Keep current”.
Composition: four straight-on Pixel-style phone frames on pale neutral presentation board, labels QR SETUP, ACTIVE QR, FULLSCREEN, HISTORY + CONFIRM.
Constraints: QR graphics can be clean placeholders but visibly QR-like, consistent design, legible text, no raw token strings, no personal data, no gradients, no watermark.
```

## 04 — Contact requests

```text
Use case: ui-mockup
Asset type: CarBell Android mobile app UX board 4 of 6 — contact requests
Primary request: Create a polished high-fidelity landscape presentation board with four equal Android phone screens: 1) owner requests inbox, 2) pending request detail, 3) response selection, 4) completed/expired states.
Brand/system: warm off-white #F7F6F2, white cards, ink #111318, electric blue #1469F6, amber #FFB340, deep navy #101724, mint #DFF6EE. Bold Manrope-like headings, DM Sans-like body, rounded Android Material 3 components, calm non-confrontational voice.
Exact screen content:
1 REQUESTS: app bar “Requests”, tabs “Active” and “History”; active card with amber dot, “Please move your vehicle”, “Family car”, “2 min ago”, status “Waiting for you”; second history card “Your lights appear to be on”, “City car”, “Yesterday”, status “Resolved”. Bottom navigation Requests selected.
2 REQUEST DETAIL: title “Someone needs your attention”, reason card “Please move your vehicle”, vehicle “Family car”, timestamp “Received 2 minutes ago”, expiry bar “Expires in 18 min”, privacy note “The sender cannot see your identity or contact details.”, primary “Respond”.
3 RESPONSE SHEET: same request dimmed behind an Android bottom sheet titled “Choose a reply”, large options “On my way”, “Resolved”, “Unable to respond”, “This is not my vehicle”; no text field.
4 OUTCOMES: split the screen vertically into two polished state examples: upper mint success “Reply sent” with “On my way” and text “The sender will see your response.”; lower muted expired card “Request expired” with “This request closed without a response.”
Composition: four straight-on Pixel-style phone frames labeled REQUESTS, REQUEST DETAIL, RESPONSE OPTIONS, OUTCOMES.
Constraints: predefined replies only, absolutely no message composer, no phone/call button, no maps, no sender identity, legible text, no gradients, no watermark.
```

## 05 — Activity, settings, and account

```text
Use case: ui-mockup
Asset type: CarBell Android mobile app UX board 5 of 6 — activity, settings, and account
Primary request: Create a polished high-fidelity landscape presentation board with four equal Android phone screens: 1) activity timeline, 2) settings, 3) notification devices, 4) account and security with sign-out confirmation.
Brand/system: warm off-white #F7F6F2, white cards, ink #111318, electric blue #1469F6, amber #FFB340, deep navy #101724, mint #DFF6EE. Bold Manrope-like headings, DM Sans-like body, rounded Android Material 3 components, privacy-first calm tone.
Exact screens:
1 ACTIVITY: title “Activity”, filter chips “All”, “Requests”, “QR”, “Account”; clean chronological timeline with these readable sentence events: “Someone requested that you move ‘Family car’.”, “You responded ‘On my way’ to a request for ‘Family car’.”, “The QR code for ‘Family car’ was replaced.”, “Your CarBell account was created.” Bottom navigation Activity selected.
2 SETTINGS: title “Settings”; grouped rows “Account”, “Notification devices”, “Privacy & security”, “Help”, “About CarBell”; separate “Sign out” action; bottom navigation Settings selected.
3 DEVICES: app bar “Notification devices”; current device card “Pixel 9” and badge “This device”, status “Push notifications enabled”, toggle on; second device “Android device”, “Last active 12 Sep”, status “Inactive”; explanatory note “Devices receive alerts for new CarBell requests.”
4 ACCOUNT & SECURITY: app bar “Account & security”; masked email “a•••@example.com”; section “Signed-in sessions”, current session “Pixel 9 · This device”; button “Log out all devices”; dimmed background with Android bottom confirmation sheet titled “Sign out?” text “You’ll need to sign in again to manage your vehicles.” buttons “Sign out” and “Cancel”.
Composition: pale neutral presentation board, four straight-on Pixel-style frames labeled ACTIVITY, SETTINGS, DEVICES, ACCOUNT + SIGN OUT.
Constraints: coherent components and four-item bottom navigation Home, Requests, Activity, Settings whenever shown; legible text; no editing audit history; no exposed sensitive tokens; no gradients; no watermark.
```

## 06 — Public scanner

```text
Use case: ui-mockup
Asset type: CarBell mobile web UX board 6 of 6 — public QR scanner journey
Primary request: Create a polished high-fidelity landscape presentation board with four equal mobile browser screens for a person who scans a CarBell windshield QR without installing the app: 1) validating QR, 2) choose reason, 3) request sent and polling, 4) owner response and expiry outcomes.
Brand/system: warm off-white #F7F6F2, white cards, ink #111318, electric blue #1469F6, amber #FFB340, deep navy #101724, mint #DFF6EE. Bold Manrope-like headings, DM Sans-like body, bell-in-blue-circle mark, soft rounded mobile web cards, calm helpful tone.
Exact screens:
1 VALIDATING: small browser top bar, CarBell mark, centered progress indicator, title “Checking this CarBell QR”, text “This only takes a moment.” and privacy reassurance “No app or sign-in needed.”
2 CHOOSE REASON: CarBell header; title “What should the driver know?” helper “Choose one helpful alert.” five large radio-style cards: “Please move your vehicle”, “Your lights appear to be on”, “A window appears to be open”, “Your vehicle alarm is sounding”, “Possible vehicle damage was noticed”; sticky primary button “Notify driver”. Show no owner name, vehicle nickname, email, phone, plate, or location.
3 REQUEST SENT: mint success icon, title “Your request was sent”, text “The vehicle owner has been notified.” status card “Waiting for a response”, timer “Expires in 20 minutes”, subtle progress/polling indicator, note “Keep this page open to see their reply.”
4 OUTCOMES: vertically show two clear state cards on one screen: mint success “The owner replied” with large predefined reply “On my way” and text “Thanks for helping.”; muted lower state “Request expired” with text “This request closed without a response. You can scan the QR again if needed.”
Composition: pale presentation board with four straight-on Pixel-style mobile browser frames labeled VALIDATING, CHOOSE REASON, REQUEST SENT, RESPONSE + EXPIRED.
Constraints: public minimal-data contract; no owner identity, no vehicle details, no free-text chat, no phone/call button, no map or GPS, no app-install gate, no gradients, no watermark; make all copy legible.
```

