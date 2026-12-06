# Cancel Fighter (working title)

A two-player, side-view 2D fighting game played locally. Each fighter can take only a few hits. Every action except basic movement can be cancelled, so play centres on baiting the opponent into committing and reading when they will cancel.

## Fighters and movement

**Fighter**:
One of the two player-controlled characters.
_Avoid_: Player (when meaning the on-screen character), character

**Movement**:
Walking and jumping. Movement can't be cancelled and is not an Action.
_Avoid_: Basic movement, locomotion

## Actions and cancelling

**Action**:
One of the Fighter's committal moves: Dash, Attack or Parry. Every Action can be cancelled at any point while it runs.
_Avoid_: Move, ability

**Dash**:
A quick burst of movement, forward or back, as an Action. It can be used on the ground or once per jump in the air. Cancelling a Dash stops all of the Fighter's horizontal momentum, and it is the only thing that does.

**Momentum Jump**:
A jump made right after landing from an air Dash. It keeps the air Dash's horizontal speed, so the Fighter glides along in fast hops. Momentum Jumps can be chained, but the carried speed decays over time and each air Dash in a chain adds less than the one before, so a chain fades out on its own.
_Avoid_: Bunny hop, wavedash, glide

**Attack**:
The Fighter's single offensive Action. It is the only way to score a Hit.
_Avoid_: Strike, swing

**Parry**:
A defensive Action that, if it meets an Attack, puts the attacker into Parry Stun. It works from the front and from behind, but its window against an Attack from behind (a Cross-up) is shorter.
_Avoid_: Block, counter

**Cross-up**:
An Attack that reaches a Fighter from behind, usually after jumping over them.

**Cancel**:
Ending an Action early by choice. The Fighter returns to neutral after Cancel Lag, and the Cancel spends Cancel Meter.
_Avoid_: Feint (a feint is the *intent* behind some Cancels, not the mechanic)

**Cancel Lag**:
The short window after a Cancel when the Fighter can't act and can be hit.
_Avoid_: Cancel recovery

**Cancel Meter**:
A per-Fighter resource, split into sections, that Cancels spend. A Fighter with an empty meter can't Cancel. It refills slowly over time and in a burst on each Commitment, carries over through Separation, and gets back half its sections at the start of each Round. It exists so that Fighters eventually have to commit to their Actions.
_Avoid_: Drive, stamina, energy

**Commitment**:
An Action that runs to its end without being Cancelled. Each Commitment refills a burst of Cancel Meter.
_Avoid_: Full action, completion

**Parry Stun**:
The state a Fighter is in after their Attack is Parried. It lasts long enough for the parrier to either land an Attack or Push them away.

**Push**:
A Dash into a Fighter in Parry Stun, which shoves them away for better positioning instead of Attacking.
_Avoid_: Shove, knockback

**Clash**:
Two Attacks connecting on the same frame. Neither Fighter loses Health, and both return to neutral.
_Avoid_: Trade

## Scoring and flow

**Hit**:
An Attack connecting with the opposing Fighter. Each Hit removes one Health.

**Health**:
The number of Hits a Fighter can still take before losing.
_Avoid_: HP, lives, stocks

**Separation**:
What happens right after a Hit: both Fighters are moved apart to a fixed distance, centred on where the Hit happened, and play continues from neutral. A Cornered Fighter stays at the wall, and the other Fighter is placed the full distance away. It is not a full reset to starting positions.
_Avoid_: Reset, respawn

**Encroaching Walls**:
The stage walls. Once a Bout has gone on long enough without a Hit, they start moving inward, and they stop when a Hit lands. They never move back out during a Round, so a Fighter can't stall by running away.
_Avoid_: Shrinking stage, closing walls, storm

**Cornered**:
Describes a Fighter with their back against a stage wall. Separation doesn't free a Cornered Fighter.

**Bout**:
One stretch of play between Separations, from neutral until the next Hit.
_Avoid_: Exchange, point

**Round**:
Play that lasts until one Fighter's Health runs out.

**Match**:
A best-of-three set of Rounds.
