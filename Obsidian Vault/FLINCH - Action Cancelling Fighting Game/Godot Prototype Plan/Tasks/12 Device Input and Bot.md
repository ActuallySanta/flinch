---
tags: [flinch, godot-plan, task]
task: 12
status: todo
---
[[11 Match Simulation Step|← Task 11]] · [[Plan Overview]] · [[13 Main Scene|Task 13 →]]

# Task 12: Device input, bot and Dummy

**Files:**
- Create: `input/device_input.gd`, `input/bot.gd`
- Test: `tests/unit/test_device_input.gd`, `tests/unit/test_bot.gd`

**Interfaces:**
- Produces: `DeviceInput.read(player: int) -> InputFrame` (keyboard actions from the input map OR the player's gamepad), `Bot.think(sim: MatchSim, me: int) -> InputFrame`, and a Dummy that always returns an empty InputFrame. P2 source is chosen by a `p2_mode` setting: `human`, `bot`, `dummy`.

**Requirements:**
- Keyboard and pad are OR-ed together. Pad slot = player index among connected pads; if no pad, keyboard only. Handle `Input.joy_connection_changed` so a pad plugged in mid-Match starts working.
- Bot (random, uses its own `RandomNumberGenerator` so the sim stays pure) only acts in PLAY:
  - If it has a planned Cancel countdown and is in ACT, press Cancel when it hits 0.
  - Otherwise wait a cooldown of 6–25 frames, and when IDLE pick:
    - Opponent in PARRY_STUN within 170: 60% Attack, else Dash toward them (Push).
    - Opponent winding up an Attack within 220: 45% Parry.
    - Within 150: 40% Attack, 15% Parry, 15% Dash away, 10% Jump, else walk away.
    - Farther: 55% walk in, 15% Dash in, 10% Jump in, 8% Attack, else walk away.
  - After choosing an Action, 35% chance to plan a Cancel 1–10 frames later.

**Diagram: where each player's InputFrame comes from**

```mermaid
flowchart LR
  K1["P1 keys: A D W S F G H"] --> O1((OR)) --> F1[InputFrame P1]
  G1[Pad slot 0] --> O1
  MODE{p2_mode}
  K2["P2 keys: arrows , . /"] --> O2((OR))
  G2[Pad slot 1] --> O2
  O2 -- human --> MODE
  BOT[Bot.think] -- bot --> MODE
  DUM[empty frame] -- dummy --> MODE
  MODE --> F2[InputFrame P2]
```

**Diagram: bot decision (when IDLE and cooldown is 0)**

```mermaid
flowchart TD
  S([choose]) --> ST{"Opponent in Parry Stun<br/>and within 170?"}
  ST -- yes --> P1["60% Attack · else Dash in (Push)"]
  ST -- no --> AT{"Opponent doing an Attack<br/>and within 220?"}
  AT -- "yes, 45%" --> PA[Parry]
  AT -- "no / 55%" --> CL{"Within 150?"}
  CL -- yes --> NEAR["40% Attack · 15% Parry · 15% Dash away<br/>10% Jump · 20% walk away"]
  CL -- no --> FAR["55% walk in · 15% Dash in · 10% Jump in<br/>8% Attack · 12% walk away"]
  P1 & PA & NEAR & FAR --> CAN{"Picked an Action?"}
  CAN -- yes --> PLAN["35%: plan a Cancel in 1–10 frames"]
  CAN -- no --> CD
  PLAN --> CD["cooldown = 6–25 frames"]
```

- [ ] **Step 1:** Write `test_reader_without_pad_uses_keyboard_only` (simulate `p1_attack` pressed via `Input.action_press` → `attack` true), `test_bot_idle_outside_play`, `test_bot_punishes_parry_stun` (seeded RNG, opponent stunned at 100 → Attack or Dash within 30 frames).
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add device input, random bot and Dummy`.


---
[[11 Match Simulation Step|← Task 11]] · [[Plan Overview]] · [[13 Main Scene|Task 13 →]]
