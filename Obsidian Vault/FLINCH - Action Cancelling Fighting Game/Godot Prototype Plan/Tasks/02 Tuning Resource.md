---
tags: [flinch, godot-plan, task]
task: 2
status: todo
---
[[01 Project Setup|← Task 1]] · [[Plan Overview]] · [[03 Input Buffer|Task 3 →]]

# Task 2: Tuning resource

**Files:**
- Create: `sim/tuning.gd`, `sim/default_tuning.tres`
- Test: `tests/unit/test_tuning.gd`

**Interfaces:**
- Produces: `class_name Tuning extends Resource` with one `@export_range` property per key in the Global Constraints table (snake_case names exactly as listed, ranges and steps as listed). Every later sim class receives a `Tuning` and reads values from it.

**Requirements:**
- Defaults equal the table. The `.tres` is the in-editor tuning bench: editing it in the Inspector changes the game on the next Round or Match.

- [ ] **Step 1:** Write `test_defaults_match_prototype`: a new `Tuning` has `atk_startup == 24`, `parry_front == 12`, `parry_back == 6`, `cancel_lag == 8`, `meter_max == 6`, `commit_burst == 0.5`, `sep_dist == 420`, `wall_delay_sec == 15` (spot-check one per group plus the reactability ones).
- [ ] **Step 2:** Run. Expected: FAIL (class not found).
- [ ] **Step 3:** Implement the resource and save `default_tuning.tres`.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Tuning resource with prototype defaults`.


---
[[01 Project Setup|← Task 1]] · [[Plan Overview]] · [[03 Input Buffer|Task 3 →]]
