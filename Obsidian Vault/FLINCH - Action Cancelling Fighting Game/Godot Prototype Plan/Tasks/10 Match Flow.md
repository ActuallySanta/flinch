---
tags: [flinch, godot-plan, task]
task: 10
status: todo
---
[[09 Contact|← Task 9]] · [[Plan Overview]] · [[11 Match Simulation Step|Task 11 →]]

# Task 10: Match flow (hitstop, Bouts, Rounds, Match)

**Files:**
- Create: `sim/match_flow.gd`
- Test: `tests/unit/test_match_flow.gd`

**Interfaces:**
- Consumes: `Arena.separate`, `Arena.place_for_round` ([[08 Arena|Task 8]]); the dictionary from `Contact.resolve` ([[09 Contact|Task 9]]).
- Produces: `MatchFlow` with `mode` (enum `READY, PLAY, SEPARATION, ROUND_END, MATCH_END`), `timer: int`, `hitstop: int`, `pending: Dictionary`, `round_number: int`, `bout_frames: int`, `message: String`, and `begin_hitstop(result)`, `tick_hitstop() -> bool` (true while frozen), `tick_timer() -> bool` (true while not in PLAY), `new_match()`, `winner_id: int`.

**Requirements:**
- `new_match`: Round 1, both Fighters full Health and full meter, `rounds_won = 0`, `place_for_round`, mode READY, timer 80, message "Round 1".
- READY / SEPARATION / ROUND_END count the timer down. At 0: ROUND_END → next Round; otherwise → PLAY (show "Fight" when coming from READY).
- Hitstop: on a hit or clash, `hitstop = tuning.hitstop` and the result is stored as pending; on a parry, `hitstop = 6` and nothing is pending. While hitstop > 0 the sim is frozen (only input buffers advance). When it reaches 0, resolve pending:
  - Clash: both Fighters to IDLE, momentum = −(direction to the opponent, or facing if same x) × clash_knock.
  - Hit: victim loses 1 Health; `bout_frames = 0`. If Health ≤ 0: winner `rounds_won += 1`; at 2 → MATCH_END, message "P# wins the match"; else ROUND_END, timer 110, message "P# takes Round N". Otherwise `separate`, mode SEPARATION, timer 36.
- Next Round: `round_number += 1`, Health reset to `tuning.health`, `meter.round_refill()`, `place_for_round`, READY, timer 80, "Round N".
- MATCH_END: either player pressing Attack starts a new Match.
- `bout_frames` counts up only in PLAY.

**Diagram: Match modes**

```mermaid
stateDiagram-v2
  [*] --> READY: new_match · Round 1
  READY --> PLAY: 80 frames · Fight
  PLAY --> HITSTOP: Hit or Clash (8f) · Parry (6f)
  HITSTOP --> PLAY: Parry or Clash resolved
  HITSTOP --> SEPARATION: Hit, victim still has Health
  SEPARATION --> PLAY: 36 frames
  HITSTOP --> ROUND_END: Hit, victim at 0 Health
  ROUND_END --> READY: 110 frames · Health reset · meter +half · walls reset
  HITSTOP --> MATCH_END: winner reaches 2 Rounds
  MATCH_END --> READY: either player presses Attack
  note right of HITSTOP
    Not a real mode: a counter checked
    before the mode. Only input
    buffers advance while it runs.
  end note
```

**Diagram: Match → Round → Bout**

```mermaid
flowchart LR
  M["Match<br/>best of 3 Rounds"] --> R1[Round 1] & R2[Round 2] & R3["Round 3<br/>(if 1–1)"]
  R1 --> B1["Bout"] --> B2["Bout"] --> B3["Bout …<br/>until someone hits 0 Health"]
  B1 -. "Hit → Separation" .-> B2
```

- [ ] **Step 1:** Write tests:
  - `test_hit_waits_for_hitstop` (Health unchanged for 7 ticks after a hit, −1 on the 8th).
  - `test_hit_leads_to_separation_36_frames`.
  - `test_third_hit_ends_round` (ROUND_END, winner `rounds_won == 1`, timer 110).
  - `test_next_round_resets_health_and_refills_half_meter` (meter 1 → 4, Health 3, walls 24/1256).
  - `test_two_rounds_win_match`.
  - `test_attack_restarts_after_match_end`.
  - `test_clash_knocks_both_back_14`.
  - `test_bout_resets_on_hit` (walls stop moving after a Hit because the counter restarts).
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add hitstop, Rounds and Match flow`.


---
[[09 Contact|← Task 9]] · [[Plan Overview]] · [[11 Match Simulation Step|Task 11 →]]
