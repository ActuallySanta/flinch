---
tags: [flinch, godot-plan, task]
task: 15
status: todo
---
[[14 Fighter View and Tells|← Task 14]] · [[Plan Overview]] · [[16 Feedback and Sound|Task 16 →]]

# Task 15: HUD and debug overlay

**Files:**
- Create: `view/hud.gd`, `view/debug_overlay.gd`

**Requirements:**
- HUD per player (P1 left, P2 mirrored right): label, one diamond per point of `tuning.health` filled for remaining Health, Cancel Meter as `meter_max` segments with partial fill (full segment gold `#ffd166`, partial darker), segments flash red while `no_meter_flash > 0`, two Round pips.
- Centre: "Round N"; "Walls closing" while walls move. Big centre banner for READY / ROUND_END / MATCH_END / Paused messages, plus "Press Attack to play again" at MATCH_END.
- Debug overlay (toggle): hurtbox outlines (green), Attack box (red, filled while active), and two lines over each Fighter: state + frame (e.g. "Attack startup 12/42", "Cancel Lag 3") and "meter 4.50 vx 3.2 chain 1".

- [ ] **Step 1:** Implement; check segments drain by 1 on Cancel and refill ½ on Commitment and on Parry.
- [ ] **Step 2:** Turn hitboxes on and confirm the boxes match [[09 Contact|Task 9]]'s numbers (air Attack box reaches behind).
- [ ] **Step 3:** Commit `feat: add HUD and hitbox overlay`.


---
[[14 Fighter View and Tells|← Task 14]] · [[Plan Overview]] · [[16 Feedback and Sound|Task 16 →]]
