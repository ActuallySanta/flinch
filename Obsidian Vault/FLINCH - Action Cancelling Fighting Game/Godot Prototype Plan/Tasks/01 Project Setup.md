---
tags: [flinch, godot-plan, task]
task: 1
status: todo
---
[[Plan Overview]] · [[02 Tuning Resource|Task 2 →]]

# Task 1: Project setup

**Files:**
- Create: `project.godot`, `addons/gut/` (install from the Asset Library), `.gutconfig.json`, folders `sim/ input/ view/ audio/ tests/unit/`
- Test: `tests/unit/test_project.gd`

**Requirements:**
- Physics ticks per second = 60; max physics steps per frame = 8.
- Window/viewport 1280×560, stretch mode `canvas_items`, aspect `keep`.
- Input map actions for each player: `p1_left p1_right p1_jump p1_cancel p1_attack p1_parry p1_dash` and the same with `p2_`.
  - P1 keys: A, D, W, S, F, G, H.
  - P2 keys: ←, →, ↑, ↓, Comma or Numpad1, Period or Numpad2, Slash or Numpad3.
  - Gamepad (device 0 for P1, device 1 for P2): left stick / d-pad move, d-pad up or stick up past 0.6 also jumps, A = jump, X = attack, B = parry, RB or Y = dash, d-pad down or stick down past 0.6 = Cancel. Stick dead zone for walking is 0.4.
- Global actions: `pause` (Esc, P), `toggle_hitboxes` (backquote).

- [ ] **Step 1:** Write `test_physics_tick_is_60` (asserts `Engine.physics_ticks_per_second == 60`) and `test_input_actions_exist` (asserts every action name above is in `InputMap`).
- [ ] **Step 2:** Run the test command. Expected: both FAIL.
- [ ] **Step 3:** Create the project, install GUT, set project settings and the input map.
- [ ] **Step 4:** Run the test command. Expected: PASS.
- [ ] **Step 5:** Commit `chore: set up Godot project, GUT and input map`.


---
[[Plan Overview]] · [[02 Tuning Resource|Task 2 →]]
