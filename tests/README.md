# Unit Tests for Pong Game

Simple manual test runner with no external dependencies.

## Running Tests

```bash
# From command line
D:\claude\godot\Godot_v4.6.1-stable_win64.exe D:\claude\pong\tests\run_tests.gd

# Or from Godot editor
# Right-click run_tests.gd → Run
```

Tests complete in **5-10 seconds**.

## Test Coverage (24 tests)

**Ball Physics** (7 tests)
- Initial speed, direction normalization
- Bounce direction reversal and speed increase
- Speed capping at max

**Paddle Movement** (4 tests)
- Paddle dimensions and bounds
- Move up/down functionality
- Upper bound clamping

**AI Behavior** (5 tests)
- Reaction delay (0.1s)
- Target tracking
- Smooth movement

**Game Logic** (4 tests)
- Score initialization
- Score increments
- Display format

**Collision** (4 tests)
- Collision detection
- Paddle/ball dimensions
- No collision when far away

## Test Results

All tests print to console with ✓ (pass) and ✗ (fail) indicators.

Example output:
```
=== Pong Game Tests ===

Ball Physics
  ✓ Initial speed is 300
  ✓ Max speed is 400
  ...

=== Results ===
Passed: 24
Failed: 0

✓ All tests passed!
```
