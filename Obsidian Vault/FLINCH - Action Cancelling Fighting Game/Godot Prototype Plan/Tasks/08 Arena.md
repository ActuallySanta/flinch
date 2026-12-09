---
tags: [flinch, godot-plan, task]
task: 8
status: todo
---
[[07 Fighter Motion|← Task 7]] · [[Plan Overview]] · [[09 Contact|Task 9 →]]

# Task 8: Arena (walls, body collision, Encroaching Walls, Separation)

**Files:**
- Create: `sim/arena.gd`
- Test: `tests/unit/test_arena.gd`

**Interfaces:**
- Produces: `Arena` with `wall_left wall_right: float`, `reset_walls()`, `clamp(f: Fighter)`, `push_apart(a: Fighter, b: Fighter)`, `encroach_tick(bout_frames: int)`, `walls_moving(bout_frames: int) -> bool`, `separate(a: Fighter, b: Fighter)`, `place_for_round(a: Fighter, b: Fighter)`.
- `Fighter.reset_for_neutral(opponent)` (add to [[06 Fighter State Machine|Task 6]]'s class): y = 486, all velocities and momentum 0, IDLE, no Action, clear air Dash / chain / landing flags, `land_timer = 99`, face the opponent.

**Requirements:**
- `reset_walls`: 24 and 1256.
- `clamp`: x stays within `[wall_left + 28, wall_right − 28]`; hitting a wall zeroes vx and momentum pointing into it.
- `push_apart`: if |dx| < 56 and |dy| < 96 (120 × 0.8), move each Fighter half the overlap apart (if same x, split along the first Fighter's facing).
- After clamp → push_apart → clamp, if still overlapping, the Fighter at a wall stays and the other is placed exactly 56 away. (Cornered Fighters can't be pushed out.)
- `encroach_tick`: once `bout_frames > wall_delay_sec × 60` (900), each wall moves `wall_speed` inward per tick, but only while `wall_right − wall_left > sep_dist + 56 + 16` (492). Walls never move back during a Round.
- `separate` (after a Hit): centre c = midpoint of the two Fighters. Left one goes to c − sep_dist/2, right one to c + sep_dist/2. If the left spot is past the left wall limit, put the left Fighter at the limit and the right one sep_dist further. If the right spot is past the right limit, put the right Fighter at the limit and the left one sep_dist back (not past the left limit). Then `reset_for_neutral` both. Walls are **not** reset.
- `place_for_round`: `reset_walls`, Fighters at 640 ∓ 210, `reset_for_neutral` both.

**Diagram: arena layout (x axis, default values)**

```mermaid
flowchart LR
  WL["▌ wall_left<br/>x = 24<br/>(Fighter limit 52)"] --- P1["P1 start<br/>x = 430"] --- C["centre<br/>x = 640"] --- P2["P2 start<br/>x = 850"] --- WR["wall_right ▐<br/>x = 1256<br/>(Fighter limit 1228)"]
```

**Diagram: Encroaching Walls over one Bout**

```mermaid
flowchart LR
  B0["Bout starts<br/>bout_frames = 0"] --> B1["0 – 900 frames (15 s)<br/>walls still"] --> B2["after 900<br/>each wall moves 0.5/frame<br/>edge pulses gold"] --> B3{"width ≤ 492?"}
  B3 -- yes --> STOP["walls stop<br/>(sep_dist + 56 + 16)"]
  B3 -- no --> B2
  B2 -- "Hit lands" --> B0
```

Walls only go back to 24 / 1256 at the start of a Round, never during one.

**Diagram: Separation placement**

```mermaid
flowchart TD
  H([Hit resolved]) --> C["c = midpoint of the two Fighters<br/>left → c − 210 · right → c + 210"]
  C --> LW{left spot past<br/>left limit?}
  LW -- yes --> LF["left = left limit<br/>right = limit + 420"]
  LW -- no --> RW{right spot past<br/>right limit?}
  RW -- yes --> RF["right = right limit<br/>left = max(left limit, limit − 420)"]
  RW -- no --> OK[keep c ± 210]
  LF & RF & OK --> R["reset_for_neutral both<br/>(face each other, velocities 0)"]
```

- [ ] **Step 1:** Write tests:
  - `test_clamp_stops_at_wall` (x = 0 → 52).
  - `test_fighters_cannot_overlap` (walk into each other 30 ticks → |dx| ≥ 56).
  - `test_cornered_fighter_stays_at_wall` (P1 at left limit, P2 walks into them → P1 x unchanged, P2 x = P1 x + 56).
  - `test_walls_wait_900_frames` (bout 900 → unchanged; bout 901 → each moved 0.5).
  - `test_walls_stop_at_minimum_width` (tick 10 000 times → width stays > 492 and never below 492 − 1).
  - `test_separation_centred` (Fighters at 600 and 660 → 420 and 840).
  - `test_separation_keeps_cornered_fighter_at_wall` (hit at x 60 near left wall → left Fighter at 52, right at 472).
  - `test_separation_does_not_reset_walls`.
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add arena walls, collision, Encroaching Walls and Separation`.


---
[[07 Fighter Motion|← Task 7]] · [[Plan Overview]] · [[09 Contact|Task 9 →]]
