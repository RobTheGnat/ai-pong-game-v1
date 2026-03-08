# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Pong Game** - An extended Pong game built in Godot 4.6.1 with player-vs-AI gameplay, multi-ball mechanics, and special ball types (TNT, pink speed-changing, green speed-boost). Features explosion animations with particle effects.

## Running the Project

```bash
# Open in Godot editor (interactive development)
D:\claude\godot\Godot_v4.6.1-stable_win64.exe D:\claude\pong

# Run the game
D:\claude\godot\Godot_v4.6.1-stable_win64.exe D:\claude\pong --run

# Run tests (headless - no window popup)
godot-headless D:\claude\pong -s tests/run_tests.gd
```

**For detailed Godot setup and global configurations, see:**
`C:\Users\hsloa\.claude\GODOT_SETUP.md`

## Architecture Overview

The game uses a simple node-based architecture in Godot's scene tree:

```
main_game.tscn (Node2D root)
├── Ball (CharacterBody2D) → ball.gd
├── PlayerPaddle (Area2D) → player_paddle.gd
├── AIPaddle (Area2D) → ai_paddle.gd
└── ScoreLabel (Label)
```

### Core Components

**main_game.gd** - Game orchestrator and state
- Tracks player and AI scores
- Resets ball when it goes out of bounds
- Detects scoring conditions (ball past left/right edges)
- Provides getter methods for other nodes to access game objects
- **Multi-ball system**: Spawns extra ball on every 3rd paddle hit (tracked by `hit_count`)
- **Explosion handling**: TNT balls trigger `handle_ball_explosion()` which:
  - Creates explosion animation with particles radiating outward
  - Destroys all balls within 20px explosion radius
  - Resets main ball if caught in explosion, frees extra balls
- **Particle rendering**: Uses Godot's `_draw()` with red-to-black fading circles (stored in `explosion_particles` array)
- Winning condition: First player/AI to 5 points wins (configurable `winning_score`)

**ball.gd** - Physics and ball behavior
- Movement: moves in a direction vector at current speed
- Bounces: reverses Y-direction at top/bottom bounds (TNT balls also bounce off left/right edges)
- Speed progression: increases by 20 on each paddle hit (capped at 400)
- Reset: returns to center and randomizes direction when out of bounds
- Angle constraint: enforces minimum 20° angle from horizontal/vertical to prevent straight-line shots
- Collision detection is handled by paddle nodes calling `bounce(paddle_rect)`
- **Ball Types:**
  - **Normal**: Standard white ball (30% spawn rate)
  - **Pink (Special)**: Changes speed every 3 seconds (40% spawn rate)
  - **TNT**: Red ball that explodes on collision, destroying nearby balls within 20px radius (25% spawn rate)
  - **Green**: Speed boosts to 650 when hit by paddle, goes straight across (5% spawn rate)
- Main ball has `is_main_ball=true` flag to prevent freeing on explosion (only reset)
- Extra balls spawned dynamically stored in `main_game.extra_balls` array

**player_paddle.gd** - Player input handling
- Responds to ui_up/ui_down actions (arrow keys)
- Speed: 400 pixels/sec, clamped to viewport bounds
- Collision: checks ball position every frame and calls `ball.bounce()`
- Uses Area2D with manual rect-based collision (not physics layers)

**ai_paddle.gd** - AI opponent
- Reaction delay: 0.3s configurable export variable (increase to make easier)
- Targets ball's Y position, updates target every reaction_delay seconds
- Moves toward target smoothly at configured speed
- Same collision detection as player paddle

### Key Design Patterns

1. **Manual Collision Detection**: Paddles use `Rect2.intersects()` with manual bounding boxes rather than built-in physics
   - Paddle rect: `position ± Vector2(7.5, 40)` → 15x80 pixel paddle
   - Ball rect: `position ± Vector2(5, 5)` → 10x10 pixel ball
   - Ball-to-ball: Distance < 10px triggers collision

2. **Getter Pattern**: main_game.gd provides `get_ball()`, `get_player_paddle()`, `get_ai_paddle()` for nodes to access each other

3. **Direction Vector**: Ball movement uses normalized `Vector2(x, y)` direction multiplied by speed and delta time

4. **Drawing-based Particle System** (Explosion animation):
   - Particles stored as dictionaries with `start_pos`, `target_pos`, `position`, `time`, `duration`
   - Updated in `_process()` using linear interpolation (`lerp`)
   - Rendered in `_draw()` using `draw_circle()` with alpha/color interpolation
   - **Advantage**: No node overhead, fast, reliable rendering
   - **Note**: Tried ColorRect/Polygon2D nodes but they didn't render properly in this scene setup

