# FLINCH

A two-player, side-view 2D fighting game built around cancelling. Each Fighter has 3 Health, a walk and jump, and three Actions: Dash, Attack and Parry. Any Action can be Cancelled at any point while it runs, at the cost of Cancel Meter and a short Cancel Lag. The game is about baiting the opponent into committing, and reading when they will Cancel.

- [`CONTEXT.md`](CONTEXT.md): the glossary of game terms (Fighter, Action, Cancel, Commitment, Bout, Separation and so on).
- [`prototype/index.html`](prototype/index.html): a playable HTML/canvas prototype. Open it in a browser and play local versus, or set P2 to a bot. It has a tuning bench for frame data and meter values.

The full game will be built in Godot. In the prototype, the fixed-60 fps `step()` simulation is kept separate from the drawing code so it can be ported to `_physics_process`.

## Prototype controls

| | P1 | P2 |
|---|---|---|
| Walk | A / D | ← / → |
| Jump | W | ↑ |
| Attack | F | , or Num1 |
| Parry | G | . or Num2 |
| Dash | H | / or Num3 |
| Cancel | S | ↓ |

Gamepads: the first pad is P1 and the second is P2. Use the stick or d-pad to move, A to jump, X to attack, B to parry, RB or Y to dash, and down to Cancel.
