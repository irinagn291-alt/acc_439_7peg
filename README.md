# 7PegPuzzles

Native offline physics puzzles for iPhone and iPad. Open `PegPuzzle.xcodeproj` and select the shared `LilacArc` scheme. The minimum deployment target is iOS 17.4.

The workshop index uses circuit diagrams for the seven mechanics. The dark optical bench pairs glass pegs with a touch-adjustable angle scale. Amber dashes show the previous shot, the solid teal beam shows the current trajectory, and a white marker shows where they diverge.

On first launch the introduction morphs a crystal peg into a beam and then an angle scale. The last scene passes the angle directly to Puzzle 1. It can be skipped, replayed in Settings, or navigated with buttons. With Reduce Motion enabled, pages switch without contour animation.

The app includes 112 distinct circuits across seven workshops with 16 puzzles each. The 64 original circuit IDs retain their geometry, saved best ratings and unlocked hints. Drag the angle scale, use the ±10° and ±0.5° buttons, or aim directly on the field. The same solver drives launches, previews and hints. After a miss, the ball’s closest approach is marked. Choose Aim again to compare the previous shot with your current aim and see where the paths first diverge.

Progress shows distance to the ring centre for the 12 most recent first shots and a medal for solving seven different puzzles without revealing their hints. The weekly tournament opens a set of seven puzzles every local Monday and tracks your best result for each puzzle that week. Rankings within a personal result use puzzles solved, then stars, then fewest shots. Your normal puzzle progress, daily results and tournament results all persist locally.

Daily puzzles keep the original device-local Gregorian schedule. The date at which a daily puzzle was opened determines which day receives the result. Home Screen and Lock Screen widgets show progress or open the daily puzzle. An optional local notification can remind you at 09:00.

US English is the base and fallback. The full Tier-1 set is en-US, en-GB, en-CA, fr-CA, en-AU, de-DE, fr-FR, it-IT, nl-NL, ja-JP, ko-KR, sv-SE, da-DK, nb-NO and fi-FI. Traditional Chinese, Saudi Arabic, Spanish and Brazilian Portuguese are also complete. The selected language controls names, workshop rules and regional formats. The puzzle IDs and geometry are shared by every language.

Regenerate the deterministic bank with `python3 Tools/make_circuits.py` and run the static checks with `python3 Tools/audit.py`. Run `Tools/qa_foreground.sh` through the factory simulator pool. The script exports test results and images to `QA/`. See `REPORT.md` for current acceptance evidence. The ZIP files and original device archive in this folder are historical Peg Puzzle builds.
