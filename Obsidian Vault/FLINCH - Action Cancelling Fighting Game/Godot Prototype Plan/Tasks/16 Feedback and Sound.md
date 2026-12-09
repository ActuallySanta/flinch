---
tags: [flinch, godot-plan, task]
task: 16
status: todo
---
[[15 HUD and Debug Overlay|← Task 15]] · [[Plan Overview]] · [[17 Tuning Bench (optional)|Task 17 →]]

# Task 16: Feedback and sound

**Files:**
- Create: `view/feedback.gd`, `audio/sfx.gd`

**Interfaces:**
- Consumes: the sim events from Tasks 6, 7, 9, 10.

**Requirements:**
- Text pops (rise and fade over 50 frames): "Cancel", "No meter", "Momentum", "Parry", "Push", "Clash", "Fight".
- Particle bursts: Hit (26, attacker's colour), Parry (16, parrier's colour), Clash (22, gold), Push (10, white). Screen shake: Hit 12, Clash 6, decaying ×0.85 per frame.
- Sounds, panned left for P1 and right for P2: Attack = rising tone lasting the Attack startup (this is part of the reaction tell), Parry = double high ping, Dash = short drop, Cancel = quick down sweep, Hit = low thud, Parried = bright down sweep, Clash = metallic. A mute toggle.
- Feedback and sound never change sim state.

- [ ] **Step 1:** Implement; verify each event plays once (not every frame) by holding a button.
- [ ] **Step 2:** Commit `feat: add hit feedback and sounds`.


---
[[15 HUD and Debug Overlay|← Task 15]] · [[Plan Overview]] · [[17 Tuning Bench (optional)|Task 17 →]]
