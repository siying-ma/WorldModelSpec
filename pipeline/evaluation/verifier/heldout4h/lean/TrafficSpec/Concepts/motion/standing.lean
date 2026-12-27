/-
  drv.motion.standing — The vehicle is standing at the observation, read as "the halting of a vehicle, whether occupied or not, otherwise than for the purpose of and while actually engaged in receiving or discharging passengers": the road user is at rest (drv.motion.at_rest, with speed_tolerance standing only for the source's speed resolution) and none of its doors is open (sig.door_open, on the traffic side or the curb side), an open door being the observable conduct of receiving or discharging passengers. It holds where the road user is at rest and no door is open; it fails where the road user is moving, or at rest with a door open; it is unknown where its speed is unobserved, or where it is at rest and the state of a door is unobserved. Not denoted: how long the halt has lasted, where the road user is, whether it is occupied, whether its engine runs or its parking brake is set, or why a door is open.

  Based on the posted definition `DEF-NRS-484A-250`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “Stand” or “standing” means the halting of a vehicle, whether occupied or not, otherwise than for the purpose of and while actually engaged in receiving or discharging passengers.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the road user is at rest: atoms [], concepts ['drv.motion.at_rest']
    none of its doors is open: atoms ['sig.door_open'], concepts []

  Written: `drv_motion_at_rest s speed_tolerance ∧ ¬ sig_door_open s`. The call passes the formal
  track and the formal tolerance unchanged. "none of its doors is open (on the traffic side or the
  curb side)" is the negation of `sig_door_open s` without a side selector, which is true where
  the recorded list of open doors is non-empty; since `traffic` and `curb` are the only door sides,
  this is exactly "no door open on either side". The three-valued `and` gives the contract's
  verdicts: false where moving, false at rest with a door open, unknown where the speed is
  unobserved (and no door is open) or at rest with the door state unobserved. No choice was left
  open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.standing

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aS : Arg := .var "s"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- "the road user is at rest": the accepted concept drv.motion.at_rest on `s`, its tolerance the
    formal `speed_tolerance` passed through. -/
def atRest : Formula := .derived "drv_motion_at_rest" [aS] [pSpeedTolerance]

/-- "a door open (on the traffic side or the curb side)": `sig_door_open` on `s` with no side
    selector, true where the recorded list of open doors is non-empty; the sides are the two
    `DoorSide` values, so this is "a door is open on the traffic side or on the curb side".
    Unknown where the door state is not recorded. -/
def doorOpen : Formula := .atom "sig_door_open" [aS] []

/-- "at rest and none of its doors is open": a conjunction, false wherever the road user moves
    (whatever its doors), false at rest with a door open, unknown at rest with the door state
    unobserved, unknown where the speed is unobserved and no door is open. -/
def body : Formula := .and atRest (.not doorOpen)

def concept : Concept :=
  { id := "drv.motion.standing"
    contract := "The vehicle is standing at the observation, read as \"the halting of a vehicle, whether occupied or not, otherwise than for the purpose of and while actually engaged in receiving or discharging passengers\": the road user is at rest (drv.motion.at_rest, with speed_tolerance standing only for the source's speed resolution) and none of its doors is open (sig.door_open, on the traffic side or the curb side), an open door being the observable conduct of receiving or discharging passengers. It holds where the road user is at rest and no door is open; it fails where the road user is moving, or at rest with a door open; it is unknown where its speed is unobserved, or where it is at rest and the state of a door is unobserved. Not denoted: how long the halt has lasted, where the road user is, whether it is occupied, whether its engine runs or its parking brake is set, or why a door is open."
    definition := some "DEF-NRS-484A-250"
    args := [("s", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := ["The purpose is read through the conduct it explains, an open door; a door opened for another purpose (loading goods) is not told apart from passengers boarding or alighting, so such a halt is read as not standing."]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.standing
