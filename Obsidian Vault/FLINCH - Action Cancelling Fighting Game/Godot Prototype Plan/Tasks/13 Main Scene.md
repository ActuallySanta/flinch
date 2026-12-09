---
tags: [flinch, godot-plan, task]
task: 13
status: todo
---
[[12 Device Input and Bot|← Task 12]] · [[Plan Overview]] · [[14 Fighter View and Tells|Task 14 →]]

# Task 13: Main scene and game shell

**Files:**
- Create: `main.tscn`, `main.gd`
- Test: manual checklist below (scene wiring is not worth unit testing)

**Interfaces:**
- Consumes: `MatchSim.step`, `DeviceInput.read`, `Bot.think`.
- Produces: a `sim: MatchSim` reference that all view nodes read; a `paused: bool`; `show_hitboxes: bool`; `p2_mode`.

**Requirements:**
- `_physics_process`: if not paused, build both InputFrames and call `sim.step`. Then hand `sim.events` to the view/audio nodes and clear them.
- Pause (Esc / P) freezes the sim and shows "Paused". Restart Match button/key. Toggle hitboxes (backquote). P2 mode switch (Human / Random bot / Dummy).
- Loads `default_tuning.tres`.
- Temporary drawing until [[14 Fighter View and Tells|Task 14]]: draw each Fighter as a coloured 56 × 120 rect (P1 coral `#ff6b57`, P2 cyan `#3fd0ff`).

**Diagram: one physics tick in `main.gd`**

```mermaid
sequenceDiagram
  participant G as Godot (_physics_process, 60 Hz)
  participant M as main.gd
  participant I as DeviceInput / Bot
  participant S as MatchSim
  participant V as Views + SFX
  G->>M: tick
  alt paused
    M-->>G: skip
  else running
    M->>I: read(0), read(1) or Bot.think
    I-->>M: two InputFrames
    M->>S: step(inputs)
    M->>V: hand over sim.events
    M->>S: events.clear()
  end
  Note over V: _process (render rate) only reads sim state to draw
```

**Scene tree sketch**

```mermaid
flowchart TD
  Main["Main (Node2D) · main.gd"] --> AV[ArenaView]
  Main --> FV1[FighterView P1] & FV2[FighterView P2]
  Main --> FB[Feedback]
  Main --> UI["CanvasLayer"]
  UI --> HUD[Hud] & DBG[DebugOverlay] & MENU["Pause / Restart / P2 mode"]
  Main --> SFX[Sfx]
```

- [ ] **Step 1:** Run the scene (F5). Check: both players can walk, jump, Attack, Parry, Dash and Cancel with keyboard; a Hit separates the Fighters; three Hits end a Round; two Rounds end the Match; Attack restarts.
- [ ] **Step 2:** Plug in a pad mid-Match; check it controls P1. Switch P2 to bot and Dummy.
- [ ] **Step 3:** Run the test command. Expected: all PASS.
- [ ] **Step 4:** Commit `feat: add playable main scene`.


---
[[12 Device Input and Bot|← Task 12]] · [[Plan Overview]] · [[14 Fighter View and Tells|Task 14 →]]
