/-
  drv.motion.course_reversal — Road user x has reversed its course at an observation: it has turned "so as to proceed in the opposite direction, whether accomplished by one continuous movement or not", the direction its body points now being opposite, within a tolerance, to the direction it pointed at the start of the window behind, through a turn made off the direction of the way and not by following the bend of a carrier. It holds at an observation where (1) the magnitude of x's signed heading change over the window behind the observation (prim.heading_change with the formal window; degrees, integrated from the yaw rate over every movement, forward or backing, so that a reversal made in several movements counts) is at least the formal reversal_angle and at most a full turn less reversal_angle, so that a turn short of the tolerance and a loop that brings x back toward its first direction are both excluded; and (2) at some observation of that same window, x's heading departed from the designated direction of the carrier x's footprint overlapped there: of a lane it overlapped, or, where it overlapped no lane, of a roadway it overlapped (drv.motion.heading_departs_carrier with the formal departure_cosine, over every lane and every roadway of the scene: the angle between the direction x's body points and the carrier's designated direction is wider than the angle whose cosine is departure_cosine, the cosine of that angle itself being what is compared), so that a heading change made by following a carrier whose direction bends with the road is not counted. Where x's footprint overlaps a lane, the lane's direction decides, and a roadway beneath it, whether it carries no direction (its lanes being written) or carries one (a one-way roadway), neither decides nor makes the reading unknown. It is false where the heading change lies outside that band, or where at no observation of the window x's heading departed from the direction of a lane it overlapped or, where it overlapped no lane, of a roadway it overlapped; it is unknown where the heading change is unknown (a yaw rate missing or the window sampled too sparsely), or where no departure is known and one that could decide it is unknown (a heading, a direction or an occupancy not observed, or a roadway carrying no direction where x overlaps no lane). The act begins within the window behind the observation at which it is recognized. The act is recognized at the observation at which both conditions become true together. The concept holds at every later observation while both conditions still hold, and ends when the heading change over the window leaves the band or the window no longer contains a departure. Heading change before the first observation of the trace is not counted: the window is cut there. Not denoted: a turn to the left or right that does not reverse the course, a road user that follows a bend of the road, the place where the reversal is made (on a highway or elsewhere, which the caller states), backing without turning, or the direction of x's motion along a carrier.

  Based on the posted definition `DEF-NRS-484B-077`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “U-turn” means the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x's signed heading change over the window behind the observation: atoms ['prim.heading_change'], concepts []
    x's heading departed from the designated direction of the carrier x's footprint overlapped there: of a lane it overlapped, or, where it overlapped no lane, of a roadway it overlapped: atoms ['rel.occupies', 'st.lane', 'st.roadway'], concepts ['drv.motion.heading_departs_carrier']

  Literals the contract states (declared; written through a `Units` constructor):
    360 deg — a full turn: the band's upper end is a full turn less reversal_angle, so that a loop returning toward the first direction is no reversal

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    body := inBand ∧ onceWithin(time, window, departure)
    inBand := |prim_heading_change(x, window)| ≥ reversal_angle
              ∧ |prim_heading_change(x, window)| ≤ 360 deg − reversal_angle
    departure := (∃ lane l. occupies(x, l) ∧ heading_departs_carrier(x, l, departure_cosine))
               ∨ (¬(∃ lane l0. occupies(x, l0))
                  ∧ ∃ roadway w. occupies(x, w) ∧ heading_departs_carrier(x, w, departure_cosine))
  The roadway quantifier ranges over every roadway, one-way roadways (which refine st.roadway)
  included. Where x overlaps a lane, the roadway disjunct is false whatever the roadway carries,
  so a roadway with no direction beneath a lane makes nothing unknown and a one-way roadway's
  direction beneath a lane is not counted; where x overlaps no lane, a roadway it overlaps decides,
  and one carrying no direction makes the departure unknown. The departure is read at every
  observation of the same back window as the heading change (onceWithin, cut at the first
  observation). Kleene conjunction: the body is false where either condition is false, unknown
  where neither is false and one is unknown.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.course_reversal

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pReversalAngle : Term := .param "reversal_angle"
def pDepartureCosine : Term := .param "departure_cosine"

/-- The declared literal: a full turn, 360 deg. -/
def fullTurn : Term := .lit (Units.degrees 360) .degree

