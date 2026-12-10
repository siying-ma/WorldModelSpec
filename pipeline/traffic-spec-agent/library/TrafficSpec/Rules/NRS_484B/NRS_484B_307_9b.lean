/-
  NRS_484B_307_9b — NRS-484B-307-9b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    k1 (trigger): 9. Where the signal is a steady red with a green turn arrow
    k2 (subject): (b) A person driving a motorcycle, moped or trimobile or riding a bicycle, an electric bicycle or an electric scooter
    k3 (condition): facing the signal
    k4 (permission): may proceed straight through or turn in the direction opposite that indicated by the green turn arrow if
    k5 (condition): (1) The person stops before entering the crosswalk on the nearest side of the intersection
    k6 (condition): where the sign or pavement marking indicates where the stop must be made
    k7 (condition): or, in the absence of any such crosswalk, sign or marking, before entering the intersection
    k8 (condition): (2) The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device
    k9 (condition): and the signal does not change because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter
    k10 (condition): (3) No other device at the place prohibits the turn, if applicable; and
    k11 (condition): (4) The person yields the right-of-way
    k12 (condition): to pedestrians
    k13 (condition): lawfully within an adjacent crosswalk
    k14 (condition): and to other traffic
    k15 (condition): lawfully using the intersection

  Elements (span → atoms, derived):
    k1: atoms ['dev.traffic_signal'], derived []
    k2: atoms ['ru.aggregate=DEF-NRS-484A-135::motorcycle', 'ru.aggregate=DEF-NRS-484A-125::moped', 'ru.trimobile', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    k3: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    k4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region', 'drv.motion.heading_change_since_entry']
    k5: atoms ['drv.motion.at_rest', 'prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_direction', 'st.region_geometry'], derived []
    k6: atoms ['st.stop_line', 'st.entrance_of', 'prim.region_offset_along', 'st.region_geometry'], derived []
    k7: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.region_geometry'], derived []
    k8: atoms ['drv.motion.at_rest', 'dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    k9: atoms ['dev.traffic_signal', 'dev.governs', 'ru.aggregate=DEF-NRS-484A-135::motorcycle', 'ru.aggregate=DEF-NRS-484A-125::moped', 'ru.trimobile', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    k10: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.lane'], derived ['drv.motion.heading_change_since_entry']
    k11: atoms ['drv.motion.at_rest', 'kin.accel_longitudinal', 'prim.closest_approach_distance', 'prim.closest_approach_within'], derived []
    k12: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    k13: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    k14: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    k15: atoms ['rel.occupies', 'st.intersection'], derived []

  Literals the text states (each written through its Units constructor):
    k8: 2 count — two

  How each span is written (x an intersection, c a carrier, both bound by the applicability):
    k2/k9 (class): the five admitted aggregates on `s`, or `ru_trimobile s`.
    k3: c is a travel region that enters x (`st_lane_enters c x`) and, per the st.lane_enters
        guard, is a lane, or no lane `s` occupies enters x; the heads that face `s` are those
        that govern c (`dev_governs h c`).
    k1/k9 (`signalHolds`): some head governing c shows circular_red with a green arrow (left
        or right), and no head governing c shows circular_green. It is required at every
        observation of the wait, which is how "does not change" (k9) is read.
    k5/k6/k7 (`place`): the stop line that `st_entrance_of` records as marking c; where none
        does, the crosswalk that marks c; where neither does, x itself. `s` is "before" it when
        its footprint does not overlap it, the region lies ahead along c's direction
        (`prim_region_offset_along` > 0) and the body-to-region distance
        (`st_region_geometry_distance`) is at most p.stop_point_tolerance.
    k8 (`waitEnd`): `waiting` (at rest on c with the signal held) holds now, held at every
        observation since an observation at which `s` was halted at the place on c (`halted`),
        and the rising edges of "a head governing another carrier entering x, one `s` does not
        occupy, shows circular_green or a green arrow" since the wait began are more than the
        literal two.
    k4 (`moving`, `proceeds`): now, and at every observation since the last such wait
        observation, `s` is on c and not at rest, or is in x. Where `s` is in x it has entered
        x (`drv_position_enters_region`, at some observation so far) and its heading change since
        entry (`drv_motion_heading_change_since_entry`, step p.heading_since_step_carla_scene_graph)
        is not a turn toward the arrow (below p.turn_heading_min toward the arrow's side).
    k10 (`turnSideOk`): where the turn made is to the side opposite the arrow (at least
        p.turn_heading_min that way), no regulatory sign of the code prohibiting that side
        governs c with its conditions holding (`prim_conditions_hold`).
    k11–k13 (`yieldsPedestrians`): no pedestrian (DEF-NRS-484A-165) overlapping a crosswalk
        that marks the entrance of a carrier entering x approaches `s` within
        p.pedestrian_crossing_conflict_horizon to a closest-approach distance below
        p.pedestrian_crossing_conflict_clearance while `s` is neither at rest nor slowing at least
        p.conflict_response_deceleration.
    k11/k14/k15 (`yieldsTraffic`): the same with any other member of traffic (DEF-NRS-484A-285)
        overlapping x, horizon p.conflict_horizon, clearance p.conflict_clearance.

  The choice the text left open: the arrow's direction for the turn condition is the arrow a
  head governing c showed at the last wait observation or after (`arrowShown`), read with
  `since` on the movement; the left and right arrows are written as two conditions, each
  applying only where its arrow was so shown.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_9b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

-- Leaves -----------------------------------------------------------------------------------------

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def entersX (r : String) : Formula := .atom "st_lane_enters" [.var r, .var "x"] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
def entranceOf (l r : String) : Formula := .atom "st_entrance_of" [.var l, .var r] []
def agg (u a : String) : Formula := .atom "ru_aggregate" [.var u, .lit a] []

/-- drv.motion.at_rest of `s`. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- drv.motion.heading_change_since_entry of `s` into x. -/
def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, .var "x"] [pHeadingSinceStepCarlaSceneGraph]

def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

def disj : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (disj rest)

-- k2 / k9: the subject's classes ------------------------------------------------------------------

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-135::motorcycle, ru.aggregate=DEF-NRS-484A-125::moped, ru.trimobile, ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  disj [ agg "s" "DEF-NRS-484A-135::motorcycle"
       , agg "s" "DEF-NRS-484A-125::moped"
       , .atom "ru_trimobile" [vS] []
       , agg "s" "DEF-NRS-484A-025::bicycle"
       , agg "s" "DEF-NRS-484B-017::electric_bicycle"
       , agg "s" "DEF-NRS-484B-018::electric_scooter" ]

-- k3: the carrier c, an approach to x -------------------------------------------------------------

/-- c enters x, and is a lane, or no lane `s` occupies enters x (the st.lane_enters guard). -/
def carrierGuard : Formula :=
  .and (entersX "c")
    (.or (.existsRegion (.lit "lane") "l" (.same (.var "l") (.var "c")))
         (.not (.existsRegion (.lit "lane") "l" (.and (occ "s" "l") (entersX "l")))))

-- k1 / k9: steady red with a green turn arrow on the heads governing c -----------------------------

def signalHolds : Formula :=
  .and
    (.existsDevice (.lit "traffic_signal") "h"
      (conj [ governs "h" "c", shows "h" "circular_red"
            , .or (shows "h" "green_arrow(left)") (shows "h" "green_arrow(right)") ]))
    (.forallDevice (.lit "traffic_signal") "h2"
      (.implies (governs "h2" "c") (.not (shows "h2" "circular_green"))))

-- k5 / k6 / k7: the place of the halt -------------------------------------------------------------

/-- `s` is before region `r` along c: not overlapping it, `r` ahead along c's direction, and within
    the stop-point tolerance of it. -/
def before (r : String) : Formula :=
  conj [ .not (occ "s" r)
       , .cmp (.quantity "prim_region_offset_along" [vS, .var r, .var "c"] []) .gt zeroMetres
       , .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le pStopPointTolerance ]

def place : Formula :=
  let lineMarks : Formula := .existsRegion (.lit "stop_line") "sl" (entranceOf "sl" "c")
  let walkMarks : Formula := .existsRegion (.lit "crosswalk") "cw" (entranceOf "cw" "c")
  disj [ .existsRegion (.lit "stop_line") "sl" (.and (entranceOf "sl" "c") (before "sl"))
       , .and (.not lineMarks)
           (.existsRegion (.lit "crosswalk") "cw" (.and (entranceOf "cw" "c") (before "cw")))
       , conj [.not lineMarks, .not walkMarks, before "x"] ]

-- k8: the wait ------------------------------------------------------------------------------------

/-- At rest on c, the signal held. -/
def waiting : Formula := conj [atRest, occ "s" "c", signalHolds]

/-- Halted at the place on c, an approach to x. -/
def halted : Formula := conj [waiting, carrierGuard, place]

/-- A green indication on a head governing another carrier entering x. -/
def crossGreen : Formula :=
  .existsDevice (.lit "traffic_signal") "d2"
    (.existsRegion (.lit "travel_region") "c2"
      (conj [ governs "d2" "c2", entersX "c2", .not (occ "s" "c2")
            , disj [ shows "d2" "circular_green", shows "d2" "green_arrow(left)"
                   , shows "d2" "green_arrow(right)", shows "d2" "green_arrow(straight)"
                   , shows "d2" "green_arrow(u_turn)" ] ]))

/-- The wait complete: waiting since the halt, more than two green rises since it began. -/
def waitEnd : Formula :=
  conj [waiting, .count crossGreen waiting .gt 2, .since waiting halted]

-- k4 / k10: proceeding straight through or opposite the arrow ---------------------------------------

/-- Proceeding: on c and not at rest, or in x. -/
def moving : Formula := .or (.and (occ "s" "c") (.not atRest)) (occ "s" "x")

def arrowShown (dir : String) : Formula :=
  .since moving (.existsDevice (.lit "traffic_signal") "h3"
    (.and (governs "h3" "c") (shows "h3" s!"green_arrow({dir})")))

def prohibits (code : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") "g"
    (conj [ governs "g" "c", .atom "dev_regulatory_sign_code" [.var "g", .lit code] []
          , .derived "prim_conditions_hold" [.var "g", vS] [] ])

/-- Under a left arrow: no turn left; a turn right only where no sign prohibits it. -/
def turnUnderLeft : Formula :=
  .implies (arrowShown "left")
    (.and (.cmp headingChange .lt pTurnHeadingMin)
          (.not (.and (prohibits "no_right_turn") (.cmp headingChange .le (.neg pTurnHeadingMin)))))

/-- Under a right arrow: no turn right; a turn left only where no sign prohibits it. -/
def turnUnderRight : Formula :=
  .implies (arrowShown "right")
    (.and (.cmp headingChange .gt (.neg pTurnHeadingMin))
          (.not (.and (prohibits "no_left_turn") (.cmp headingChange .ge pTurnHeadingMin))))

def proceeds : Formula :=
  .implies (occ "s" "x")
    (conj [ .since .tt (.derived "drv_position_enters_region" [vS, .var "x"] [])
          , turnUnderLeft, turnUnderRight ])

-- k11–k15: yielding -------------------------------------------------------------------------------

/-- `u` approaches `s` to below the clearance within the horizon while `s` neither rests nor slows. -/
def conflict (u : String) (horizon clearance : Term) : Formula :=
  conj [ .derived "prim_closest_approach_within" [vS, .var u] [horizon]
       , .cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [horizon]) .lt clearance
       , .not (.or atRest
                   (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))) ]

