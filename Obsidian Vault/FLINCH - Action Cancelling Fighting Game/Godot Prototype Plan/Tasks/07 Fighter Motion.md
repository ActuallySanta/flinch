---
tags: [flinch, godot-plan, task]
task: 7
status: todo
---
[[06 Fighter State Machine|← Task 6]] · [[Plan Overview]] · [[08 Arena|Task 8 →]]

# Task 7: Fighter motion (walk, jump, Dash, Momentum Jump)

**Files:**
- Create: `sim/fighter_motion.gd`
- Modify: `sim/fighter.gd` (call jump from IDLE; call motion at the end of `update_state`)
- Test: `tests/unit/test_fighter_motion.gd`

**Interfaces:**
- Consumes: `Fighter` fields from [[06 Fighter State Machine|Task 6]].
- Produces: `FighterMotion.jump(f: Fighter, dir: int, tuning: Tuning, events: Array) -> void` and `FighterMotion.integrate(f: Fighter, dir: int, tuning: Tuning) -> void` (static functions are fine).

**Requirements:**
- Airborne means `y < 486 − 0.01` or `vy < 0`.
- **Dash not in recovery:**
  - Air Dash: `vy = 0`, set `was_air_dashing`. During active frames, `vx = dir × max(air_dash_speed × chain_falloff^chain, |vx| if vx already points in dir else 0)`.
  - Ground Dash: active frames `vx = dir × dash_speed`, startup frames `vx = 0`; momentum = 0.
- **On the ground otherwise:** "sliding" = `air_dash_landed and land_timer <= mom_window`. If not sliding, momentum ×= 0.9 when PUSHED else 0.8, snapping to 0 below 0.05. `vx` = (walk_speed × dir if IDLE else 0) + momentum.
- **In the air otherwise:** `vy += gravity`; `vx ×= air_decay`. (No air control.)
- Then `x += vx`, `y += vy`.
- **Landing** (reaching y ≥ 486 while `vy > 0`): clear `air_dash_used`. If `was_air_dashing`: `air_dash_landed = true`, `land_timer = 0`, momentum = vx. Else: `air_dash_landed = false`, momentum = vx × 0.3, chain = 0. Clear `was_air_dashing`. Snap y to 486, `vy = 0`.
- While on the ground each tick: `land_timer += 1`; if `air_dash_landed` and `land_timer > mom_window`, clear it and set chain = 0.
- **Jump** (IDLE, on ground, jump pressed; consume it): if `air_dash_landed and land_timer <= mom_window` it is a Momentum Jump: `vx = momentum`, chain += 1, emit `momentum_jump`. Else `vx = dir × walk_speed + momentum × 0.5`, chain = 0. Then clear `air_dash_landed`, `vy = −jump_vel`, momentum = 0.

**Diagram: which motion rule runs this tick**

```mermaid
flowchart TD
  S([integrate]) --> D{Dash running and<br/>not in recovery?}
  D -- "yes, in air" --> AD["Air Dash<br/>vy = 0 · was_air_dashing = true<br/>active: vx = dir × max(12 × 0.8^chain, same-dir |vx|)"]
  D -- "yes, on ground" --> GD["Ground Dash<br/>startup: vx = 0 · active: vx = dir × 13<br/>momentum = 0"]
  D -- no --> G{On ground?}
  G -- yes --> SL{Sliding?<br/>air_dash_landed and land_timer ≤ 5}
  SL -- no --> FR["momentum × 0.8<br/>(× 0.9 if Pushed)"] --> WV
  SL -- yes --> WV["vx = walk (4.5 × dir, IDLE only) + momentum"]
  G -- no --> AIR["vy += 0.9 · vx × 0.985<br/>(no air control)"]
  AD & GD & WV & AIR --> MOVE["x += vx · y += vy"] --> L{Landed this tick?}
  L -- "yes, after air Dash" --> LA["air_dash_landed = true<br/>land_timer = 0 · momentum = vx"]
  L -- "yes, normal" --> LN["momentum = vx × 0.3 · chain = 0"]
  L -- no --> E([done])
  LA & LN --> E
```

**Diagram: a Momentum Jump chain**

```mermaid
sequenceDiagram
  participant F as Fighter
  Note over F: Jump (normal)
  F->>F: Air Dash · speed 12 × 0.8⁰ = 12
  Note over F: Land → 5-frame window opens
  F->>F: Jump within 5 frames → Momentum Jump · vx = carried speed · chain = 1
  F->>F: Air Dash · boost 12 × 0.8¹ = 9.6 (keeps speed if already faster)
  Note over F: Land
  F->>F: Momentum Jump · chain = 2
  F->>F: Air Dash · boost 7.68
  Note over F: air_decay 0.985/frame + falloff → chain fades out on its own
  F--xF: Jump after frame 5 → normal jump, chain = 0
```

A Dash Cancel is the only thing that zeroes horizontal momentum (see [[06 Fighter State Machine|Task 6]]).

- [ ] **Step 1:** Write tests:
  - `test_walk_speed`: hold right 10 ticks from idle → x grew by 45.
  - `test_jump_peak_and_land`: jump straight up; lands back on y 486 after about 2 × 17 / 0.9 ≈ 38 ticks; `air_dash_used` cleared.
  - `test_ground_dash_moves_130`: ground Dash, no input → x moves 0 during the 2 startup frames, then 13 per active frame, ending exactly 130 further (no slide afterwards, because a ground Dash sets momentum to 0).
  - `test_air_dash_holds_height`: during air Dash startup and active, y does not change.
  - `test_momentum_jump_keeps_speed`: air Dash, land, jump within 5 frames → `vx` after jump equals momentum at landing, `chain == 1`, `momentum_jump` event.
  - `test_late_jump_is_normal`: same but jump 6+ frames after landing → `chain == 0`.
  - `test_chain_falloff`: second chained air Dash boost is 12 × 0.8 = 9.6 when starting from rest in that direction.
  - `test_dash_cancel_stops_momentum`: air Dash, Cancel during active → `vx == 0`, momentum 0 (integrates with [[06 Fighter State Machine|Task 6]]).
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add walking, jumping, Dash and Momentum Jump`.


---
[[06 Fighter State Machine|← Task 6]] · [[Plan Overview]] · [[08 Arena|Task 8 →]]
