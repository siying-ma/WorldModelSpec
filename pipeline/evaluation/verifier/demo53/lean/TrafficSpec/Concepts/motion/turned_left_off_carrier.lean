/-
  drv.motion.turned_left_off_carrier — Road user x has turned to the left at an observation: over the window behind the observation the direction its body points has turned counter-clockwise through at least a turn bound, in a turn made off the direction of the way and not by following the bend of a carrier. It holds at an observation where (1) x's signed heading change over the window behind the observation (prim.heading_change with the formal window; degrees, left positive, integrated from the yaw rate over every movement, forward or backing) is at least the formal min_turn_angle and at most a full turn less min_turn_angle, so that a turn short of the bound, a turn to the right and a loop that brings x back toward its first direction are excluded; and (2) at some observation of that same window, x's heading departed from the designated direction of the carrier x's footprint overlapped there: of a lane it overlapped, or, where it overlapped no lane, of a roadway it overlapped (drv.motion.heading_departs_carrier with the formal departure_cosine, over every lane and every roadway of the scene: the angle between the direction x's body points and the carrier's designated direction is wider than the angle whose cosine is departure_cosine, the cosine of that angle itself being what is compared, never a product of the two vectors as read, whose micrometre rounding is no part of the angle), so that a heading change made by following a carrier whose direction bends with the road is not counted. Where x's footprint overlaps a lane, the lane's direction decides, and a roadway beneath it, whether it carries no direction (its lanes being written) or carries one (a one-way roadway), neither decides nor makes the reading unknown. It is false where the heading change lies outside that band, or where at no observation of the window x's heading departed from the direction of a lane it overlapped or, where it overlapped no lane, of a roadway it overlapped; it is unknown where the heading change is unknown (a yaw rate missing or the window sampled too sparsely), or where no departure is known and one that could decide it is unknown (a heading, a direction or an occupancy not observed, or a roadway carrying no direction where x overlaps no lane). The act begins within the window behind the observation at which it is recognized. The act is recognized at the observation at which both conditions become true together. The concept holds at every later observation while both conditions still hold, and ends when the heading change over the window leaves the band or the window no longer contains a departure. Heading change before the first observation of the trace is not counted: the window is cut there. Not denoted: a turn to the right, a lane change (its heading change stays below the bound), a road user following a leftward bend of the road, or the place where the turn is made, which the caller states.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x's signed heading change over the window behind the observation (prim.heading_change with the formal window; degrees, left positive, integrated from the yaw rate over every movement, forward or backing) is at least the formal min_turn_angle and at most a full turn less min_turn_angle: atoms ['prim.heading_change'], concepts []
    at some observation of that same window, x's heading departed from the designated direction of the carrier x's footprint overlapped there: of a lane it overlapped, or, where it overlapped no lane, of a roadway it overlapped (drv.motion.heading_departs_carrier with the formal departure_cosine, over every lane and every roadway of the scene: the angle between the direction x's body points and the carrier's designated direction is wider than the angle whose cosine is departure_cosine, the cosine of that angle itself being what is compared, never a product of the two vectors as read, whose micrometre rounding is no part of the angle): atoms ['kin.time', 'rel.occupies', 'st.lane', 'st.roadway'], concepts ['drv.motion.heading_departs_carrier']

  Literals the contract states (declared; written through a `Units` constructor):
    360 deg — a geometric constant: a full turn, 360 degrees; the band's upper end is a full turn less min_turn_angle, so that a loop that brings x back toward its first direction is no turn

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    hc        := prim_heading_change(x; window)
    band      := hc ≥ min_turn_angle ∧ hc ≤ 360 deg − min_turn_angle
    departure := (∃ lane l. occupies(x,l) ∧ heading_departs_carrier(x,l; departure_cosine))
                 ∨ (¬ ∃ lane l. occupies(x,l)
                    ∧ ∃ roadway r. occupies(x,r) ∧ heading_departs_carrier(x,r; departure_cosine))
    body      := band ∧ onceWithin(time, window, x, departure)
  The lane and roadway quantifiers range over every lane and roadway of the scene (and the kinds
  refining them), as the contract states; the bound carrier is anchored to x by rel_occupies.
  Where x overlaps a lane, `¬ onLane` is false, so the roadway branch is false whatever the
  roadway's direction (none, or a one-way direction): it neither decides nor makes the reading
  unknown. Where x overlaps no lane, a roadway carrying no direction leaves its departure
  unknown, as the contract states. The window of (2) is the formal window, measured in time
  (kin_time) and cut at the first observation, the same window prim_heading_change integrates
  over. Kleene conjunction and disjunction throughout. The cosine comparison is the accepted
  concept's, called with the record's arguments. No choice was left open: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.turned_left_off_carrier

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pMinTurnAngle : Term := .param "min_turn_angle"
def pDepartureCosine : Term := .param "departure_cosine"

