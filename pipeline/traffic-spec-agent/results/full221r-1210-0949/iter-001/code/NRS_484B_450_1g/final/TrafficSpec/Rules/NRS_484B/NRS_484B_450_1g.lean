/-
  NRS_484B_450_1g — NRS-484B-450-1g

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): A person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): except when necessary to avoid conflict with other traffic
    s6 (exception): or in compliance with law
    s7 (exception): or the directions of a police officer
    s8 (exception): or official traffic-control device
    s9 (boilerplate): in any of the following places:
    s10 (boilerplate): (g)
    s11 (condition): Within 30 feet
    s12 (condition): upon the approach to
    s13 (condition): any official traffic-control signal
    s14 (condition): located at the side of a highway

  How each span is written:
    s2  `ru_subject s` in the applicability: the judged road user (observable reading, agency: the
        plan's).
    s4  class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s13 three device quantifiers, one per member kind (`traffic_signal`, `pedestrian_signal`,
        `railway_signal_or_gate`), each with the same qualification `signalQualifies d`, whatever
        the head displays.
    s14 `dev_mounting d "roadside"`.
    s11 the ground distance from s's body outline to the head's position, computed from
        kin.position, kin.heading (unit, as Core reads it) and kin.extent (full length and width):
        in s's body frame the head lies at (along, across); the distance from the rectangle is at
        most 30 ft exactly where the head lies beside the body (|along| ≤ length/2 and
        |across| − width/2 ≤ 30 ft), in line with it (|across| ≤ width/2 and
        |along| − length/2 ≤ 30 ft), or within 30 ft of the nearest corner
        ((|along| − length/2)² + (|across| − width/2)² ≤ (30 ft)²). Written doubled
        (|t| + |t| against full sizes and 30 ft + 30 ft) so that no figure but the text's 30 ft
        enters the rule, squared so that no root is taken, and without a selection (`cond`).
    s12 for a travel region c s occupies that is a lane, or any travel region where s occupies no
        lane (the record's guard, the lane test written `st_lane c`), the component of
        dev.position − kin.position along st_lane_direction c is positive (written as the head's
        projection exceeding s's reference point's). A carrier without a direction leaves it
        unknown. The carrier quantifier stands outside the head's, so the comparison ties the head
        to s and to c.
    s3  the duty: `not (drv_motion_at_rest s p.halt_speed_tolerance)`.
    s5  (meets_duty) some road user u, not s, of DEF-NRS-484A-285::traffic, either in s's path
        ahead (drv_interaction_in_path_ahead s u) with rel_surface_gap (the distance, no
        component) at most p.queue_standstill_gap, or approaching s within p.conflict_horizon
        (prim_closest_approach_within) to a closest-approach centre distance below
        p.conflict_clearance (prim_closest_approach_distance).
    s6  (meets_duty) `requiredBy .halt "s"`.
    s7  (meets_duty) a human_direction device of role police_officer and indication stop governs a
        travel region s occupies.
    s8  (meets_duty) for a travel region c s occupies that enters an intersection x
        (st_lane_enters c x), s not occupying x, with a stop line or crosswalk recorded as marking
        c's entrance (st_entrance_of line c) at most p.stop_point_tolerance from s's body
        (st_region_geometry_distance), or x itself that near; and a stop sign governing c, or a
        traffic signal governing c showing circular_red, red_arrow(any direction) or flashing_red.
        The carrier is ranged over st.travel_region as the record names it, existentially, with
        no lane guard added (the record states none for this span; rule 3b).
  All exceptions are joined beside the duty: `not at_rest ∨ s5 ∨ s6 ∨ s7 ∨ s8`.

  Literals the text states (each written through its Units constructor):
    s11: 30 ft — 30 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1g

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s11: the text's 30 feet. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

-- s11 ------------------------------------------------------------------------------------------
def subjPos (k : String) : Term := .measure "kin_position" [vS, .lit k]
def subjHeading (k : String) : Term := .measure "kin_heading" [vS, .lit k]
def subjExtent (k : String) : Term := .measure "kin_extent" [vS, .lit k]
def devPos (d : Arg) (k : String) : Term := .measure "dev_position" [d, .lit k]

def dx (d : Arg) : Term := .sub (devPos d "x") (subjPos "x")
def dy (d : Arg) : Term := .sub (devPos d "y") (subjPos "y")

/-- The head's offset along and across s's heading. -/
def alongBody (d : Arg) : Term := .add (.mul (dx d) (subjHeading "x")) (.mul (dy d) (subjHeading "y"))
def acrossBody (d : Arg) : Term := .sub (.mul (dy d) (subjHeading "x")) (.mul (dx d) (subjHeading "y"))

/-- Twice a magnitude: |t| + |t|. -/
def twiceAbs (t : Term) : Term := .add (.abs t) (.abs t)

/-- The outline–head distance is at most 30 ft: the head lies in the body rectangle dilated by
    30 ft — beside it (|along| ≤ length/2, lateral excess ≤ 30 ft), in line with it
    (|across| ≤ width/2, longitudinal excess ≤ 30 ft), or within 30 ft of its nearest corner
    ((|along| − length/2)² + (|across| − width/2)² ≤ (30 ft)²; this last also holds only where the
    distance is at most 30 ft). All doubled, so no figure but the text's enters. -/
def withinThirtyFeet (d : Arg) : Formula :=
  let a2 := twiceAbs (alongBody d)
  let c2 := twiceAbs (acrossBody d)
  let len := subjExtent "length"
  let wid := subjExtent "width"
  let lim : Term := .add thirtyFeet thirtyFeet
  let xa : Term := .sub a2 len
  let xc : Term := .sub c2 wid
  .or (.and (.cmp a2 .le len) (.cmp c2 .le (.add wid lim)))
    (.or (.and (.cmp c2 .le wid) (.cmp a2 .le (.add len lim)))
      (.cmp (.add (.mul xa xa) (.mul xc xc)) .le (.mul lim lim)))

-- s12 ------------------------------------------------------------------------------------------
def dirOf (c : Arg) (k : String) : Term := .measure "st_lane_direction" [c, .lit k]

/-- The head's position projected on c's direction exceeds s's reference point's: the component of
    dev.position − kin.position along the direction is positive. -/
def aheadAlong (c d : Arg) : Formula :=
  .cmp (.add (.mul (devPos d "x") (dirOf c "x")) (.mul (devPos d "y") (dirOf c "y"))) .gt
    (.add (.mul (subjPos "x") (dirOf c "x")) (.mul (subjPos "y") (dirOf c "y")))

-- s13, s14 -------------------------------------------------------------------------------------
/-- Head `d` is mounted roadside, lies ahead of s along carrier `c`'s direction, and is within
    30 feet of s's body outline. -/
def signalQualifies (c d : Arg) : Formula :=
  .and (.atom "dev_mounting" [d, .lit "roadside"] [])
    (.and (aheadAlong c d) (withinThirtyFeet d))

/-- s13: some head of a member kind qualifies on carrier `c`. -/
def signalOn (c : Arg) : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "d" (signalQualifies c (.var "d")))
    (.or (.existsDevice (.lit "pedestrian_signal") "d" (signalQualifies c (.var "d")))
      (.existsDevice (.lit "railway_signal_or_gate") "d" (signalQualifies c (.var "d"))))

/-- Applicability: s11 (condition): Within 30 feet; s12 (condition): upon the approach to; s13 (condition): any official traffic-control signal; s14 (condition): located at the side of a highway.
    The carrier: a lane s occupies, or, where s occupies no lane, another travel region it occupies. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "travel_region") "c"
      (.and (occ vS (.var "c"))
        (.and
          (.or (.atom "st_lane" [.var "c"] [])
            (.not (.existsRegion (.lit "lane") "l" (occ vS (.var "l")))))
          (signalOn (.var "c")))))

