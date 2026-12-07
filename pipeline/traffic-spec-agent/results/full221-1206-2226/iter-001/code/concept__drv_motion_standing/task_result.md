# drv.motion.standing — task result

**Final verdict: OK** (3 witnesses, 2 names, reads 2 atoms)

## Gate runs
1. `OK`. This was the first run, with the body and witnesses written below. Nothing changed after it.

## Body
`.and (.derived "drv_motion_at_rest" [s] [speed_tolerance]) (.not (.atom "sig_door_open" [s] []))`

- "the road user is at rest" is a call to the accepted concept `drv.motion.at_rest`. It passes the formal track and the formal tolerance through unchanged.
- "none of its doors is open (on the traffic side or the curb side)" is the negation of `sig_door_open s` with no side selector. That atom is true when the recorded list of open doors is non-empty. Because `traffic` and `curb` are the only `DoorSide` values, this means exactly "no door open on either side".
- The three-valued `and` produces each verdict the contract states: false when the car is moving, false when it is at rest with a door open, and unknown when it is at rest and the door state is unobserved, or when the speed is unobserved.

## Choices left open
- I used the side-less form of `sig_door_open` instead of a disjunction of the two sides. The two are equivalent over `DoorSide`, so I declared no narrowing.
- Witness figures:
  - Tolerance: 0.1 m/s.
  - Roadway: a rectangle from (-50, -4) to (50, 4) m.
  - `holds`: the car stands at speed 0 m/s with `doorsOpen := some []`.
  - `fails`: the car drives at 36 km/h with its doors closed.
  - `blind`: the same scene as `holds`, with `sig.door_open` masked.

## Why I finished
The gate returned OK on the first run.
