# Pong Game Project

**Location:** `D:\claude\pong\`
**Engine:** Godot 4.6.1
**Status:** Basic game working (player paddle, AI opponent, ball physics, scoring)

## Project Structure
```
D:\claude\pong\
├── project.godot          (main config)
├── scenes/
│   └── main_game.tscn     (main scene with all objects)
└── scripts/
    ├── main_game.gd       (game logic & scoring)
    ├── ball.gd            (ball physics & movement)
    ├── player_paddle.gd    (player controls with arrow keys)
    └── ai_paddle.gd        (AI opponent with reaction delay)
```

## Current Features
- Ball bounces off top/bottom walls
- Ball speeds up after paddle hits (max speed 400)
- Player paddle controlled with up/down arrow keys
- AI paddle follows ball with 0.1s reaction delay (beatable, smooth movement)
- Score tracking displayed at top
- Ball resets to center when out of bounds

## Customizable Settings (in Godot editor)
- AI reaction_delay: 0.3s (increase to make easier)
- Paddle speed: 400
- Ball speed: 300 (increases with hits, max 400)

## Future Enhancements
- Sound effects
- Better visuals (colors, particles)
- Difficulty levels
- Menu system
- Paddle/ball customization

## Godot Path
Executable: `D:\claude\godot\Godot_v4.6.1-stable_win64.exe`
