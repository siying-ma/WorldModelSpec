/-
  NRS_484B_307_9b — NRS-484B-307-9b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (trigger): 9. Where the signal is a steady red with a green turn arrow:
    b2 (subject): (b) A person driving a motorcycle, moped or trimobile or riding a bicycle, an electric bicycle or an electric scooter
    b3 (condition): facing the signal
    b4 (permission): may proceed straight through or turn in the direction opposite that indicated by the green turn arrow
    b5 (boilerplate): if:
    b6 (condition): (1) The person stops before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made or, in the absence of any such crosswalk, sign or marking, before entering the intersection;
    b7 (condition): (2) The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device
    b8 (condition): and the signal does not change
    b9 (condition): because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter;
    b10 (condition): (3) No other device at the place prohibits the turn, if applicable;
    b11 (boilerplate): and
    b12 (condition): (4) The person yields
    b13 (standard): the right-of-way
    b14 (condition): to pedestrians
    b15 (condition): lawfully within an adjacent crosswalk
    b16 (condition): and to other traffic
    b17 (condition): lawfully using the intersection.

  Elements (span → atoms, derived):
    b1: atoms ['dev.traffic_signal'], derived []
    b2: atoms ['ru.aggregate=DEF-NRS-484A-135::motorcycle', 'ru.aggregate=DEF-NRS-484A-125::moped', 'ru.trimobile', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    b3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    b4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region', 'drv.position.leaves_region', 'drv.motion.heading_change_since_entry']
    b6: atoms ['rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    b7: atoms ['dev.governs', 'dev.traffic_signal', 'st.highway', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    b8: atoms ['dev.governs', 'dev.traffic_signal'], derived []
    b10: atoms ['dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    b12: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    b14: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    b15: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    b16: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    b17: atoms ['rel.occupies', 'st.intersection'], derived []

  Literals the text states (each written through its Units constructor):
    b7: 2 count — two (the bound of `count`, a natural in unit count)

  How each span is written (c the approach carrier, x the intersection, both quantified in the
  applicability and again, with the same selection, in the case's act):
    b2  `clsS`: the five admitted aggregates and the class atom ru_trimobile, disjoined.
    b3  `approach`: c is a travel region whose entrance end is x (st_lane_enters c x); `position`:
        s occupies c, or has occupied x (or is leaving it, drv.position.leaves_region) at every
        observation since it last occupied c (`since`).
    b1/b8  `redArrow c`: a traffic signal head governing c shows circular_red and a green turn arrow
        (green_arrow of left, right or u_turn) and does not show circular_green.
    b6/b7  `waited`: at some observation s was halted at its stopping place
        (drv.position.halted_short_of_entrance_mark s c x) under `redArrow c`, with at least two
        rises (the literal two) of a green indication of a head governing a carrier c2 that enters x
        and lies on a way (st.highway, st.on_way) c does not lie on, counted from the start of the
        latest run of "halted under `redArrow c`"; and `redArrow c` has held at every observation
        since (`since`), which is b8's unchanging signal over the wait and up to the passage.
    b9  residue (the node's).
    b10 `noProhibition`: at the observation s leaves x (drv.position.leaves_region), no regulatory
        sign governing c or x whose conditions hold for s (prim.conditions_hold) is coded
        no_right_turn where the heading change since entry is at most −p.turn_heading_min, or
        no_left_turn where it is at least p.turn_heading_min.
    b12–b17 `yields`: for every other road user o that is a pedestrian occupying a crosswalk that
        marks the entrance of a carrier entering x, or a member of traffic occupying x, and whose
        centre approaches s's within the horizon to below the clearance (the operationalization
        of b13; the pedestrian pair of parameters for a pedestrian, the vehicle pair for traffic),
        s is at rest (drv.motion.at_rest) or decelerating at least p.conflict_response_deceleration.
    b4  the case's act (`shown`): moving (not at rest) and entering x, or leaving x straight
        (|heading change since entry| below p.turn_heading_min) or turned beyond it to the side
        opposite the arrow its head shows.
  Choices the text did not dictate:
    - b4 (in the case's act only): the side opposite a green_arrow(u_turn) is taken as the right,
      the u-turn being made to the left. The gate admits no narrowing on a permission span, so
      this is reported as a doubt (node_report.json), not declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_9b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables. -/
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vH : Arg := .var "h"
def vC2 : Arg := .var "c2"
def vW : Arg := .var "w"
def vG : Arg := .var "g"
def vSg : Arg := .var "sg"
def vO : Arg := .var "o"
def vCw : Arg := .var "cw"
def vC3 : Arg := .var "c3"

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

/-- b7: "two" complete cycles, in unit count. -/
def twoCycles : Nat := 2

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------
def agg (who : Arg) (id : String) : Formula := .atom "ru_aggregate" [who, .lit id] []
def occupies (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []
def laneEnters (c x : Arg) : Formula := .atom "st_lane_enters" [c, x] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []
def shows (d : Arg) (i : String) : Formula := .atom "dev_traffic_signal_shows" [d, .lit i] []
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []
def halted : Formula :=
  .derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX] [pHaltSpeedTolerance, pStopPointTolerance]
/-- The heading change of s since it last entered x (deg, left positive). -/
def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]
def turnedRight : Formula := .cmp headingChange .le (.neg pTurnHeadingMin)
def turnedLeft : Formula := .cmp headingChange .ge pTurnHeadingMin
def straight : Formula := .cmp (.abs headingChange) .lt pTurnHeadingMin

-- ---------------------------------------------------------------------------------------------
-- b2: the subject's class
-- ---------------------------------------------------------------------------------------------
/-- Class of `s`: ru.aggregate=DEF-NRS-484A-135::motorcycle, ru.aggregate=DEF-NRS-484A-125::moped, ru.trimobile, ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  .or (agg vS "DEF-NRS-484A-135::motorcycle")
    (.or (agg vS "DEF-NRS-484A-125::moped")
      (.or (.atom "ru_trimobile" [vS] [])
        (.or (agg vS "DEF-NRS-484A-025::bicycle")
          (.or (agg vS "DEF-NRS-484B-017::electric_bicycle")
            (agg vS "DEF-NRS-484B-018::electric_scooter")))))

-- ---------------------------------------------------------------------------------------------
-- b3: facing the signal — on the approach c into x, or in x having entered it from c
-- ---------------------------------------------------------------------------------------------
def approach : Formula := laneEnters vC vX

/-- s occupies c, or has occupied x (or is leaving it) at every observation since it last occupied c. -/
def position : Formula := .since (.or (occupies vS vX) leavesX) (occupies vS vC)

-- ---------------------------------------------------------------------------------------------
-- b1, b8: a head governing c shows a steady red with a green turn arrow, and no circular green
-- ---------------------------------------------------------------------------------------------
def greenTurnArrow (d : Arg) : Formula :=
  .or (shows d "green_arrow(left)") (.or (shows d "green_arrow(right)") (shows d "green_arrow(u_turn)"))

def redArrow : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (governs vH vC)
      (.and (shows vH "circular_red")
        (.and (greenTurnArrow vH) (.not (shows vH "circular_green")))))

-- ---------------------------------------------------------------------------------------------
-- b6, b7: halted at the stopping place while the intersecting way's heads turned green twice
-- ---------------------------------------------------------------------------------------------
/-- A head governing a carrier c2 of the intersecting way (a way c does not lie on) that enters x
    shows a green indication. -/
def crossGreen : Formula :=
  .existsRegion (.lit "travel_region") "c2"
    (.and (laneEnters vC2 vX)
      (.existsRegion (.lit "highway") "w"
        (.and (.atom "st_on_way" [vC2, vW] [])
          (.and (.not (.atom "st_on_way" [vC, vW] []))
            (.existsDevice (.lit "traffic_signal") "g"
              (.and (governs vG vC2)
                (.or (shows vG "circular_green")
                  (.or (shows vG "green_arrow(left)")
                    (.or (shows vG "green_arrow(right)")
                      (.or (shows vG "green_arrow(straight)") (shows vG "green_arrow(u_turn)")))))))))))

/-- The wait complete: halted at the stopping place under the red with the arrow, and the
    intersecting way's green indications rose at least two times since that halt began. -/
def waitComplete : Formula :=
  .and halted (.and redArrow (.count crossGreen (.and halted redArrow) .ge twoCycles))

/-- b6–b8: the wait was completed, and the red with the arrow has held at every observation since. -/
def waited : Formula := .since redArrow waitComplete

-- ---------------------------------------------------------------------------------------------
-- b10: no other device prohibits the turn
-- ---------------------------------------------------------------------------------------------
def prohibitingSign : Formula :=
  .existsDevice (.lit "regulatory_sign") "sg"
    (.and (.or (governs vSg vC) (governs vSg vX))
      (.and (.derived "prim_conditions_hold" [vSg, vS] [])
        (.or (.and (.atom "dev_regulatory_sign_code" [vSg, .lit "no_right_turn"] []) turnedRight)
          (.and (.atom "dev_regulatory_sign_code" [vSg, .lit "no_left_turn"] []) turnedLeft))))

def noProhibition : Formula := .implies leavesX (.not prohibitingSign)

-- ---------------------------------------------------------------------------------------------
-- b12–b17 with b13's operationalization: yielding to pedestrians and other traffic
-- ---------------------------------------------------------------------------------------------
def pedestrianInAdjacentCrosswalk : Formula :=
  .and (agg vO "DEF-NRS-484A-165::pedestrian")
    (.existsRegion (.lit "crosswalk") "cw"
      (.and (occupies vO vCw)
        (.existsRegion (.lit "travel_region") "c3"
          (.and (.atom "st_entrance_of" [vCw, vC3] []) (laneEnters vC3 vX)))))

def pedestrianConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vO] [pPedestrianCrossingConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

def trafficConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt pConflictClearance)

def conflict : Formula :=
  .or (.and pedestrianInAdjacentCrosswalk pedestrianConflict)
    (.and (agg vO "DEF-NRS-484A-285::traffic") (.and (occupies vO vX) trafficConflict))

def yieldingConduct : Formula :=
  .or atRest (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

def yields : Formula :=
  .forallUser "o" (.implies (.and (.not (.same vO vS)) conflict) yieldingConduct)

-- ---------------------------------------------------------------------------------------------
-- Applicability and the permitted act
-- ---------------------------------------------------------------------------------------------
/-- Applicability: b1 (trigger): 9. Where the signal is a steady red with a green turn arrow:; b3 (condition): facing the signal; b6 (condition): (1) The person stops before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made or, in the absence of any such crosswalk, sign or marking, before entering the intersection;; b7 (condition): (2) The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device; b8 (condition): and the signal does not change; b9 (condition): because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter;; b10 (condition): (3) No other device at the place prohibits the turn, if applicable;; b12 (condition): (4) The person yields; b14 (condition): to pedestrians; b15 (condition): lawfully within an adjacent crosswalk; b16 (condition): and to other traffic; b17 (condition): lawfully using the intersection. -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and approach (.and position (.and waited (.and noProhibition yields)))))

/-- Obligation: none — a permission. -/
def obligation : Formula := .tt

/-- b4: straight through, or turned beyond p.turn_heading_min to the side opposite the arrow the
    head governing c shows (a u-turn arrow's opposite side read as the right). -/
def permittedDirection : Formula :=
  .or straight
    (.existsDevice (.lit "traffic_signal") "h"
      (.and (governs vH vC)
        (.or (.and (.or (shows vH "green_arrow(left)") (shows vH "green_arrow(u_turn)")) turnedRight)
          (.and (shows vH "green_arrow(right)") turnedLeft))))

/-- b4, the permitted act: moving from the approach c into x, or out of x straight or opposite the
    arrow. -/
def proceeds : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and approach
        (.and position
          (.and (.not atRest) (.or entersX (.and leavesX permittedDirection))))))

def rule : Rule :=
  { id := "NRS_484B_307_9b"
    laws := ["NRS-484B-307-9b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "proceed_on_unchanging_red_arrow"
          kind := .permits
          shown := proceeds
          when := .tt } ]
    permission := true
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: DEF-NRS-484A-210 'approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_clearance", "p.pedestrian_crossing_conflict_horizon", "p.conflict_clearance", "p.conflict_horizon", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a danger of a crash exists where, under constant velocities, the two centres approach within the time-to-collision horizon to below the conflict clearance; precedence is granted by being at rest or decelerating at least the conflict response deceleration"
          surrogate := false } ]
    residues := ["The cause of a device's indication is not observable; the ontology reads it through the outcome it explains, the indication held over the wait, which b8 already carries; the words add no condition beyond that outcome."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_9b
