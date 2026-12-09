---
tags: [flinch, godot-plan, task]
task: 14
status: todo
---
[[13 Main Scene|← Task 13]] · [[Plan Overview]] · [[15 HUD and Debug Overlay|Task 15 →]]

# Task 14: Fighter view and reaction tells

These tells are a gameplay requirement, not polish: the 24-frame Attack startup is tuned so a person can Parry on reaction **because** of them.

**Files:**
- Create: `view/fighter_view.gd`, `view/arena_view.gd`
- Modify: `main.tscn`

**Interfaces:**
- Consumes: `Fighter` and `Action` fields (read only).

**Requirements:**
- Fighter drawn facing `facing`; placeholder art is fine (body, head, legs). Walk cycle when walking.
- **Attack startup tell:** orange (`#ffb347`) glow growing over startup; blade drawn back and rising; a floor bar in front of the Fighter that fills from 0 to `atk_reach + 28` long over the startup (ground only); a ring burst during the first 10 frames of the Action. Active frames: white blade at full reach.
- **Parry tell:** pale (`#d9f3ff`) front arc and ring burst; white and thicker while active; a dashed back arc while the back window (`rel < parry_back`) is still open; faded during recovery.
- Cancel Lag: grey, flickering body. Parry Stun: three gold dots circling overhead. Hurt: white flash. Commitment: expanding gold ring for 16 frames. Dash: lean in Dash direction and after-image trail when moving faster than walk_speed + 1.5.
- Attacker is drawn on top while attacking.
- Arena: background, ground line at 486, walls drawn from the screen edges to `wall_left` / `wall_right`, wall edge pulsing gold while walls are moving.

**Diagram: why the Attack tell has to work**

```mermaid
flowchart LR
  A0["Attack frame 0<br/>ring burst · glow starts · tone starts"] --> R["~15–20 frames<br/>human reaction"] --> PZ["Parry pressed by frame ~19<br/>(+4 Parry startup)"] --> A24["frame 24<br/>Attack active → Parried ✔"]
  A0 -. "tell missing or unclear" .-> LATE["Reaction comes too late → Hit"]
```

**Tell checklist by phase**

```mermaid
flowchart TB
  subgraph Attack
    a1["Startup: orange glow grows · blade drawn back and rising<br/>floor bar fills to reach · ring burst on frames 0–9 · rising tone"]
    a2["Active: white blade at full reach"]
    a3["Recovery: blade lowered"]
    a1 --> a2 --> a3
  end
  subgraph Parry
    p1["Startup: pale arc + ring burst · double ping"]
    p2["Active: thick white front arc<br/>dashed back arc while rel < 6"]
    p3["Recovery: faded arc (punish window)"]
    p1 --> p2 --> p3
  end
  subgraph States
    s1["Cancel Lag: grey flicker"]
    s2["Parry Stun: 3 gold dots circling"]
    s3["Commitment: gold ring, 16f"]
    s4["Fast movement: after-image trail"]
  end
```

- [ ] **Step 1:** Implement, run, and check each tell against the prototype side by side (open `prototype/index.html` with P2 as Dummy).
- [ ] **Step 2:** Ask someone else to Parry the bot's Attacks on reaction for a minute; they should succeed often. If not, the tells are not readable enough.
- [ ] **Step 3:** Commit `feat: draw Fighters, tells and arena`.


---
[[13 Main Scene|← Task 13]] · [[Plan Overview]] · [[15 HUD and Debug Overlay|Task 15 →]]