/-- x's signed heading change over the window behind the observation (degrees, left positive),
    integrated from the yaw rate, the window cut at the first observation. -/
def headingChange : Term := .quantity "prim_heading_change" [aX] [pWindow]

/-- A full turn: the declared geometric constant 360 deg. -/
def fullTurn : Term := .lit (Units.degrees 360) .degree

/-- (1) The band: at least min_turn_angle, at most a full turn less min_turn_angle. -/
def band : Formula :=
  .and (.cmp headingChange .ge pMinTurnAngle)
       (.cmp headingChange .le (.sub fullTurn pMinTurnAngle))

/-- x's heading departs the direction of some lane its footprint overlaps. -/
def departsLane : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [aX, .var "l"] [])
          (.derived "drv_motion_heading_departs_carrier" [aX, .var "l"] [pDepartureCosine]))

/-- x's footprint overlaps some lane. -/
def onLane : Formula :=
  .existsRegion (.lit "lane") "l" (.atom "rel_occupies" [aX, .var "l"] [])

/-- x's heading departs the direction of some roadway its footprint overlaps. -/
def departsRoadway : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [aX, .var "r"] [])
          (.derived "drv_motion_heading_departs_carrier" [aX, .var "r"] [pDepartureCosine]))

/-- At one observation: a departure from the lane x overlaps, or, where it overlaps no lane, from
    the roadway it overlaps. Where x overlaps a lane the roadway branch is false whatever the
    roadway carries, so it neither decides nor makes the reading unknown. -/
def departure : Formula := .or departsLane (.and (.not onLane) departsRoadway)

/-- (2) At some observation of the same window behind (cut at the first observation), a departure. -/
def departedInWindow : Formula := .onceWithin .time pWindow "x" departure

def body : Formula := .and band departedInWindow

def concept : Concept :=
  { id := "drv.motion.turned_left_off_carrier"
    contract := "Road user x has turned to the left at an observation: over the window behind the observation the direction its body points has turned counter-clockwise through at least a turn bound, in a turn made off the direction of the way and not by following the bend of a carrier. It holds at an observation where (1) x's signed heading change over the window behind the observation (prim.heading_change with the formal window; degrees, left positive, integrated from the yaw rate over every movement, forward or backing) is at least the formal min_turn_angle and at most a full turn less min_turn_angle, so that a turn short of the bound, a turn to the right and a loop that brings x back toward its first direction are excluded; and (2) at some observation of that same window, x's heading departed from the designated direction of the carrier x's footprint overlapped there: of a lane it overlapped, or, where it overlapped no lane, of a roadway it overlapped (drv.motion.heading_departs_carrier with the formal departure_cosine, over every lane and every roadway of the scene: the angle between the direction x's body points and the carrier's designated direction is wider than the angle whose cosine is departure_cosine, the cosine of that angle itself being what is compared, never a product of the two vectors as read, whose micrometre rounding is no part of the angle), so that a heading change made by following a carrier whose direction bends with the road is not counted. Where x's footprint overlaps a lane, the lane's direction decides, and a roadway beneath it, whether it carries no direction (its lanes being written) or carries one (a one-way roadway), neither decides nor makes the reading unknown. It is false where the heading change lies outside that band, or where at no observation of the window x's heading departed from the direction of a lane it overlapped or, where it overlapped no lane, of a roadway it overlapped; it is unknown where the heading change is unknown (a yaw rate missing or the window sampled too sparsely), or where no departure is known and one that could decide it is unknown (a heading, a direction or an occupancy not observed, or a roadway carrying no direction where x overlaps no lane). The act begins within the window behind the observation at which it is recognized. The act is recognized at the observation at which both conditions become true together. The concept holds at every later observation while both conditions still hold, and ends when the heading change over the window leaves the band or the window no longer contains a departure. Heading change before the first observation of the trace is not counted: the window is cut there. Not denoted: a turn to the right, a lane change (its heading change stays below the bound), a road user following a leftward bend of the road, or the place where the turn is made, which the caller states."
    definition := none
    args := [("x", .track)]
    params := [⟨"window", .second⟩, ⟨"min_turn_angle", .degree⟩, ⟨"departure_cosine", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.turned_left_off_carrier
