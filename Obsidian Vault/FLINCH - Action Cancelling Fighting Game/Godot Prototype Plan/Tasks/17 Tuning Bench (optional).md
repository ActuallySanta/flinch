---
tags: [flinch, godot-plan, task]
task: 17
status: todo
---
[[16 Feedback and Sound|← Task 16]] · [[Plan Overview]]

# Task 17 (optional): In-game tuning bench

Only if editing `default_tuning.tres` in the Inspector between runs is too slow.

**Files:**
- Create: `ui/tuning_panel.tscn`, `ui/tuning_panel.gd`

**Requirements:**
- One slider per Tuning key, grouped as in the table, with the table's ranges and steps, showing the current value. Changes apply live (Health and meter size from the next Round). "Reset to defaults" and "Copy values as JSON" buttons. Save values to `user://tuning.tres` and load them on start.
- Opening the panel pauses the Match.

- [ ] **Step 1:** Implement; change `atk_startup` to 10 and feel the difference immediately.
- [ ] **Step 2:** Commit `feat: add in-game tuning bench`.

---
[[16 Feedback and Sound|← Task 16]] · [[Plan Overview]]
