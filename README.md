# Ball App (Corona / Solar2D)

Simple touch soccer-style ball game built with the Corona (Solar2D) engine.

**Features**

- Tap to kick the ball away from the touch point (horizontal and vertical impulse).
- Score increments on each successful tap.
- Invisible screen walls keep the ball on-screen.
- Game Over when the ball lands on the platform; tap the ball or the Reset button to restart.

**Requirements**

- Solar2D (formerly Corona SDK) — https://solar2d.com/
- Assets: `background.png`, `platform.png`, `balloon.png` present in the project root.

**Run (Simulator)**

1. Open Solar2D Simulator.
2. Choose `File → Open` and select the project folder `Ball App` or open `main.lua`.

**Controls**

- Tap the screen near the ball to kick it away from the touch point.
- When `Game Over` appears, tap the ball or use the `Reset` button (top-left) to restart.

**Tuning**
Adjust these variables in `main.lua` to change game feel:

- `horizFactor` — horizontal impulse multiplier (default 0.018)
- `vertFactor` — vertical impulse multiplier (default 0.022)
- `maxH`, `maxV` — clamp max horizontal/vertical impulse

**Files of interest**

- `main.lua` — game logic and physics
- `background.png`, `platform.png`, `balloon.png` — image assets
- `.gitignore` — git ignore rules

**Troubleshooting**

- Crash on tap: ensure `main.lua` contains the `pushBalloon` forward declaration; the repo already includes the fix where `pushBalloon` is declared before `createBalloon()`.
- If the ball jitters after Game Over: the balloon object is removed and re-created on reset; verify `physics` is active and no duplicate bodies remain.

**Next steps / Suggestions**

- Add sound effects for kicks and game over (place .wav/.mp3 in root and play with `audio.loadSound`/`audio.play`).
- Persist a high score using `system.setPreferences` or a simple JSON save.

License: use as you like — no license file included.

**License**

This project is released under the MIT License — see [LICENSE](LICENSE) for details.
