---
tags: [flinch, godot-plan]
---
# FLINCH Godot Prototype Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **For Santi:** you are writing the code yourself. This plan has no code on purpose. Each task lists the requirements (with exact numbers from the HTML prototype), the names other tasks depend on, the tests that prove it works, and the subtasks in order.

**Goal:** Port the playable HTML prototype to Godot 4 as a local two-player game with the same rules, frame data and feel.

**Architecture:** A pure, deterministic simulation (plain `RefCounted` classes, no nodes) advanced exactly once per `_physics_process` tick at 60 Hz, which takes one input snapshot per Fighter and emits events. Nodes only read the simulation state to draw, play sounds and show the HUD. This is the same split as the prototype's `step()` vs `draw()`, and it means every gameplay rule can be unit tested headless.

**Tech Stack:** Godot 4.x, GDScript, GUT (Godot Unit Test) addon for tests.

**Spec:** `CONTEXT.md` (glossary and rules) and `prototype/index.html` (the reference implementation and all default values). When the two disagree, the prototype's numbers win for this port; raise the rule question separately.

## Visual maps

| Canvas | What it shows |
|---|---|
| [[Architecture.canvas\|Architecture]] | The three layers (input → sim → presentation), every file, and what flows between them |
| [[Task Roadmap.canvas\|Task Roadmap]] | Build order: which task unblocks which, grouped into phases |
| [[Frame Step.canvas\|Frame Step]] | The exact order of one `MatchSim.step()` tick, with the early exits |
| [[Combat Interactions.canvas\|Combat Interactions]] | How Attack, Parry, Dash and Cancel meet each other, and every outcome |

### Layers at a glance

```mermaid
flowchart LR
  subgraph IN[Input layer]
    KB[Keyboard / Gamepad<br/>device_input.gd]
    BOT[Bot / Dummy<br/>bot.gd]
  end
  subgraph SIM[Simulation layer · pure, 60 Hz, no nodes]
    MS[MatchSim.step]
    F[Fighter ×2]
    AR[Arena]
    CO[Contact]
    MF[MatchFlow]
    MS --> F & AR & CO & MF
  end
  subgraph OUT[Presentation layer · read only]
    FV[fighter_view]
    HUD[hud]
    DBG[debug_overlay]
    FB[feedback]
    SFX[sfx]
  end
  KB -- InputFrame --> MS
  BOT -- InputFrame --> MS
  SIM -- state --> FV & HUD & DBG
  SIM -- events --> FB & SFX
```

### Task dependencies

```mermaid
flowchart TD
  T1[1 Project Setup] --> T2[2 Tuning]
  T1 --> T3[3 Input Buffer]
  T2 --> T4[4 Action Timeline]
  T2 --> T5[5 Cancel Meter]
  T3 & T4 & T5 --> T6[6 Fighter States]
  T6 --> T7[7 Fighter Motion]
  T6 --> T8[8 Arena]
  T6 --> T9[9 Contact]
  T8 & T9 --> T10[10 Match Flow]
  T7 & T10 --> T11[11 MatchSim.step]
  T11 --> T12[12 Device Input & Bot]
  T12 --> T13[13 Main Scene]
  T13 --> T14[14 Fighter View & Tells]
  T13 --> T15[15 HUD & Debug]
  T13 --> T16[16 Feedback & Sound]
  T13 -.optional.-> T17[17 Tuning Bench]
  classDef sim fill:#3d2b4f,stroke:#ffd166,color:#f4ecf8
  classDef view fill:#1c3a4a,stroke:#3fd0ff,color:#f4ecf8
  class T3,T4,T5,T6,T7,T8,T9,T10,T11 sim
  class T13,T14,T15,T16,T17 view
```

Tasks 7, 8 and 9 only need Task 6, so you can build them in any order. Tasks 14, 15 and 16 are also independent of each other.

## Global Constraints