5. **Ball Type System**: Uses boolean flags (`is_tnt`, `is_special`, `is_green`) for runtime behavior switching
   - Allows easy spawning of different ball types without inheritance
   - `is_main_ball` flag distinguishes main ball from extra balls (prevents freeing on explosion)

## Customizable Settings

All in Godot editor (exported variables) or code constants:

- `Ball.speed` - Initial speed (300, increases up to max_speed)
- `Ball.max_speed` - Maximum speed (400)
- `Ball.explosion_radius` - TNT explosion radius (20 pixels)
- `PlayerPaddle.speed` - Paddle move speed (400)
- `AIPaddle.speed` - AI paddle move speed (300)
- `AIPaddle.reaction_delay` - AI reaction time in seconds (0.1)
- `MainGame.winning_score` - Points to win (5)
- `MainGame.hit_count` - Tracks hits for extra ball spawning (every 3rd hit)

**Ball spawn rates** (in `spawn_extra_ball()`):
- 40% Pink (special speed-changing)
- 25% TNT (explosions)
- 5% Green (speed boost)
- 30% Normal

Viewport size is 800x600 (set in project.godot)

## Common Development Tasks

**Add a visual element** (e.g., paddle color, ball shape):
- Edit the .tscn files in the Godot editor to add ColorRect, Sprite2D, etc.
- Adjust collision rect sizes in corresponding .gd files if visual dimensions change

**Adjust game difficulty**:
- Increase `AIPaddle.reaction_delay` (easier) or decrease it (harder)
- Modify `Ball.max_speed` to change how fast the game becomes
- Adjust paddle speeds

**Debug collision issues**:
- Enable draw_debug_rect in Godot to visualize bounding boxes
- Check get_rect() methods in player_paddle.gd and ai_paddle.gd
- Ball positions are 10x10, paddles are 15x80

**Test AI behavior**:
- Disable player input to watch AI vs ball alone
- Adjust reaction_delay to test different difficulty levels
- Check time_since_last_reaction logic in ai_paddle.gd

## File Structure

```
D:\claude\pong\
├── project.godot              # Godot project config (viewport 800x600)
├── CLAUDE.md                  # This file
├── MEMORY.md                  # Project notes and status
├── scenes/
│   ├── main_game.tscn         # Root scene with all game objects
│   └── explosion_test.tscn    # Test scene for explosion animation
├── scripts/
│   ├── main_game.gd           # Game logic, scoring, explosions
│   ├── ball.gd                # Ball physics & ball types
│   ├── player_paddle.gd       # Player control
│   ├── ai_paddle.gd           # AI opponent
│   └── explosion_test.gd      # Standalone explosion test
└── tests/
    └── run_tests.gd           # 140 unit tests
```

## Testing

Simple manual test runner with no external dependencies. **150 tests complete in <10 seconds.**

```bash
# Run tests from command line (headless mode - no window)
D:\claude\godot\Godot_v4.6.1-stable_win64.exe D:\claude\pong -s tests/run_tests.gd --headless

# Or from editor: Right-click tests/run_tests.gd → Run
```

**150 tests cover:**
- Ball physics (speed, bouncing, direction, angle constraints)
- Paddle movement and bounds (null checks for robustness)
- AI behavior and reaction delay
- Game scoring logic
- Collision detection (manual rect-based)
- Multi-ball feature (hit counter, extra ball spawning)
- Special ball types (TNT, pink speed changes, green speed boost)
- Ball-to-ball collisions and explosions
- Explosion particle effects and radius checks
- Paddle state management (last_hit_paddle tracking)
- Main ball reset behavior on explosion
- UI label positioning and visibility

## Notes for Future Development

### Architecture & Rendering
- Scene tree is relatively flat (all nodes direct children of main_game)
- **Explosion particles use `_draw()` for rendering** - much more reliable than creating ColorRect/Polygon2D nodes
  - If modifying: update `explosion_particles` array in `_process()`, render in `_draw()`
  - Particles fade from red to black using color interpolation
- No external dependencies beyond Godot 4.6

### Physics & Collision
- Collision is frame-accurate but basic; consider PhysicsBody2D for advanced features
- Manual collision detection uses `Rect2.intersects()` - reliable but less flexible than physics bodies
- Ball-to-ball collision triggers at distance < 10px (different from paddle collision which uses rects)

### Ball System
- Main ball (`$Ball` node in scene) has `is_main_ball=true` to prevent freeing on explosion
- Extra balls are stored in `main_game.extra_balls` array and spawned dynamically
- Hit counter resets when ball goes out of bounds or is scored
- TNT balls bounce off left/right edges when `is_tnt=true AND is_main_ball=false`

### Testing
- Test scene (`explosion_test.tscn`) automatically triggers explosions every 3 seconds
- Useful for visually debugging explosion animations without playing full game
- All tests are non-interactive unit tests with no scene tree dependencies