def yieldsPedestrians : Formula :=
  .forallUser "p"
    (.implies
      (conj [ .not (.same (.var "p") vS)
            , agg "p" "DEF-NRS-484A-165::pedestrian"
            , .existsRegion (.lit "crosswalk") "cw2"
                (.and (occ "p" "cw2")
                  (.existsRegion (.lit "travel_region") "c3"
                    (.and (entranceOf "cw2" "c3") (entersX "c3")))) ])
      (.not (conflict "p" pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance)))

def yieldsTraffic : Formula :=
  .forallUser "o"
    (.implies
      (conj [.not (.same (.var "o") vS), agg "o" "DEF-NRS-484A-285::traffic", occ "o" "x"])
      (.not (conflict "o" pConflictHorizon pConflictClearance)))

/-- Applicability: k1 (trigger): 9. Where the signal is a steady red with a green turn arrow; k3 (condition): facing the signal; k5 (condition): (1) The person stops before entering the crosswalk on the nearest side of the intersection; k6 (condition): where the sign or pavement marking indicates where the stop must be made; k7 (condition): or, in the absence of any such crosswalk, sign or marking, before entering the intersection; k8 (condition): (2) The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device; k9 (condition): and the signal does not change because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter; k10 (condition): (3) No other device at the place prohibits the turn, if applicable; and; k11 (condition): (4) The person yields the right-of-way; k12 (condition): to pedestrians; k13 (condition): lawfully within an adjacent crosswalk; k14 (condition): and to other traffic; k15 (condition): lawfully using the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (conj [ moving, .since moving waitEnd, proceeds, yieldsPedestrians, yieldsTraffic ]))

/-- Obligation: (no obligation span) — a permission. -/
def obligation : Formula := .tt

def rule : Rule :=
  { id := "NRS_484B_307_9b"
    laws := ["NRS-484B-307-9b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "proceed_after_two_cycles", kind := .permits, shown := .not atRest } ]
    permission := true
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_9b
