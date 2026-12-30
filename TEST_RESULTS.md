# Rushbeast Rally test results

30 December 2026 • [Private beta](https://www.roblox.com/games/80749429289746) • Universe 10797430375 • Start place 80749429289746

## Invisible steering • 30 December 2026

The steering change replaces the visible slider. The 40 scripts in Studio and the local sources agree. The previous build is in BeforeFreeSteering/. Both phone tests used Studio in landscape with CoreUISafeInsets. Hardware latency and comfort still need a real phone check.

- Galaxy A06 (705 × 280 safe area). The initial hint appeared, timed out and reappeared at the start of lap two. Dismissing it changed Steering Tip to Off, left Control Hints enabled, and tapping Steering Tip in My Island → Options restored it. Moved the hint out of the lower thumb area and checked the layout again.
- A tap held the current position. A relative drag moved from 0 to 10.5 studs, held through Dash and release, and stayed at 10.5 when the finger landed elsewhere. The next drag moved 17 studs left to −6.5. Reversing immediately at the right edge moved from 32 to 21.5. Pausing mid-drag cleared steering. Entering the plaza enabled normal walking controls.
- iPhone 17 Pro (750 × 323 safe area). Steered with the hint visible. Tapping Don't show again hid the tip and preserved the target. Lap two started with the steering tip still off. A second touch used Dash while the first held a 20.75 stud target. Releasing and re-grabbing held that position.
- Run SliderChecks.command.txt in a fresh local Studio server for the current steering and preference tests. The historical filename remains for compatibility. Checked malformed and stale targets, keyboard takeover, limits, pause, lobby, independent preferences, duplicate dismissals and restore after a simulated reconnect. The scripted steering check reached all 168 main-trail sparks. The comparison limited to three target positions reached 150 using the same updated lateral speed. This is a scripted reachability check.
- The two-player server replay passed again with the same 2,433 packets. The earlier multiplayer desktop test below predates this input change.

## Previous touch steering update • 30 December 2026

Published the slider to the same private start place. Studio confirmed publication. Open Cloud confirmed the private audience, root place ID and mobile access. All 40 scripts in Studio match the updated local build. Its SHA-256 is `198198a4c34868d1dcc0362754640a4084938fec013b8d86700c464f4cc12546`. The previous local place and changed sources are in BeforeSlider/.

- Tested simulated touches on Galaxy A06 (705 × 338, safe area 705 × 280) and iPhone 17 Pro (750 × 381, safe area 750 × 323), both landscape with CoreUISafeInsets. Fixed a tutorial overlap on the Galaxy and retested both layouts. The Galaxy left-handed setting moved the rail and hint to the right, with actions on the left.
- Both phones reached +10.5 studs, held that position on release, accepted Dash on a second finger, reached −9.5 and returned to zero. On iPhone, a tap selected +7.5. A drag leaving the rail stopped at +32. Pausing and entering the plaza hid the slider, cleared the target and restored walking controls in the plaza. Returning to the race brought it back.
- On a fresh local Studio server, run SliderChecks.command.txt from the server command bar. It checks bounds, invalid targets, stale laps, keyboard takeover, pause and lobby. Two synthetic racers used the same target-following logic with the new steering physics. One aimed continuously, the other at the closest of −21, 0 and +21. They collected 168 and 135 of 168 main-trail sparks respectively. This isolates target precision and does not measure typical player performance.
- Re-ran RallyReplay.command.txt for two simulated racers. All assertions passed with the same totals as below. The full two-window test below predates the slider. No physical phone test. Restored Studio's original device, graphics and memory settings.

## Original build and publication

- The local place, installer, 40 Luau sources and desktop playtest copy agree. The place SHA-256 is `bb9fe4b8158fea5178c7a9b4131be45b79e8852cf56ee3c897d8f5aaeda8a806`.
- Published a fresh private experience on the owner's authorization. Reopened the cloud place in Studio, checked place version 3 and verified the normalized sources of all 40 scripts. Roblox Open Cloud reported PRIVATE with desktop, phone and tablet enabled and the same root place ID. Studio reported an automatic migration to voxel lighting. The visual multiplayer checks below used that reopened copy.
- No invitations sent, public release, Robux purchases or paid items. No live profile writes were run as part of these tests.

## Two Studio clients on one local server

Passed after freeing memory from two disconnected test servers. Started Server & Clients with one racer, then used Test → Add Clients to join the second. Both clients ran the actual Rally LocalScript. This uses Studio profiles in memory.

| Player | Petal Park lap | Seconds | Lap credits | Points |
| --- | --- | ---: | ---: | ---: |
| Player 1 | 1 | 58.20 | 1,088 | 4,950 |
| Player 2 | 1 | 58.06 | 1,088 | 4,950 |
| Player 1 | 2 | 55.81 | 1,183 | 6,950 |

- Player 2 activated Volt and claimed Pogo's 500 credits. Both finish panels held for a choice. The quest bonus showed in the wallet and stayed separate from the lap amount.
- Player 2 chose Lobby and rode Thunderwing. Player 1 independently entered the same plaza and saw the other rider. Player 2 saw Player 1 and the companion. Player 1 had 1,088 credits and Player 2 had 1,588.
- Player 1 bought Speed level 1 for 80 credits. The wallet dropped to 1,008 and the next price became 250. Player 2 still had 1,588 and a first upgrade price of 80. The local scores tab listed both racers at 4,950 points.
- Player 2 went back to the track while Player 1 stayed in the plaza. The other rider and pet disappeared from the plaza. The second lap showed separate progress markers. After Player 1 advanced to Frost Peak, Player 2 resumed the paused lap on Petal Park. Losing window focus pauses an active race.
- No game-script error surfaced in the three Studio logs. Player 2 logged a stack from Roblox's built-in ChatScript. Chat is unverified. End Session closed the temporary clients and server. Returned the Rally editor to normal Test mode.

## Repeatable server checks

The standalone local run reached 58.21 seconds, 1,088 credits and 4,950 points. Startup assertions passed. The earlier Pogo multiplayer run is separate evidence and is not counted in the Rally table.

To repeat deterministic checks, start a fresh test on **the local Rally file**. On the server side, run PogoChecks.command.txt for the existing progression suite and RallyReplay.command.txt for the two-player replay in the Studio command bar. These files are local test fixtures. They are excluded from the build. The replay embeds this version's race logic with a controlled clock, simulated players and captured packets. Recreate it when changing that logic.

- The replay passed with 2,433 client updates. The two profiles finished at 49.72 and 58.20 seconds, earning 12,367 and 1,088 credits with 58,700 and 4,950 points. The profiles kept different routes after duplicate finish requests.
- It checked peer cosmetics, purchase rejection, gift replay protection, rides, trick visibility, respawn cleanup, Pogo flight and landing, read-only visits, host departure and the returning host's balances and ownership.
- The pickup stream sent 171 identifiers. Resending every previously collected identifier on the same updates would have sent 93,858. This counts pickup IDs only. Other packet fields still contribute to network traffic.

## Remaining checks before broader access

- Play the private beta in the Roblox app on physical touch devices. Test precise drag steering, tapping near the screen edge and the transition to normal plaza movement. The previous Pogo mobile emulator results are in [Pogo's report](../Pogo/TEST_RESULTS.md).
- With an authorized tester, note one upgrade and the wallet balance in the plaza, leave the app, rejoin and verify the upgrade and balance after accounting for any offline income. Confirm the best score appears in a different server. Studio's mock store cannot establish production persistence. Leave Studio API access disabled.
- The intended game size is eight. Roblox Open Cloud currently reports a server size of 50. Rally allocates ownership slots dynamically and cycles eight gallery layouts. The two-client run does not establish performance at larger counts. Set the intended capacity before a public launch, then test with a full group.
