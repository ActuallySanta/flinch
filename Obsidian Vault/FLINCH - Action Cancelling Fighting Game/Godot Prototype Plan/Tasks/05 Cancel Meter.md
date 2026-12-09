---
tags: [flinch, godot-plan, task]
task: 5
status: todo
---
[[04 Action Timeline|← Task 4]] · [[Plan Overview]] · [[06 Fighter State Machine|Task 6 →]]

# Task 5: Cancel Meter

**Files:**
- Create: `sim/cancel_meter.gd`
- Test: `tests/unit/test_cancel_meter.gd`

**Interfaces:**
- Produces: `CancelMeter` with `value: float`, `can_cancel() -> bool`, `spend_cancel() -> void`, `regen_tick() -> void`, `commitment_burst() -> void`, `round_refill() -> void`, `reset_full() -> void`. Built from a `Tuning`.

**Requirements:**
- Starts a Match full (`meter_max`).
- `can_cancel`: `value >= cancel_cost − 1e-9`.
- `spend_cancel`: subtract `cancel_cost`.
- `regen_tick` (called once per frame of play only): add `1 / (regen_sec × 60)`, capped at `meter_max`.
- `commitment_burst`: add `commit_burst`, capped. Also used when a Parry succeeds.
- `round_refill`: add `meter_max / 2`, capped (carried meter is kept; Health is what resets).

**Diagram: what fills and drains the meter**

```mermaid
flowchart LR
  REGEN["Every play frame<br/>+1 / 300 section"] --> M[("Cancel Meter<br/>0 – 6 sections")]
  COMMIT["Commitment<br/>+0.5"] --> M
  PARRY["Successful Parry<br/>+0.5"] --> M
  ROUND["New Round<br/>+3 (half of max)"] --> M
  M -- "Cancel: −1<br/>(only if ≥ 1)" --> SPENT["Cancel happens"]
  M -. "below 1" .-> FAIL["'No meter' · flash 24f<br/>Action keeps running"]
```

The meter carries over through Separation and between Rounds. It's only fully reset by a new Match.

- [ ] **Step 1:** Write tests: `test_starts_full` (6), `test_cancel_spends_one` (6 → 5), `test_cannot_cancel_below_cost` (value 0.99 → false), `test_can_cancel_at_exact_cost` (value 1.0 → true; also 1.0 − 1e-12 → true), `test_regen_one_section_in_300_ticks` (from 0, 300 ticks → ≈1.0), `test_burst_caps_at_max` (5.8 + 0.5 → 6), `test_round_refill_adds_half` (1 → 4).
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Cancel Meter`.


---
[[04 Action Timeline|← Task 4]] · [[Plan Overview]] · [[06 Fighter State Machine|Task 6 →]]
