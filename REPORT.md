# 7PegPuzzles acceptance report

## Product

- The bank includes 112 unique circuits across seven workshops, with 16 in each. The 64 original IDs, board geometry and known angles carry forward. The same engine drives play, hints and previews.
- The optical workbench has etched scales, glass pegs and seven workshop materials. The angle dial moves under the finger, and buttons adjust the same value in 10° and 0.5° steps. The amber dashed beam shows the previous shot, the solid teal beam shows the current path, and the white marker shows where they split. A miss shows the closest approach to the ring on the same board.
- Progress shows the 12 most recent first shots and a medal for seven puzzles solved without revealing their hints. The personal tournament runs Monday to Sunday with one circuit per workshop. Daily puzzles retain their original local calendar rotation and results survive day changes or relaunch.
- The introduction morphs a glass peg into the beam and then an angle scale. The contour and colors track a swipe in either direction. Buttons also move between scenes, and Reduce Motion switches scenes without contour animation. The final dial passes its selected angle to Puzzle 1. Skipping and completing are remembered. Settings can replay the introduction.
- The runtime uses US English for the base and fallback and follows the preferred device language by default. The 15 Tier‑1 variants, Traditional Chinese and Saudi Arabic are available, alongside Spanish and Brazilian Portuguese. Shared English and French translations retain relevant regional wording and number/date formats. The game has no user-written content to translate. One ID bank supplies the same 112 puzzles in every language; the seven workshop titles and rules are localized.

## Build and static checks

- The same Swift physics engine solved all 112 circuits at three-star precision twice with identical trajectories. The proof records each circuit and angle in `QA/WorkshopPhysicsProof.json`. Legacy archive, date-rollover, weekly-score, chart and medal tests also passed.
- All eight host XCTest cases passed using the production Swift engine and the resources copied from the built device app. The standalone resolver also passed all 15 Tier-1 variants, 10 aliases, five unsupported inputs, both Canadian language variants and a missing preference. See `QA/TierHostTests.log` and `QA/LanguageResolver.json`.
- Xcode 27.2 built the iPhone and iPad app and its WidgetKit extension. `QA/TierLocalization.json` records 115 compiled keys, 14 workshop title and rule strings, and all 112 shared puzzle IDs in each of 23 packaged locales. `QA/CanonicalName.json` records the exact code points and name in each compiled `InfoPlist.strings`. The app and widget use `7PegPuzzles`, including the native launch storyboard, map, introduction, settings, widgets and daily notification title. The project has no watchOS target.
- The app identity remains `com.pegpuzzle.app` on Scratch account `acc_439`, request `#743489`. The original icon files match the archived copies byte for byte.

## Simulator history

- Earlier pooled iPhone and iPad runs verified the button-only solution, date rollover, saved progress, chart, tournament and landscape access. The first iPad run caught swapped Arabic and Traditional Chinese resource folders and an XCTest locator that expected an iPhone-style tab bar. The focused repeat passed after those fixes. The earlier iPhone run passed 10 of 10. These runs precede the optical redesign.
- The optical build uses the same silent QA pool. Its iPhone and iPad runs include the normal US English flow, hardware-independent angle buttons, landscape at maximum text size, Arabic, Traditional Chinese, German, Japanese, unsupported-language fallback, the introduction handoff and persisted skip, and exact brand labels.

## Current simulator results

| Simulator | Full run | Focused repeat |
| --- | --- | --- |
| iPhone 18 Pro, iOS 27.2 | 15 passed, one failed | The maximum-text landscape scenario passed after the angle buttons moved ahead of the readout in the control pane. |
| iPad Pro 13-inch (M5), iOS 27.2 | 15 passed, one failed | The main journey passed after the whole Weekly Tournament row became a tap target. |

Both devices verified the button-only solution, calendar rollover with saved progress, the localized German and Japanese workbench, US English fallback, the Arabic and Traditional Chinese screens, introduction gestures and button navigation, angle handoff, skip persistence, landscape access, and branding in Settings and the widget preview. The compiled final simulator app and widget passed the 23-locale parity and name audit.

The US English [overview](QA/OpticalReview/Overview.png) shows the workshop index, a missed shot, a live trajectory comparison and a completed puzzle on both devices. The [introduction recording](QA/OpticalReview/Onboarding.mp4) comes from the iPhone run and includes the slow reverse swipe. Separate captures show the [native launch label](QA/OpticalReview/iPhone/00-native-launch.png), [German workbench](QA/OpticalReview/iPhone/18-german-de-DE.png), and [Japanese workbench](QA/OpticalReview/iPad/19-japanese-ja-JP.png).

The full summaries are in `QA/Workshop-Optical-iPhone.vJJiE5/` and `QA/Workshop-Optical-iPad.5dtzzr/`. The focused summaries are in `QA/Workshop-Optical-iPhone-retry.fohyTL/` and `QA/Workshop-Optical-iPad-retry.kdS0x8/`.

### Verification limits

The runs used iOS 27.2 simulators. The compiled resources cover every locale, while real screen captures cover US English, German, Japanese, Saudi Arabic and Traditional Chinese. Reduce Motion enabled in device settings, the SpringBoard icon label, an installed Home Screen widget, delivery of the scheduled OS notification and physical devices were outside the runtime checks. The widget and launcher name were validated in the compiled resources, with additional on-screen checks of the app's widget preview and launch screen.
