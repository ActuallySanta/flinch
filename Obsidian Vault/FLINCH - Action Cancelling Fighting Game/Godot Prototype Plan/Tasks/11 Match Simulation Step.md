---
tags: [flinch, godot-plan, task]
task: 11
status: todo
---
[[10 Match Flow|← Task 10]] · [[Plan Overview]] · [[12 Device Input and Bot|Task 12 →]]

# Task 11: Match simulation step

**Files:**
- Create: `sim/match_sim.gd`
- Test: `tests/unit/test_match_sim.gd`

**Interfaces:**
- Consumes: everything in Tasks 3–10.
- Produces: `MatchSim` with `fighters: Array[Fighter]` (index 0 = P1), `arena: Arena`, `flow: MatchFlow`, `tuning: Tuning`, `frame: int`, `events: Array` (cleared by the reader each frame), and `step(inputs: Array[InputFrame]) -> void`. This is the only thing `main.gd` calls in `_physics_process`.

**Requirements (exact order of one `step`):**
1. `frame += 1`; feed both InputBuffers.
2. If MATCH_END: check for Attack to restart; stop.
3. If hitstop: tick it (resolve pending at 0); stop.
4. If not PLAY: tick the timer; stop.
5. `bout_frames += 1`; Encroaching Walls tick.
6. Both meters `regen_tick`.
7. `update_state` P1, then P2 (includes motion).
8. clamp both → push_apart → clamp both → Cornered fix ([[08 Arena|Task 8]]).
9. `Contact.resolve`; hand the result to `flow.begin_hitstop`.
- No `delta`, no randomness, no node access inside the sim.

**Diagram: one `step()`**

The same flow is in the [[Frame Step.canvas|Frame Step canvas]], with notes on why each step comes where it does.

```mermaid
flowchart TD
  S([step inputs]) --> A["1 · frame += 1<br/>feed both InputBuffers"]
  A --> ME{MATCH_END?}
  ME -- yes --> RS[Attack pressed → new_match] --> X([return])
  ME -- no --> HS{hitstop > 0?}
  HS -- yes --> HT["tick hitstop<br/>resolve pending at 0"] --> X
  HS -- no --> PL{mode == PLAY?}
  PL -- no --> TM[tick timer] --> X
  PL -- yes --> W["5 · bout_frames += 1<br/>Encroaching Walls tick"]
  W --> MR["6 · both meters regen_tick"]
  MR --> U["7 · P1.update_state then P2.update_state<br/>(includes motion)"]
  U --> AR["8 · clamp → push_apart → clamp → Cornered fix"]
  AR --> CT["9 · Contact.resolve → flow.begin_hitstop"]
  CT --> X
```

- [ ] **Step 1:** Write tests:
  - `test_full_round_by_script` (P1 walks in and Attacks a Dummy three times → ROUND_END with P1 `rounds_won == 1`).
  - `test_sim_is_deterministic` (two sims fed the same 600-frame scripted input end with identical Fighter x, y, meter, Health).
  - `test_sim_has_no_delta_dependency` (`step` takes no delta argument and a recorded 60-frame run reproduces exactly).
  - `test_frozen_during_hitstop` (positions don't change while hitstop > 0).
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add MatchSim step tying all systems together`.


---
[[10 Match Flow|← Task 10]] · [[Plan Overview]] · [[12 Device Input and Bot|Task 12 →]]