/-- x's signed heading change over the window behind (prim.heading_change, window cut at the
    first observation, unknown where a yaw rate is missing or the window is sampled too sparsely). -/
def headingChange : Term := .quantity "prim_heading_change" [aX] [pWindow]

/-- (1) |heading change| ≥ reversal_angle and ≤ 360 deg − reversal_angle. -/
def inBand : Formula :=
  .and (.cmp (.abs headingChange) .ge pReversalAngle)
       (.cmp (.abs headingChange) .le (.sub fullTurn pReversalAngle))

/-- x's heading departs from carrier `r`'s designated direction (accepted concept). -/
def departsFrom (r : String) : Formula :=
  .derived "drv_motion_heading_departs_carrier" [aX, .var r] [pDepartureCosine]

/-- x's footprint overlaps some lane. -/
def overlapsLane : Formula :=
  .existsRegion (.lit "lane") "l0" (.atom "rel_occupies" [aX, .var "l0"] [])

/-- A lane x overlaps, whose direction x's heading departs from. -/
def departsLane : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [aX, .var "l"] []) (departsFrom "l"))

/-- Where x overlaps no lane: a roadway (one-way roadways included) x overlaps, whose direction
    x's heading departs from. -/
def departsRoadway : Formula :=
  .and (.not overlapsLane)
    (.existsRegion (.lit "roadway") "w"
      (.and (.atom "rel_occupies" [aX, .var "w"] []) (departsFrom "w")))

/-- At one observation: x's heading departs from the carrier its footprint overlaps there. -/
def departure : Formula := .or departsLane departsRoadway

/-- (1) and (2): the band, and a departure at some observation of the same window behind. -/
def body : Formula :=
  .and inBand (.onceWithin .time pWindow "x" departure)

def concept : Concept :=
  { id := "drv.motion.course_reversal"
    contract := "Road user x has reversed its course at an observation: it has turned \"so as to proceed in the opposite direction, whether accomplished by one continuous movement or not\", the direction its body points now being opposite, within a tolerance, to the direction it pointed at the start of the window behind, through a turn made off the direction of the way and not by following the bend of a carrier. It holds at an observation where (1) the magnitude of x's signed heading change over the window behind the observation (prim.heading_change with the formal window; degrees, integrated from the yaw rate over every movement, forward or backing, so that a reversal made in several movements counts) is at least the formal reversal_angle and at most a full turn less reversal_angle, so that a turn short of the tolerance and a loop that brings x back toward its first direction are both excluded; and (2) at some observation of that same window, x's heading departed from the designated direction of the carrier x's footprint overlapped there: of a lane it overlapped, or, where it overlapped no lane, of a roadway it overlapped (drv.motion.heading_departs_carrier with the formal departure_cosine, over every lane and every roadway of the scene: the angle between the direction x's body points and the carrier's designated direction is wider than the angle whose cosine is departure_cosine, the cosine of that angle itself being what is compared), so that a heading change made by following a carrier whose direction bends with the road is not counted. Where x's footprint overlaps a lane, the lane's direction decides, and a roadway beneath it, whether it carries no direction (its lanes being written) or carries one (a one-way roadway), neither decides nor makes the reading unknown. It is false where the heading change lies outside that band, or where at no observation of the window x's heading departed from the direction of a lane it overlapped or, where it overlapped no lane, of a roadway it overlapped; it is unknown where the heading change is unknown (a yaw rate missing or the window sampled too sparsely), or where no departure is known and one that could decide it is unknown (a heading, a direction or an occupancy not observed, or a roadway carrying no direction where x overlaps no lane). The act begins within the window behind the observation at which it is recognized. The act is recognized at the observation at which both conditions become true together. The concept holds at every later observation while both conditions still hold, and ends when the heading change over the window leaves the band or the window no longer contains a departure. Heading change before the first observation of the trace is not counted: the window is cut there. Not denoted: a turn to the left or right that does not reverse the course, a road user that follows a bend of the road, the place where the reversal is made (on a highway or elsewhere, which the caller states), backing without turning, or the direction of x's motion along a carrier."
    definition := some "DEF-NRS-484B-077"
    args := [("x", .track)]
    params := [⟨"window", .second⟩, ⟨"reversal_angle", .degree⟩, ⟨"departure_cosine", .ratio⟩]
    body := .formula body
    residues := ["The definition's place: the concept denotes the manoeuvre wherever it is made, and the calling rule states the place its words give."]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.course_reversal
