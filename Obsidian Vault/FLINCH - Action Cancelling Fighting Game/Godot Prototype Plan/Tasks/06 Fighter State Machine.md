---
tags: [flinch, godot-plan, task]
task: 6
status: todo
---
[[05 Cancel Meter|← Task 5]] · [[Plan Overview]] · [[07 Fighter Motion|Task 7 →]]

# Task 6: Fighter state machine

**Files:**
- Create: `sim/fighter.gd`
- Test: `tests/unit/test_fighter_states.gd`

**Interfaces:**
- Consumes: `InputBuffer` ([[03 Input Buffer|Task 3]]), `Action` ([[04 Action Timeline|Task 4]]), `CancelMeter` ([[05 Cancel Meter|Task 5]]).
- Produces: `Fighter` with `id: int`, `x y vx vy momentum: float`, `facing: int`, `state` (enum `IDLE, ACT, CANCEL_LAG, PARRY_STUN, PUSHED`), `state_frame: int`, `action: Action` (null unless ACT), `health: int`, `rounds_won: int`, `meter: CancelMeter`, motion flags used by [[07 Fighter Motion|Task 7]] (`air_dash_used`, `chain`, `land_timer`, `air_dash_landed`, `was_air_dashing`), `no_meter_flash: int`, and `update_state(opponent: Fighter, input: InputBuffer, events: Array) -> void`, `to_neutral() -> void`, `is_airborne() -> bool`.
- Events appended (dictionaries or a tiny `SimEvent` class, your choice, but keep one shape): `attack_started`, `parry_started`, `dash_started`, `cancelled`, `no_meter`, `commitment` — each with the Fighter id.

**Requirements (in this order inside `update_state`):**
1. Timed states: CANCEL_LAG ends after `cancel_lag` frames, PARRY_STUN after `parry_stun`, PUSHED after `push_frames`; each then goes to IDLE.
2. In ACT: if Cancel is pressed, consume it; if the meter can pay, spend it and Cancel, else set `no_meter_flash = 24` and emit `no_meter`. Cancelling sets CANCEL_LAG with `state_frame = 0`, clears the Action, emits `cancelled`. Cancelling a **Dash** also zeroes `vx` and momentum, clears `air_dash_landed` and `was_air_dashing`, and zeroes upward `vy`. Cancelling an Attack or Parry does not touch momentum.
3. Still in ACT: advance `action.frame`; when it reaches `total`, it is a Commitment: meter burst, emit `commitment`, go IDLE.
4. In IDLE: if on the ground, face the opponent (unless at the same x). Then, by priority: Attack, else Parry, else Dash (on the ground, or in the air if `air_dash_used` is false), else Jump (ground only; handled by [[07 Fighter Motion|Task 7]]). Starting an Action consumes the attack, parry, dash and cancel buffers, stores the facing, and uses the held direction for Dash (or facing if no direction held). An air Dash sets `air_dash_used`.
- Movement (walk, jump) can't be Cancelled; Cancel pressed in IDLE does nothing.
- Only one Action at a time; Actions can't start during CANCEL_LAG, PARRY_STUN or PUSHED.

**Diagram: Fighter states**

```mermaid
stateDiagram-v2
  [*] --> IDLE
  IDLE --> ACT: Attack / Parry / Dash pressed (Attack beats Parry beats Dash)
  ACT --> IDLE: Commitment, frame == total, +0.5 meter
  ACT --> CANCEL_LAG: Cancel with meter ≥ 1, −1 meter
  ACT --> ACT: Cancel with meter below 1, No meter
  CANCEL_LAG --> IDLE: after 8 frames
  ACT --> PARRY_STUN: my Attack was Parried
  ACT --> IDLE: my Parry caught an Attack (+0.5)
  PARRY_STUN --> IDLE: after 30 frames
  PARRY_STUN --> PUSHED: opponent Dashes into me
  PUSHED --> IDLE: after 24 frames
  note right of IDLE
    Walk and Jump happen here.
    Movement can't be Cancelled.
  end note
  note right of CANCEL_LAG
    Can't act, can be hit.
  end note
```

**Diagram: order of checks inside `update_state` (one tick)**

```mermaid
flowchart TD
  S([tick]) --> T{Timed state?<br/>LAG / STUN / PUSHED}
  T -- yes --> TT[state_frame += 1<br/>→ IDLE when done]
  T -- no --> A{In ACT?}
  A -- yes --> C{Cancel pressed?}
  C -- yes --> MC{meter ≥ cost?}
  MC -- yes --> CL[Cancel → CANCEL_LAG<br/>Dash Cancel also zeroes momentum]
  MC -- no --> NM[No meter flash]
  C -- no --> ADV
  NM --> ADV[action.frame += 1]
  ADV --> FIN{frame == total?}
  FIN -- yes --> CM[Commitment → IDLE]
  FIN -- no --> MOV
  A -- no --> I
  TT --> I
  CM --> I{IDLE now?}
  CL --> MOV
  I -- yes --> FACE[Face opponent if grounded] --> PICK[Start Attack / Parry / Dash / Jump]
  I -- no --> MOV
  PICK --> MOV[FighterMotion.integrate]
```

Note that a Fighter who Commits this tick can start a new Action on the same tick (the IDLE check runs after).

- [ ] **Step 1:** Write tests (use a helper that builds two Fighters on the ground 420 apart and feeds scripted inputs):
  - `test_attack_runs_42_frames_then_commits`: press attack, tick 42 times → IDLE, meter 6 (capped), one `commitment` event.
  - `test_commitment_refills_half_section`: start with meter 3, full Parry → 3.5.
  - `test_cancel_enters_lag_and_costs_one`: Attack, Cancel on frame 5 → CANCEL_LAG, meter 5; after 8 more ticks → IDLE.
  - `test_cancel_on_last_frame_still_cancels`: Cancel pressed on the tick where `frame == total − 1` → CANCEL_LAG, no `commitment` event.
  - `test_cancel_with_empty_meter_fails`: meter 0.5, Cancel → still ACT, `no_meter_flash == 24`, `no_meter` event.
  - `test_cancel_in_idle_does_nothing`.
  - `test_attack_beats_parry_on_same_press`: attack and parry pressed same frame → Action is ATTACK.
  - `test_no_actions_during_lag`: in CANCEL_LAG, press attack → no Action starts (but the press stays buffered, so it starts if lag ends within 4 frames).
  - `test_dash_uses_held_direction_else_facing`.
  - `test_air_dash_once_per_jump`.
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Fighter state machine with Cancel and Commitment`.


---
[[05 Cancel Meter|← Task 5]] · [[Plan Overview]] · [[07 Fighter Motion|Task 7 →]]
