# 7PegPuzzles quality audit

## Baseline and changes

- [iPhone Home before the changes](Home-iPhone-en-US.png) is an en-US frame from the prior silent simulator recording after a real solve and relaunch. It shows 1 of 112 solved, two earned stars and Puzzle 2 unlocked.
- The workshop index now has a selected instrument and its available objectives above the optical instrument grid. Instrument cards carry the profile of their mechanic, its material, and its unlock requirement. The compact screen reserves space for the native bottom dock.
- The workbench adds a brief glass flash at the exact simulated impact. Five original audio cues mark release, impact, portal, miss and capture. The two-note capture cue provides the musical resolution. Settings can mute effects, and ambient playback respects the device's silent switch. The [sound sampler](Workbench-Sound-Sampler.wav) combines the packaged WAVs at review intervals.
- Semantic checks covered representative introduction copy, workshop rules and timing or number labels across the Tier-1 set. Updated the double-bounce and grazing terminology in Danish, Finnish, Dutch and Norwegian. The main English screen now labels the solved counter in title case.

## Verified artifacts

- The final device build passed. The [compiled resource audit](../TierLocalization.json) found the same 116 keys and stable bank of 112 circuits in all 23 packaged locales. Matching English literals in translated locales are limited to explicitly listed shared terms such as *OK*, *Widgets*, *Tangent* and the canonical title.
- [Eight host tests](HostTests.log) passed using the built app's resources. They include deterministic peg-impact indices on all 112 boards, calendar and archive behavior, audio-setting persistence and language resolution.
- The [earlier simulator review](../OpticalReview/Overview.png) and [intro recording](../OpticalReview/Onboarding.mp4) cover the en-US journey, the live-angle handoff and reverse morph. The previous iPhone and iPad runs also produced [German](../OpticalReview/iPhone/18-german-de-DE.png) and [Japanese](../OpticalReview/iPad/19-japanese-ja-JP.png) gameplay captures.

## New iPhone journey

The silent iPhone 18 Pro run passed the button-only solution, saved progress after relaunch, scrolling to the last optical instrument, selecting Combinations, the progress chart and the weekly tournament. The last instrument was tappable and completely above the tab bar. See the [map capture](Workshop-map-iPhone-en-US.png) and `QA/Workshop-QualityBaseline-iPhone.XMZnhn/Summary.json`. The external shared capture stage ran first inside the same disposable-device script and found all nine requested captures already present.

[Recorded cue events](BenchSoundEvents.jsonl) show launch, miss, launch, peg contact and capture in the actual puzzle run. The [offline mix](Workbench-QA-mix.wav) uses the recorded event times. Simulator output stayed silent and the packaged portal cue is available in the separate audition sampler. Physical output and the device's silent switch were outside this runtime check.

The focused follow-up passed after the opaque dock backdrop was added. Both [Home after a saved solve](Home-iPhone-en-US-updated.png) and the [scrolled instrument map](Workshop-map-iPhone-en-US.png) were recaptured and visually checked. No cards show through the dock, and the Combinations instrument remains visible and tappable above it. The final run is `QA/Workshop-QualityDock-iPhone.zChNb2/Summary.json`. The final simulator bundle passed the 23-locale audit again.

The new map and effects received fresh iPhone coverage. The earlier iPad, international screenshots and onboarding recording remain the evidence for those paths. Sound playback on a physical device and the portal cue during a live portal shot remain unchecked.
