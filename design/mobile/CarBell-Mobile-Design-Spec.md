# CarBell Mobile Product Design Specification

Status: Complete design draft for review before implementation  
Platforms: Android owner app (Flutter) and responsive public scanner web flow  
Design source of truth: this document. The visual boards establish look and feel; the exact copy, navigation, behavior, and state rules below take precedence.

## 1. Product promise

CarBell is a private, confrontation-free doorbell for a parked car. A passerby scans a QR code and sends one predefined, helpful alert. The owner receives it and may return one predefined response. Neither party sees the other's identity, phone number, email address, location, or a free-text chat field.

## 2. Design principles

1. **Calm before urgent.** Use direct, neutral language and restrained color. Amber communicates attention, not danger.
2. **Privacy is visible.** Explain what remains hidden at the exact moment a user may hesitate.
3. **One primary action.** Every screen has one obvious next step.
4. **No conversational ambiguity.** Reasons and replies are selected from backend-provided catalogs; there is no free-text messaging.
5. **Status is never color-only.** Every state includes an icon and a text label.
6. **Owner and scanner boundaries stay strict.** Vehicle nicknames and account information never appear in the public experience.

## 3. Visual system

### Color tokens

| Token | Value | Use |
|---|---:|---|
| `surface.canvas` | `#F7F6F2` | Warm app background |
| `surface.card` | `#FFFFFF` | Cards, sheets, inputs |
| `text.primary` | `#111318` | Headings and primary copy |
| `text.secondary` | `#526078` | Supporting copy |
| `brand.primary` | `#1469F6` | Primary actions and active navigation |
| `brand.amber` | `#FFB340` | Pending requests and attention |
| `brand.navy` | `#101724` | Strong contrast surfaces |
| `state.success.bg` | `#DFF6EE` | Completed and active-success surfaces |
| `state.success.fg` | `#168664` | Success text/icons |
| `state.danger` | `#D83A3A` | Destructive actions only |
| `border.subtle` | `#E6E9EF` | Dividers and card outlines |

All foreground/background pairs must meet WCAG AA. Do not use gradients in the product UI.

### Type

- Display and headings: Manrope, 700–800 weight.
- Body, labels, and controls: DM Sans, 400–700 weight.
- Minimum body size: 16sp. Supporting text may use 14sp when contrast is AA.
- Use sentence case. Avoid all caps inside the actual app.

### Shape, spacing, and elevation

- 4dp spacing grid; common gaps are 8, 12, 16, 24, and 32dp.
- Page horizontal padding: 20dp. Minimum touch target: 48×48dp.
- Cards: 20dp radius. Buttons and fields: 16dp radius. Bottom sheets: 28dp top radius.
- Prefer borders and surface contrast over heavy shadows.
- Respect Android safe areas, font scaling, and keyboard insets.

### Iconography

Use a single rounded-outline icon family. The CarBell mark is a white bell in a blue circle with two amber ring marks. Icons reinforce labels; they do not replace essential text.

## 4. Information architecture

### Owner app navigation

After authentication, the persistent bottom navigation has exactly four destinations:

1. **Home** — vehicles and recent activity
2. **Requests** — active requests and request history
3. **Activity** — account-wide audit timeline
4. **Settings** — account, devices, privacy, help, and version

Vehicle, QR, request-detail, and account-detail screens are pushed routes and do not invent extra bottom-navigation destinations.

### Public scanner navigation

The public experience is a stateless mobile web journey reached from a QR URL:

`Validate QR → Choose reason → Confirm/send → Poll status → Response or expiry`

It requires no app installation and no sign-in. Back navigation must never reveal owner data or allow accidental duplicate submissions.

## 5. Screen inventory and behavior

### Authentication and onboarding

| ID | Screen | Required content and behavior |
|---|---|---|
| AUTH-01 | Splash | CarBell mark, name, and “A doorbell for your car.” Route from stored session state; do not linger longer than needed. |
| AUTH-02 | Welcome | “A kinder way to reach a driver”, privacy summary, **Get started**, and **I already have an account**. |
| AUTH-03 | Sign in | Email, password, show/hide password, inline validation, submitting and authentication-error states. Primary: **Sign in**. |
| AUTH-04 | Create account | Email, password, password requirements, terms/privacy links, inline validation, duplicate-account error, and submitting state. Primary: **Create account**. |
| AUTH-05 | Session recovery | Full-screen lightweight progress while a refresh token is checked. On failure, return to Sign in with “Your session has expired. Please sign in again.” |

Forgot-password and social sign-in are excluded until supported by the backend.

![Authentication and onboarding](./01-auth-onboarding.png)

### Home and vehicles

