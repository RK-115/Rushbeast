# Rushbeast • Rally

[Play the private beta](https://www.roblox.com/games/80749429289746) on your phone, tablet or computer with the Roblox account that published the game. Your laptop can be off. On your phone, touch an open part of the race screen and drag left or right. Stop dragging or lift your finger to hold the new position. Touch down anywhere clear to make another adjustment. In the lobby, use the normal Roblox walking controls. Studio's **File → Invite early testers** can grant eligible friends play access. [Roblox explains tester eligibility](https://create.roblox.com/docs/production/publishing/publish-games-and-places#invite-early-testers).

For a local test, open **Rushbeast-Rally.rbxlx** from the Rushbeast Game folder and press Play in Roblox Studio. Studio saves last for the test server's lifetime. Local progress does not transfer to the Roblox app. Pogo and Sprout are preserved separately.

## First flight

Pogo greets you before the timer starts. Tap to skip. Gather 150 race credits, then tap Pogo to claim 500 more. You can also claim the reward later in Quests. Open Quests → Guide for a replay of Pogo's lessons.

Steer with A/D or the arrow keys. Use Shift to dash, Space to jump and E to use your current power. Use a second finger for Dash, Jump or Power. Left-handed mode swaps the action buttons to the left. The steering tip appears for the first six seconds of each mobile race. Tap Don't show again to turn it off. Restore it in My Island → Options → Steering Tip. The normal Roblox walking controls return in the plaza.

- Red gates need a dash, yellow gates need a jump and green gates need a clean line. Every two successful gates in a row raise the credit multiplier by 0.5×, up to 4× at twelve. A miss resets the streak. Banked rewards stay yours.
- Three gold bells offer an optional detour each lap. Jump or dash through one for 1,200 points, a short rush and race credits.
- The first arch gives an active power. Ember smashes walls, Volt surges and Bloom pulls sparks closer. The second gives stronger smashes, faster dash recharge or more pickup range. Pick left, middle or right at each arch.
- Open My island → Journal to pin a recipe. Quests tracks gold forms for all nine recipes. Each needs four to eight combinations. Ember then Bloom makes epic Bramblecoal. Make it five times for gold.

## Travel and training

The timer freezes at the finish. Beat the target and choose Stay, Lobby or Next. A miss gives Try again or Lobby. After Frost Peak, the advance button can purchase the speed levels needed before traveling. Each press buys one level. Speed means the account upgrade from Boosts.

| Island | Target | Speed level needed to advance |
| --- | --- | --- |
| Petal Park | 64 s | 0 |
| Frost Peak | 53 s | 3 |
| Magma Mile | 46 s | 6 |
| Jelly Reef | 40 s | 9 |
| Starfall | 35 s | Tour loops to Petal Park |

In Bag → Pets use the arrows to compare all 11 wing pets. The five training bars belong to the selected pet. Classic collection completion remains 27 items and grants Prism plus 1.5× race credits. Special pets, gold forms and timed outfits have their own unlocks. Find the new wearable perks in Bag → Looks.

## Pet plaza

Use L or Pause → Pet plaza. Walk close to a counter and press Q, use the shoulder prompt on gamepad or tap the prompt. Visit Egg garden, Training, Boutique, Closet and Gift nest. The wallet opens Boosts. I opens Bag and J opens Quests.

Select a discovered racing form in Bag → Forms or cycle it with the pet button. V mounts or dismounts, E performs a trick and R cuddles. Unlock Twirl and Star hop in Quests, then choose a trick in the trick studio. Collect all three picnic stars to unlock Puddle. The Tea Garden awards 3 credits per connected second at the starting rate. It does not change Roblox idle behavior.

The Gift nest banks one Meadow Egg per ten connected minutes, plus a Rainbow Egg every thirty minutes. At 30 minutes the total is three Meadow Eggs and one Rainbow Egg before claims or quest bonuses. The server stores time and unclaimed rewards with the profile. There is no daily streak or claim deadline.

| Egg | Choose a pet | Choose a wearable | Choose credits |
| --- | --- | --- | --- |
| Meadow | Fern | Daisy chain, +4 pickup range | 2,500 |
| Rainbow | Halo | Aurora wings, +25% race credits | 12,000 |

Each egg grants one choice. Already-owned uniques are disabled. Quest rewards include ten milestones, nine gold forms and a repeating 30-gate challenge. Every third repeating reward is a Rainbow Egg.

## Rebirth

Finish five laps since the last rebirth and buy speed level 12. Rebirth resets that level and grants a charm and an egg. The first is 2× and each later one adds 0.5×. Race movement is capped at 144 for normal pets. The tenth rebirth equips Pogo and unlocks a 216 cap. Equip Pogo and press Fly in the plaza to hover and steer. Press Land to dismount.

## Development

Edit the Luau files in this directory, then run `python build.py` and `python verify_build.py`. The generated local place and Install.command.txt contain the same 40 scripts. Copy the verified place one folder up to update the playtest file. See TEST_RESULTS.md for test coverage and limitations. The earlier Robux plan stays a proposal. No paid product is active.

## Reproduction and rollback

To test the installer, use a fresh, empty local place in Studio Edit mode. Run the contents of Install.command.txt in the Studio command bar, then press Play. For multiplayer select Server & Clients and two clients, then use Test → End Session after the run. PogoChecks.command.txt, RallyReplay.command.txt and SliderChecks.command.txt are separate tests. See [the results](TEST_RESULTS.md) before running them.

To roll back locally, open the older Rushbeast-Pogo.rbxlx from the parent folder. Rebuilding the local files does not deploy to Roblox. Keep cloud updates separate from local rollback. The beta's start place ID is 80749429289746 and the universe ID is 10797430375.
