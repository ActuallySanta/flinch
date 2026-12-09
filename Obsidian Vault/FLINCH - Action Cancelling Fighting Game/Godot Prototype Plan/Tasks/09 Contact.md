---
tags: [flinch, godot-plan, task]
task: 9
status: todo
---
[[08 Arena|← Task 8]] · [[Plan Overview]] · [[10 Match Flow|Task 10 →]]

# Task 9: Contact (Hit, Parry, Cross-up, Clash, Push)

**Files:**
- Create: `sim/contact.gd`
- Test: `tests/unit/test_contact.gd`

**Interfaces:**
- Produces: `Contact.hurtbox(f) -> Rect2`, `Contact.attack_box(f, tuning) -> Rect2`, `Contact.resolve(a: Fighter, b: Fighter, tuning: Tuning, events: Array) -> Dictionary` returning one of: `{}` (nothing), `{type = "hit", victim = Fighter}`, `{type = "clash"}`, `{type = "parried", hitstop = 6}`. Hitstop for hit and clash is `tuning.hitstop`.

**Requirements:**
- Hurtbox: x ± 28, from y − 120 to y.
- Attack box uses the facing stored on the Action (f):
  - Ground: x from `x + f×18` to `x + f×(28 + atk_reach)`, y from `y − 96` to `y − 62`.
  - Air: x from `x − f×20` to `x + f×(28 + atk_reach × 0.6)`, y from `y − 50` to `y + 36` (a downward slash, for Cross-ups).
- An Attack can connect only in its active phase and only once (`has_hit`).
- **Parry check** for a defender: defender is in a Parry in its active phase; `rel = frame − startup`; the attacker is "behind" if the sign of (attacker.x − defender.x) equals −(Parry's stored facing). Behind → succeeds only if `rel < parry_back`; front → `rel < parry_front`.
- **Push first:** if a Fighter's Dash is active, the other is in PARRY_STUN, |dx| < 70, the other is in the Dash's direction, and |dy| < 120 → other goes PUSHED, `state_frame = 0`, momentum and vx = dir × push_speed; emit `push`.
- **Both Attacks connect this tick** → Clash: mark both `has_hit`, emit `clash`, return clash. Neither loses Health.
- **Parried:** attacker → PARRY_STUN (`state_frame = 0`, no Action, momentum 0); parrier gets a meter burst ([[05 Cancel Meter|Task 5]]) and goes IDLE; emit `parried`; return parried.
- **Hit:** mark `has_hit`; emit `hit`; return hit with the victim. Health is not changed here ([[10 Match Flow|Task 10]] does it after hitstop).
- Judge both Fighters before applying either result, so update order never decides the outcome.

**Diagram: resolving contact for one tick**

See also [[Combat Interactions.canvas|Combat Interactions canvas]].

```mermaid
flowchart TD
  S([Contact.resolve]) --> PU{"Either Fighter Dashing (active)<br/>into an opponent in PARRY_STUN?"}
  PU -- yes --> PUSH["Push: opponent → PUSHED<br/>vx = dir × 20"]
  PU -- no --> J
  PUSH --> J["Judge BOTH attackers first<br/>(no state changes yet)"]
  J --> JA["A's result: none / hit / parried"]
  J --> JB["B's result: none / hit / parried"]
  JA & JB --> BOTH{both 'hit'?}
  BOTH -- yes --> CL["Clash · hitstop 8<br/>no Health lost · both knocked back 14"]
  BOTH -- no --> PR{a result is 'parried'?}
  PR -- yes --> PS["Attacker → PARRY_STUN (30f)<br/>Parrier +0.5 meter, → IDLE<br/>hitstop 6"]
  PR -- no --> HT{a result is 'hit'?}
  HT -- yes --> HIT["Hit · hitstop 8<br/>victim −1 Health after hitstop"]
  HT -- no --> N([nothing])
```

**Diagram: is this Attack Parried?**

```mermaid
flowchart TD
  A([Attack active, boxes overlap, not has_hit]) --> P{"Defender in Parry<br/>active phase?"}
  P -- no --> HIT[Hit]
  P -- yes --> B{"Attacker behind the Parry's facing?<br/>(Cross-up)"}
  B -- no --> F{"rel < 12 (parry_front)"}
  B -- yes --> BK{"rel < 6 (parry_back)"}
  F -- yes --> PAR[Parried]
  BK -- yes --> PAR
  F -- no --> HIT
  BK -- no --> HIT
```

`rel = action.frame − parry_startup`, so the first 6 active frames cover both sides and the last 6 only cover the front.

- [ ] **Step 1:** Write tests:
  - `test_ground_attack_hits_at_reach` (gap between bodies 70 → hit; 110 → none).
  - `test_attack_only_hits_once`.
  - `test_attack_cannot_hit_during_startup`.
  - `test_front_parry_window_12` (Attack meets Parry at rel 11 → parried; at Parry recovery → hit).
  - `test_crossup_parry_window_6` (attacker behind, rel 5 → parried; rel 6 → hit).
  - `test_parry_gives_meter_and_stuns` (parrier meter +0.5, attacker in PARRY_STUN).
  - `test_push_moves_stunned_fighter` (vx == 20 in Dash direction).
  - `test_simultaneous_attacks_clash_regardless_of_order` (resolve(a, b) and resolve(b, a) on identical mirrored setups both return clash; Health unchanged).
  - `test_air_attack_box_reaches_behind_and_below` (box includes x − 20f and y + 36).
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Hit, Parry, Cross-up, Clash and Push`.


---
[[08 Arena|← Task 8]] · [[Plan Overview]] · [[10 Match Flow|Task 10 →]]
