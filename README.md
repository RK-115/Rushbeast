# Rushbeast

Race through six floating sectors, dash through coral blocks, and steer through elemental gates to evolve. The order matters. Ember followed by Volt creates Arcjaw, while Volt followed by Ember creates Comet Fang.

## Play in Roblox Studio

1. Download or clone this repository. Install Python 3.10+ and Roblox Studio.
2. Run `python build.py` from the repository root.
3. Open `Rushbeast-Summit.rbxlx` in Studio and press **F5**. The course appears when Play starts.

Steer with **A/D**, dash with **Shift**, jump with **Space** and activate your power with **E**. Press **H** to check your island and **Q** to pause. See [the play guide](PLAY.md) for details.

## Prototype status

The Summit build includes 13 creature forms, six themed sectors, chain scoring and a trail shop. Coins, discoveries and purchases last for the current session. Mobile controls and multiplayer still need more playtesting.

## Verify the build

Run `python verify_build.py` to package a temporary place and check its embedded scripts against the Luau source. Test gameplay separately in Studio. Keep edits in the source files because rebuilding replaces the generated place.
