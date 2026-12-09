---
tags: [flinch, godot-plan, task]
task: 4
status: todo
---
[[03 Input Buffer|← Task 3]] · [[Plan Overview]] · [[05 Cancel Meter|Task 5 →]]

# Task 4: Action timeline

**Files:**
- Create: `sim/action.gd`
- Test: `tests/unit/test_action.gd`

**Interfaces:**
- Produces: `Action` with `kind` (enum `ATTACK, PARRY, DASH`), `frame: int` (starts at 0), `startup active recovery total: int`, `dir: int` (Dash direction), `face: int` (facing when started), `in_air: bool`, `has_hit: bool`, and `phase() -> int` (enum `STARTUP, ACTIVE, RECOVERY`), plus a static `Action.create(kind, tuning, dir, face, in_air) -> Action`.

**Requirements:**
- Frame data per kind: Attack (atk_startup, atk_active, atk_recovery); Parry (parry_startup, parry_front, parry_recovery); Dash (dash_startup, dash_active, dash_recovery). `total` = sum.
- `phase()`: frame < startup → STARTUP; frame < startup + active → ACTIVE; otherwise RECOVERY.

**Diagram: default frame data (60 fps)**

```mermaid
flowchart LR
  subgraph ATK["Attack · 42 frames"]
    direction LR
    A1["Startup<br/>0–23<br/>(24f · the tell)"]:::st --> A2["Active<br/>24–27<br/>(4f · can Hit)"]:::ac --> A3["Recovery<br/>28–41<br/>(14f)"]:::re
  end
  subgraph PAR["Parry · 50 frames"]
    direction LR
    P1["Startup<br/>0–3<br/>(4f)"]:::st --> P2["Active<br/>4–15<br/>(12f front · first 6f also behind)"]:::ac --> P3["Recovery<br/>16–49<br/>(34f · punishable)"]:::re
  end
  subgraph DSH["Dash · 18 frames"]
    direction LR
    D1["Startup<br/>0–1<br/>(2f)"]:::st --> D2["Active<br/>2–11<br/>(10f · moves)"]:::ac --> D3["Recovery<br/>12–17<br/>(6f)"]:::re
  end
  classDef st fill:#5a3a1a,stroke:#ffb347,color:#fff
  classDef ac fill:#6a1f2b,stroke:#ff2d55,color:#fff
  classDef re fill:#2c2c3a,stroke:#8e7f99,color:#fff
```

Every phase can be Cancelled (see [[06 Fighter State Machine|Task 6]]). Reaching the last frame without a Cancel is a Commitment.

- [ ] **Step 1:** Write `test_attack_phases_with_defaults`: frame 0 and 23 are STARTUP, 24 and 27 ACTIVE, 28 RECOVERY, `total == 42`. Write `test_parry_total_is_50` (4+12+34). Write `test_dash_with_zero_startup_is_active_on_frame_0` (set dash_startup 0).
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Action timeline with phases`.


---
[[03 Input Buffer|← Task 3]] · [[Plan Overview]] · [[05 Cancel Meter|Task 5 →]]