-- s3 -------------------------------------------------------------------------------------------
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

-- s5 -------------------------------------------------------------------------------------------
def avoidConflict : Formula :=
  let u : Arg := .var "u"
  .existsUser "u"
    (.and (.not (.same vS u))
      (.and (.atom "ru_aggregate" [u, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, u] [])
            (.cmp (.measure "rel_surface_gap" [vS, u]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, u] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, u] [pConflictHorizon]) .lt
              pConflictClearance)))))

-- s6 -------------------------------------------------------------------------------------------
def complianceWithLaw : Formula := .requiredBy .halt "s"

-- s7 -------------------------------------------------------------------------------------------
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (occ vS (.var "r")) (.atom "dev_governs" [.var "h", .var "r"] [])))))

-- s8 -------------------------------------------------------------------------------------------
def nearS (r : Arg) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, r]) .le pStopPointTolerance

def markNear (c x : Arg) : Formula :=
  .or (.existsRegion (.lit "stop_line") "k" (.and (.atom "st_entrance_of" [.var "k", c] []) (nearS (.var "k"))))
    (.or (.existsRegion (.lit "crosswalk") "w" (.and (.atom "st_entrance_of" [.var "w", c] []) (nearS (.var "w"))))
      (nearS x))

def showsRed (e : Arg) : Formula :=
  let sh (i : String) : Formula := .atom "dev_traffic_signal_shows" [e, .lit i] []
  .or (sh "circular_red")
    (.or (sh "flashing_red")
      (.or (sh "red_arrow(left)")
        (.or (sh "red_arrow(right)")
          (.or (sh "red_arrow(straight)") (sh "red_arrow(u_turn)")))))

def deviceHalt (c : Arg) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "e" (.atom "dev_governs" [.var "e", c] []))
    (.existsDevice (.lit "traffic_signal") "e"
      (.and (.atom "dev_governs" [.var "e", c] []) (showsRed (.var "e"))))

def deviceCompliance : Formula :=
  let c : Arg := .var "c"
  let x : Arg := .var "x"
  .existsRegion (.lit "travel_region") "c"
    (.and (occ vS c)
      (.and
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [c, x] [])
            (.and (.not (occ vS x)) (markNear c x))))
        (deviceHalt c)))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict (.or complianceWithLaw (.or policeDirection deviceCompliance)))

def rule : Rule :=
  { id := "NRS_484B_450_1g"
    laws := ["NRS-484B-450-1g"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1g
