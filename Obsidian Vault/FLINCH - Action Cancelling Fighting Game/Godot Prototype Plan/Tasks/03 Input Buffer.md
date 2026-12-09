---
tags: [flinch, godot-plan, task]
task: 3
status: todo
---
[[02 Tuning Resource|← Task 2]] · [[Plan Overview]] · [[04 Action Timeline|Task 4 →]]

# Task 3: Input frames and the press buffer

**Files:**
- Create: `sim/input_frame.gd`, `sim/input_buffer.gd`
- Test: `tests/unit/test_input_buffer.gd`

**Interfaces:**
- Produces: `InputFrame` with bool fields `left right jump cancel attack parry dash`, and `dir() -> int` (−1, 0, 1 from left/right).
- Produces: `InputBuffer` with `feed(frame: InputFrame) -> void` (call once per tick), `pressed(button: StringName) -> bool`, `consume(button: StringName) -> void`, `held -> InputFrame` (the latest frame).

**Requirements:**
- Buffered buttons: `jump cancel attack parry dash`. Walking (left/right) is read as held, not buffered.
- On the frame a button goes from up to down, its buffer is set to 4. Otherwise it counts down by 1 each `feed` until 0. `pressed` is true while the buffer is above 0.
- Holding a button does not re-trigger it.

**Diagram: one press of Attack, held for 6 frames**

```mermaid
flowchart LR
  F0["frame 0<br/>down (edge)<br/>buffer = 4<br/>pressed ✔"] --> F1["frame 1<br/>held<br/>buffer = 3<br/>pressed ✔"] --> F2["frame 2<br/>held<br/>buffer = 2<br/>pressed ✔"] --> F3["frame 3<br/>held<br/>buffer = 1<br/>pressed ✔"] --> F4["frame 4<br/>held<br/>buffer = 0<br/>pressed ✘"] --> F5["frame 5<br/>held<br/>buffer = 0<br/>pressed ✘"]
  C["consume()"] -. "any frame: buffer = 0" .-> F2
```

Why it exists: a button pressed up to 3 frames before the Fighter can act (for example, at the end of Cancel Lag) still comes out. Holding a button never repeats it.

- [ ] **Step 1:** Write tests:
  - `test_press_is_buffered_for_4_frames`: feed attack down, then 3 frames of attack still held → `pressed(&"attack")` true on all 4; on the 5th feed false.
  - `test_hold_does_not_retrigger`: hold attack for 10 frames → `pressed` false from frame 5 on.
  - `test_consume_clears_press`: press, consume → `pressed` false the same frame.
  - `test_dir`: left only → −1, right only → 1, both or none → 0.
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement both classes.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add InputFrame and 4-frame press buffer`.


---
[[02 Tuning Resource|← Task 2]] · [[Plan Overview]] · [[04 Action Timeline|Task 4 →]]