- Simulation runs at exactly 60 ticks per second; all durations are counted in frames, never scaled by `delta`.
- Arena is 1280 × 560 units, y grows downward, ground line at y = 486.
- Fighter body (hurtbox) is 56 wide × 120 tall, anchored at the feet (x = centre, y = feet).
- Starting walls at x = 24 and x = 1256.
- Fighters start each Round at x = 640 ∓ Separation distance / 2, facing each other.
- Match is best of three Rounds (first to 2 Round wins).
- Default tuning values (every one must live in the Tuning resource, none hard-coded elsewhere):

| Group | Key | Default | Range (min–max, step) |
|---|---|---|---|
| Frames | atk_startup | 24 | 1–30, 1 |
| | atk_active | 4 | 1–15, 1 |
| | atk_recovery | 14 | 1–40, 1 |
| | parry_startup | 4 | 1–20, 1 |
| | parry_front | 12 | 1–30, 1 |
| | parry_back | 6 | 0–30, 1 |
| | parry_recovery | 34 | 1–50, 1 |
| | dash_startup | 2 | 0–15, 1 |
| | dash_active | 10 | 1–30, 1 |
| | dash_recovery | 6 | 0–30, 1 |
| | cancel_lag | 8 | 0–30, 1 |
| | parry_stun | 30 | 5–90, 1 |
| | hitstop | 8 | 0–30, 1 |
| Cancel Meter | meter_max | 6 | 1–12, 1 |
| | cancel_cost | 1 | 0–3, 0.25 |
| | regen_sec | 5 | 1–20, 0.5 |
| | commit_burst | 0.5 | 0–2, 0.25 |
| Movement | walk_speed | 4.5 | 1–10, 0.5 |
| | jump_vel | 17 | 8–30, 0.5 |
| | gravity | 0.9 | 0.3–2, 0.05 |
| | dash_speed | 13 | 4–30, 0.5 |
| | air_dash_speed | 12 | 4–30, 0.5 |
| | air_decay | 0.985 | 0.95–1, 0.001 |
| | mom_window | 5 | 0–20, 1 |
| | chain_falloff | 0.8 | 0.3–1, 0.05 |
| Space and flow | health | 3 | 1–8, 1 |
| | atk_reach | 72 | 20–200, 2 |
| | sep_dist | 420 | 150–800, 10 |
| | push_speed | 20 | 4–40, 1 |
| | push_frames | 24 | 4–60, 1 |
| | clash_knock | 14 | 0–40, 1 |
| | wall_delay_sec | 15 | 3–60, 1 |
| | wall_speed | 0.5 | 0.1–3, 0.1 |

- Fixed constants that are not tunable in the prototype: ground friction 0.8, Pushed friction 0.9, input buffer 4 frames, Parry hitstop 6 frames, "No meter" flash 24 frames, Separation pause 36 frames, Round intro 80 frames, Round end pause 110 frames.
- Use the glossary's words in code names, UI text and commits (Fighter, Action, Cancel, Cancel Lag, Commitment, Parry Stun, Push, Clash, Bout, Separation, Round, Match). Avoid the "_Avoid_" words.

## Review Focus

1. **Same-frame Attacks from both Fighters.** A person expects a Clash, never "P1 wins because P1 updates first". Contact must be judged after both Fighters have moved. Test in [[09 Contact|Task 9]]: `test_simultaneous_attacks_clash_regardless_of_order`.
2. **Render frame rate not equal to 60** (144 Hz monitor, slow laptop). Startup and Parry windows must take the same real time. The sim must only advance in `_physics_process` and never use `delta`. Test in [[11 Match Simulation Step|Task 11]]: `test_sim_has_no_delta_dependency` (step the sim 60 times and check the state matches a recorded one, with no delta passed anywhere).
3. **Cancel pressed on the last frame of an Action, or with meter exactly equal to the cost.** A person expects the Cancel to work in both cases. Cancel is checked before the frame counter advances, and the meter comparison uses a 1e-9 tolerance. Tests in [[06 Fighter State Machine|Task 6]].
4. **Walls closing while a Fighter is Cornered and the other walks into them.** Fighters must never overlap, pass through each other or leave the arena, and walls must stop at the minimum width. Tests in [[08 Arena|Task 8]].
5. **Gamepad unplugged or plugged in mid-Match.** Keyboard keeps working for that player; the next pad connected takes the empty slot. Test in [[12 Device Input and Bot|Task 12]]: `test_reader_without_pad_uses_keyboard_only`.