| ID | Screen | Required content and behavior |
|---|---|---|
| HOME-01 | Empty home | Friendly vehicle illustration, setup explanation, and **Add vehicle**. |
| HOME-02 | Populated home | Vehicle cards with nickname, optional make/model, QR status, recent activity preview, notification entry point, and **Add** action. |
| HOME-03 | Loading/error/offline | Skeleton cards while loading; retry card on server error; cached content plus offline banner when available. |
| VEH-01 | Add vehicle | Required nickname; optional make and model; private-data reassurance; validation and saving state. |
| VEH-02 | Vehicle detail | Owner-only vehicle summary, active QR state, request count, last activity, and actions for QR, edit, timeline, and archive. |
| VEH-03 | Edit vehicle | Same fields as add, prefilled; unsaved-change guard; saving and conflict states. |
| VEH-04 | Archive confirmation | Explain that the vehicle leaves active lists and its QR stops accepting new requests. Destructive **Archive vehicle** plus **Cancel**. |
| VEH-05 | Archived result | Success acknowledgement, then return to Home. If archived history remains visible, it is read-only. |

![Home and vehicles](./02-home-vehicles.png)

### QR lifecycle

| ID | Screen | Required content and behavior |
|---|---|---|
| QR-01 | QR setup | Three-step explanation, privacy note, and **Generate QR**. |
| QR-02 | Active QR | Active status, QR preview, **View full screen**, **Save for printing**, **Replace QR**, and **Deactivate**. Never display the raw token. |
| QR-03 | Full-screen QR | High-contrast QR, CarBell mark, “Ring my CarBell”, and “Scan to notify the driver”. Keep screen awake while open when supported. |
| QR-04 | QR history | Cursor-paginated active/replaced/deactivated entries with timestamps. No raw tokens. |
| QR-05 | Replace confirmation | Warn that the current QR stops immediately. **Replace QR** is destructive; prevent double submission. |
| QR-06 | Deactivate confirmation | Explain that scanning will no longer work until a new QR is generated. |
| QR-07 | Save/share result | Android share/save sheet entry; show a printable, branded QR asset and success/failure feedback. |
| QR-08 | QR conflict | If another operation changed the active QR, refresh and say “Your QR changed on another device.” |

![QR lifecycle](./03-qr-lifecycle.png)

### Owner requests

| ID | Screen | Required content and behavior |
|---|---|---|
| REQ-01 | Active inbox | Active tab with pending cards, reason, owner-only vehicle nickname, received time, and remaining time. |
| REQ-02 | Request history | Completed and expired requests; cursor pagination; empty and loading states. |
| REQ-03 | Pending detail | Reason, vehicle, received time, expiry countdown, privacy message, and **Respond**. |
| REQ-04 | Response sheet | Backend-supported responses only: **On my way**, **Resolved**, **Unable to respond**, **This is not my vehicle**. No text input. |
| REQ-05 | Responded detail | Selected response, sent time, completed status, and read-only timeline. |
| REQ-06 | Expired detail | “Request expired” and “This request closed without a response.” Disable Respond. |
| REQ-07 | Response race/conflict | If expired or answered elsewhere, dismiss the sheet, refresh the request, and explain the current state. |
| REQ-08 | Empty inbox | “No active requests” with reassuring copy; do not make an empty inbox look like an error. |

![Contact requests](./04-contact-requests.png)

### Activity, settings, and account

| ID | Screen | Required content and behavior |
|---|---|---|
| ACT-01 | Activity | Cursor-paginated, human-readable events with All/Requests/QR/Account filters. Audit events are read-only. |
| ACT-02 | Vehicle timeline | Same event component, scoped to one vehicle, opened from Vehicle detail. |
| ACT-03 | Activity empty/error | Neutral empty state for a new account; retry state that never fabricates events. |
| SET-01 | Settings | Account, Notification devices, Privacy & security, Help, About CarBell/version, and Sign out. |
| SET-02 | Notification devices | Current-device badge, push permission/status, registered devices, last active time, and inactive state. |
| SET-03 | Account & security | Masked email, signed-in sessions where available, and **Log out all devices**. |
| SET-04 | Sign-out confirmation | “You’ll need to sign in again to manage your vehicles.” Confirm and cancel. |
| SET-05 | Push permission education | Pre-permission rationale before the Android system prompt. If denied, show **Open settings** without nagging. |
| SET-06 | About/help | App version, API environment only in non-production builds, privacy policy, terms, and support link. |

Activity sentences use the safe text returned by the backend, such as:

- “Your CarBell account was created.”
- “You added the vehicle ‘Family car’.”
- “The QR code for ‘Family car’ was generated.”
- “Someone requested that you move ‘Family car’.”
- “You responded ‘On my way’ to a request for ‘Family car’.”
- “The QR code for ‘Family car’ was replaced.”

![Activity and settings](./05-activity-settings.png)

### Public scanner web journey

