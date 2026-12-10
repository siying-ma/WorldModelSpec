/-
  LVMC_11_52_130_A2 — LVMC-11-52-130-A2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) No person
    a2 (obligation): shall stop, stand or park
    a3 (subject): a vehicle
    a4 (exception): except when necessary to avoid conflict with other traffic
    a5 (exception): in compliance with law
    a6 (exception): or the directions of a police officer or a traffic control device
    a7 (boilerplate): in any of the following places
    p1 (condition): (2) At any place or in any space adjacent to a curb which has been designated and posted as a fire lane pursuant to the City's Fire Code
    p2 (condition): whether the vehicle is attended or unattended
    p3 (condition): and whether the location is on public or private property

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    p1: atoms ['st.curb_zone', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/- How each span is written.
   a1  `ru_subject s` in the applicability: the judged road user is the vehicle.
   a3  the class of `s`: `ru_aggregate s DEF-NRS-484A-320::vehicle`, the aggregate, never its classes.
   p1  some curb zone `z` of kind fire_lane that `s` occupies (`rel_occupies s z`).
   p2, p3  residues (nothing read).
   a4  (lifts_duty, negated in the applicability) some road user `o`, not `s`, of the aggregate
       DEF-NRS-484A-285::traffic, occupying a highway region, lying in `s`'s path ahead
       (drv.interaction.in_path_ahead s o) with the surface gap between the bodies (the distance
       read of rel.surface_gap) at most p.queue_standstill_gap.
   a5  (lifts_duty, negated) `requiredBy .halt "s"`, the record's rule-set operator.
   a6  (lifts_duty, negated) three limbs, as the record lists them:
       (i)  a human_direction device of role police_officer with indication stop governing a
            travel region `s` occupies;
       (ii) a travel region (carrier) `c` that `s` occupies, governed by a stop sign or by a
            traffic signal head showing circular_red, red_arrow(any direction) or flashing_red;
            and an intersection `i` that `c` enters (st_lane_enters c i) and `s` does not occupy,
            with `s`'s body within p.stop_point_tolerance (st_region_geometry_distance) of a stop
            line or a crosswalk recorded as marking `c`'s entrance (st_entrance_of), or, where no
            stop line and no crosswalk marks `c`'s entrance, of `i` itself. "Not in that
            intersection" is read, as the record's applicability sentence states it, for every
            limb of the place; the intersection is fixed through the carrier (st_lane_enters), as
            st.entrance_of's contract requires both relations on one carrier.
       (iii) a railway signal or gate with lights flashing, or gate lowering or down, governing a
            travel region `s` occupies, and `s` occupying no level crossing (st_railway_crossing).
   a2  the obligation: `s` neither at rest (drv.motion.at_rest) nor standing (drv.motion.standing),
       both with speed_tolerance = p.halt_speed_tolerance.
-/

def vO : Arg := .var "o"

def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]
def standing (x : Arg) : Formula := .derived "drv_motion_standing" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- p1: the subject's footprint overlaps a curb zone of kind fire_lane. -/
def inFireLane : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "st_curb_zone_kind" [.var "z", .lit "fire_lane"] [])
          (.atom "rel_occupies" [vS, .var "z"] []))

/-- a4: another road user of the traffic aggregate, on a highway, in the subject's path ahead
    within the standstill gap. -/
def conflictAhead : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
    (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
    (.and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vO, .var "h"] []))
    (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
          (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap)))))

/-- a5: some rule of the library requires the subject to halt here. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- a6 (i): a police officer directing stop, governing a travel region the subject occupies. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
    (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                  (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- A red indication of a traffic signal head. -/
def showsRed (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
       (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])))))

def withinTol (r : Arg) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, r]) .le pStopPointTolerance

/-- The place of the halt a stop sign or a red signal directs on carrier `c`. -/
def haltPlace : Formula :=
  .existsRegion (.lit "intersection") "i"
    (.and (.atom "st_lane_enters" [.var "c", .var "i"] [])
    (.and (.not (.atom "rel_occupies" [vS, .var "i"] []))
          (.or (.existsRegion (.lit "stop_line") "l"
                  (.and (.atom "st_entrance_of" [.var "l", .var "c"] []) (withinTol (.var "l"))))
          (.or (.existsRegion (.lit "crosswalk") "w"
                  (.and (.atom "st_entrance_of" [.var "w", .var "c"] []) (withinTol (.var "w"))))
               (.and (.not (.existsRegion (.lit "stop_line") "l2"
                              (.atom "st_entrance_of" [.var "l2", .var "c"] [])))
               (.and (.not (.existsRegion (.lit "crosswalk") "w2"
                              (.atom "st_entrance_of" [.var "w2", .var "c"] [])))
                     (withinTol (.var "i"))))))))

/-- a6 (ii): a stop sign, or a traffic signal head showing red, governing a carrier the subject
    occupies, the subject at the place of the halt. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
    (.and (.or (.existsDevice (.lit "stop_sign") "d1"
                  (.atom "dev_governs" [.var "d1", .var "c"] []))
               (.existsDevice (.lit "traffic_signal") "d2"
                  (.and (.atom "dev_governs" [.var "d2", .var "c"] []) (showsRed (.var "d2")))))
          haltPlace))

/-- a6 (iii): a railway signal or gate active, governing a carrier the subject occupies, the
    subject not on a level crossing. -/
def railStop : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
               (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
                    (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])))
    (.and (.existsRegion (.lit "travel_region") "k"
            (.and (.atom "dev_governs" [.var "g", .var "k"] [])
                  (.atom "rel_occupies" [vS, .var "k"] [])))
          (.not (.existsRegion (.lit "railway_crossing") "x"
                  (.atom "rel_occupies" [vS, .var "x"] [])))))

def directed : Formula := .or policeStop (.or deviceStop railStop)

/-- Applicability: a4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; a5 (exception, lifts_duty: negated): in compliance with law; a6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; p1 (condition): (2) At any place or in any space adjacent to a curb which has been designated and posted as a fire lane pursuant to the City's Fire Code; p2 (condition): whether the vehicle is attended or unattended; p3 (condition): and whether the location is on public or private property -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
  (.and inFireLane
  (.and (.not conflictAhead)
  (.and (.not requiredHalt)
        (.not directed))))

/-- Obligation: a2 (obligation): shall stop, stand or park -/
def obligation : Formula := .and (.not (atRest vS)) (.not (standing vS))

def rule : Rule :=
  { id := "LVMC_11_52_130_A2"
    laws := ["LVMC-11-52-130-A2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The prohibition binds the halted vehicle whether or not a person is in it; the duty is the same either way, and drv.motion.at_rest does not read occupancy.", "The prohibition binds wherever a posted fire lane is, on public or private property alike; the duty is the same either way, and no atom of the rule reads ownership of the ground."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_130_A2