---

## File Structure

| Path | Responsibility |
|---|---|
| `project.godot` | 60 physics ticks, window 1280×560, input map |
| `sim/tuning.gd` + `sim/default_tuning.tres` | Every tunable value (table above) |
| `sim/input_frame.gd` | One Fighter's held buttons for one frame |
| `sim/input_buffer.gd` | 4-frame press buffer and consume |
| `sim/action.gd` | One running Action: kind, frame counter, phase |
| `sim/cancel_meter.gd` | Meter value, regen, spend, burst |
| `sim/fighter.gd` | Fighter data and state machine (idle / act / lag / stun / pushed) |
| `sim/fighter_motion.gd` | Walk, jump, gravity, Dash, air Dash, Momentum Jump, landing |
| `sim/arena.gd` | Walls, wall clamp, body collision, Encroaching Walls, Separation |
| `sim/contact.gd` | Hurtbox, Attack box, Hit / Parry / Clash / Push |
| `sim/match_flow.gd` | Modes, hitstop, Rounds, Match |
| `sim/match_sim.gd` | The one `step()` that runs everything in order; event list |
| `input/device_input.gd` | Godot InputMap and gamepads → InputFrame |
| `input/bot.gd` | Random bot and Dummy for P2 |
| `view/fighter_view.gd` | Draws a Fighter and its tells |
| `view/arena_view.gd` | Background, walls |
| `view/hud.gd` | Health, Cancel Meter, Round pips, messages |
| `view/debug_overlay.gd` | Hitboxes, state labels |
| `view/feedback.gd` | Particles, text pops, screen shake |
| `audio/sfx.gd` | Sound for each event |
| `main.tscn` + `main.gd` | Wires sim, input, views; pause, restart, P2 mode |
| `tests/unit/test_*.gd` | One test file per sim file |

Test command for every task (run from the repo root, with `godot` on PATH):

```powershell
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit
```

Expected when green: GUT summary ends with `All tests passed` (or 0 failing).


---

## Tasks

- [ ] [[01 Project Setup|Task 1: Project setup]]
- [ ] [[02 Tuning Resource|Task 2: Tuning resource]]
- [ ] [[03 Input Buffer|Task 3: Input frames and the press buffer]]
- [ ] [[04 Action Timeline|Task 4: Action timeline]]
- [ ] [[05 Cancel Meter|Task 5: Cancel Meter]]
- [ ] [[06 Fighter State Machine|Task 6: Fighter state machine]]
- [ ] [[07 Fighter Motion|Task 7: Fighter motion (walk, jump, Dash, Momentum Jump)]]
- [ ] [[08 Arena|Task 8: Arena (walls, body collision, Encroaching Walls, Separation)]]
- [ ] [[09 Contact|Task 9: Contact (Hit, Parry, Cross-up, Clash, Push)]]
- [ ] [[10 Match Flow|Task 10: Match flow (hitstop, Bouts, Rounds, Match)]]
- [ ] [[11 Match Simulation Step|Task 11: Match simulation step]]
- [ ] [[12 Device Input and Bot|Task 12: Device input, bot and Dummy]]
- [ ] [[13 Main Scene|Task 13: Main scene and game shell]]
- [ ] [[14 Fighter View and Tells|Task 14: Fighter view and reaction tells]]
- [ ] [[15 HUD and Debug Overlay|Task 15: HUD and debug overlay]]
- [ ] [[16 Feedback and Sound|Task 16: Feedback and sound]]
- [ ] [[17 Tuning Bench (optional)|Task 17 (optional): In-game tuning bench]]