| ID | Screen | Required content and behavior |
|---|---|---|
| PUB-01 | Validate QR | “Checking this CarBell QR”, progress, “No app or sign-in needed.” Do not flash internal errors. |
| PUB-02 | Invalid/revoked QR | “This CarBell QR is no longer active.” Offer **Scan another QR** only when browser capabilities allow it; otherwise explain how to retry. |
| PUB-03 | Choose reason | Render the reason catalog from the public QR response. One selection is required. No owner or vehicle details. |
| PUB-04 | Confirm/send | Brief confirmation of the selected reason with **Notify driver** and **Go back**; disable double tap while submitting. |
| PUB-05 | Sent/polling | Success, expiry time, “Waiting for a response”, and quiet polling. Persist request ID and poll token only for this browser journey. |
| PUB-06 | Owner responded | “The owner replied”, backend-provided predefined response, and “Thanks for helping.” Stop polling. |
| PUB-07 | Expired | “Request expired” and safe retry guidance. Stop polling and discard the poll credential. |
| PUB-08 | Duplicate suppressed | “A similar request was already sent recently. The owner has been notified.” Rejoin the existing safe status flow only when the API provides valid polling credentials. |
| PUB-09 | Rate limited | “Too many requests were sent from this connection. Please wait and try again.” Respect Retry-After. |
| PUB-10 | Offline/poll error | Preserve the pending view, show a compact connection banner, and retry with backoff. Do not imply the owner has responded. |
| PUB-11 | Generic failure | “We couldn’t send this request.” Include **Try again** only for retryable errors and never expose correlation IDs as public-facing primary text. |

![Public scanner journey](./06-public-scanner.png)

## 6. Backend-driven option registry

The app must render server display text and send the corresponding stable code. The following current values are design fixtures, not independently hard-coded business rules.

### Contact reasons

| Code | Display text |
|---|---|
| `blocking_vehicle` | Please move your vehicle |
| `lights_on` | Your lights appear to be on |
| `window_open` | A window appears to be open |
| `alarm_sounding` | Your vehicle alarm is sounding |
| `vehicle_damage` | Possible vehicle damage was noticed |

### Owner responses

| Code | Display text |
|---|---|
| `on_my_way` | On my way |
| `resolved` | Resolved |
| `unable_to_respond` | Unable to respond |
| `not_my_vehicle` | This is not my vehicle |

## 7. Reusable component inventory

- CarBell app bar and public web header
- Four-destination owner bottom navigation
- Primary, secondary, quiet, and destructive buttons
- Text field with label, hint, validation, password reveal, and disabled/loading states
- Vehicle card and compact vehicle identity row
- QR status card, QR display card, and QR history row
- Request card, expiry meter, reason selector, and response option row
- Human-readable activity timeline item
- Status pill for Active, Pending, Responded, Resolved, Expired, Inactive, and Archived
- Privacy reassurance banner
- Inline error/retry card and offline banner
- Empty-state panel
- Confirmation bottom sheet
- Skeleton loaders that preserve final layout
- Toast/snackbar for short noncritical feedback

## 8. State and interaction rules

- Every network action has idle, submitting, success, retryable error, and terminal error behavior.
- Disable repeated submission while a request is in flight. Backend idempotency remains authoritative.
- Expiry timers derive from server timestamps and `TimeProvider` semantics, not a locally invented duration.
- Refresh state when the app resumes, a push notification opens a request, or a mutation returns a conflict.
- Push notification deep links open REQ-03, REQ-05, or REQ-06 based on current server state.
- Redact tokens, authorization headers, and owner PII from visible errors and diagnostic UI.
- Destructive actions always use an explicit confirmation and a visually distinct action.
- Timeline text is read-only and server-shaped; the client may localize presentation but must not change event meaning.

## 9. Accessibility and device behavior

- WCAG AA contrast, 48dp touch targets, semantic labels, and logical TalkBack order are release requirements.
- Support Android font scaling through at least 200% without clipping critical actions.
- Do not encode status using color alone.
- QR screens should allow screen brightness enhancement and prevent sleep only while visible.
- Countdown announcements must not update accessibility focus every second; present rounded minute changes.
- Support narrow phones down to 320 logical pixels and landscape for the full-screen QR.
- Respect reduced-motion preferences.

## 10. Motion

- Use 150–250ms Material motion for navigation, sheets, and status changes.
- The scanner polling indicator may animate gently; it must not look like repeated submission.
- Celebrate successful send/response with a single restrained check animation, not confetti.
- Avoid animation on urgent content that delays reading or interaction.

## 11. Implementation handoff order

1. Build tokens, typography, app shell, navigation, buttons, fields, cards, banners, sheets, and state components.
2. Implement authentication/session restoration.
3. Implement vehicles and the full QR lifecycle.
4. Implement request inbox/detail/response plus push deep links.
5. Implement activity and settings/device registration.
6. Build the public scanner web journey from the same token and copy system.
7. Add all loading, empty, offline, conflict, duplicate, rate-limit, invalid-token, and expiry states.
8. Run accessibility, small-device, long-text, dark-system-bar, and physical-device checks before visual polish is considered complete.

## 12. Explicitly out of scope for MVP

- Free-text chat
- Phone calls or revealing a phone number
- Owner/scanner identity exchange
- GPS, maps, or live location
- Photos or file attachments
- AI-generated replies
- Social sign-in
- Forgot-password until a backend recovery flow exists
- Editing or deleting audit history
