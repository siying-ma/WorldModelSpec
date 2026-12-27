/-
  NRS_484B_353_1_o1 — NRS-484B-353-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1.
    a2 (boilerplate): Except as otherwise provided in subsection 2
    a3 (subject): the driver of any vehicle
    a4 (condition): when meeting or overtaking, from either direction
    a5 (condition): any school bus
    a6 (condition): equipped with signs and signals required by law
    a7 (condition): which has stopped to receive or discharge any pupil
    a8 (condition): and is displaying a flashing red light signal visible from the front and rear
    a9 (obligation): shall bring the vehicle to an
    a10 (standard): immediate stop
    a11 (sibling): and shall not attempt to overtake or proceed past the school bus
    a12 (sibling): until the flashing red signal ceases operation
    a13 (boilerplate): 2.
    a14 (exception): The driver of a vehicle upon a divided highway need not stop upon meeting or passing a school bus which is positioned in the other roadway
    a15 (exception): The driver of a vehicle need not stop upon meeting or passing a school bus where traffic is controlled by a traffic officer

  Elements (span → atoms, derived):
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['rel.bearing', 'rel.occupies', 'st.on_way', 'st.highway', 'st.travel_region'], derived []
    a5: atoms ['ru.aggregate=DEF-NRS-484A-230::school_bus'], derived []
    a6: atoms ['sig.warning_lamp'], derived []
    a7: atoms [], derived ['drv.motion.at_rest']
    a8: atoms ['sig.warning_lamp'], derived []
    a9: atoms [], derived ['drv.motion.at_rest']
    a14: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-230::school_bus', 'st.median_or_divider', 'st.roadway', 'st.on_way', 'st.highway', 'rel.occupies'], derived []
    a15: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-230::school_bus', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'st.travel_region', 'rel.occupies'], derived []

  How each span is written:
    a3: the class of s, ru_aggregate DEF-NRS-484A-320::vehicle.
    a4: `onHighway u h`: u occupies (rel_occupies) a travel region lying (st_on_way) on highway h;
      s and b both on one highway h. b lies ahead of s along s's heading within the meeting reach:
      rel_bearing(s, b) longitudinal component ("x") strictly positive and at most
      p.school_bus_approach_reach; the lateral component is not read.
    a5: b is a school bus (ru_aggregate DEF-NRS-484A-230::school_bus); b is other than s by the
      strictly positive longitudinal bearing (a road user lies at bearing zero from itself).
    a6/a8: sig_warning_lamp(b, red, flashing, front) and sig_warning_lamp(b, red, flashing, rear)
      (a6 under the abstraction equipment_specification_of_observed_use).
    a7: drv_motion_at_rest(b, p.halt_speed_tolerance) (the record's observable reading of purpose).
    `situation b` = a4 ∧ a5 ∧ a6/a8 ∧ a7; the applicability requires some b with the situation at the
      observation and Term.sinceRise (situation b) at least p.immediate_stop_window.
    a14 (lifts_duty, inside the quantifier over b, negated): some highway h that s and b are on
      carries a median or divider (st_median_or_divider lying on h), and b occupies a roadway lying
      on h that s does not occupy. The member classes of a14 (vehicle, school bus) are those of s
      and b already stated.
    a15 (lifts_duty, of s, negated in the applicability outside b's quantifier): s, a member of the
      traffic aggregate, occupies a travel region governed (dev_governs) by a human_direction
      device of role police_officer.
    a9/a10: obligation drv_motion_at_rest(s, p.halt_speed_tolerance): the applicability's window
      (p.immediate_stop_window since the situation arose) is the immediacy standard.
    Case approaching_stopped_school_bus (requires halt): when the applicability (tt), shown = s at rest.
  No narrowing is declared: every choice above is the record's own wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_353_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImmediateStopWindow : Term := .param "p.immediate_stop_window"
def pSchoolBusApproachReach : Term := .param "p.school_bus_approach_reach"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggSchoolBus : String := "DEF-NRS-484A-230::school_bus"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- drv.motion.at_rest of `u`. -/
def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [.var u] [pHaltSpeedTolerance]

/-- a4: `u` occupies a travel region lying on highway `h`. -/
def onHighway (u h c : String) : Formula :=
  .existsRegion (.lit "travel_region") c (.and (occ u c) (onWay c h))

/-- a4: s and `b` on one highway. -/
def sameHighway (b : String) : Formula :=
  .existsRegion (.lit "highway") "h" (.and (onHighway "s" "h" "cs") (onHighway b "h" "cb"))

/-- a4: `b` lies ahead of s along s's heading within the meeting reach (rel.bearing longitudinal). -/
def aheadWithinReach (b : String) : Formula :=
  .and (.cmp (.measure "rel_bearing" [vS, .var b, .lit "x"]) .gt zeroMetres)
       (.cmp (.measure "rel_bearing" [vS, .var b, .lit "x"]) .le pSchoolBusApproachReach)

/-- a8: a lit red flashing warning lamp facing front and one facing rear. -/
def redFlashingFrontRear (b : String) : Formula :=
  .and (.atom "sig_warning_lamp" [.var b, .lit "red", .lit "flashing", .lit "front"] [])
       (.atom "sig_warning_lamp" [.var b, .lit "red", .lit "flashing", .lit "rear"] [])

/-- a4, a5, a6, a7, a8: b's situation. -/
def situation (b : String) : Formula :=
  .and (.atom "ru_aggregate" [.var b, .lit aggSchoolBus] [])
   (.and (atRest b)
    (.and (redFlashingFrontRear b)
     (.and (aheadWithinReach b) (sameHighway b))))

/-- a14: on a divided highway s and `b` are on, `b` occupies a roadway s does not occupy. -/
def otherRoadway (b : String) : Formula :=
  .existsRegion (.lit "highway") "hd"
    (.and (onHighway "s" "hd" "ds")
     (.and (onHighway b "hd" "db")
      (.and (.existsRegion (.lit "median_or_divider") "md" (onWay "md" "hd"))
            (.existsRegion (.lit "roadway") "rw"
              (.and (onWay "rw" "hd") (.and (occ b "rw") (.not (occ "s" "rw"))))))))

/-- a15: traffic in a travel region s occupies is controlled by a police officer. -/
def officerControl : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit aggTraffic] [])
    (.existsRegion (.lit "travel_region") "co"
      (.and (occ "s" "co")
        (.existsDevice (.lit "human_direction") "dh"
          (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
                (.atom "dev_governs" [.var "dh", .var "co"] [])))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- Applicability: a4 (condition): when meeting or overtaking, from either direction; a5 (condition): any school bus; a6 (condition): equipped with signs and signals required by law; a7 (condition): which has stopped to receive or discharge any pupil; a8 (condition): and is displaying a flashing red light signal visible from the front and rear; a14 (exception, lifts_duty: negated): The driver of a vehicle upon a divided highway need not stop upon meeting or passing a school bus which is positioned in the other roadway; a15 (exception, lifts_duty: negated): The driver of a vehicle need not stop upon meeting or passing a school bus where traffic is controlled by a traffic officer -/
def applicability : Formula :=
  .and
    (.existsUser "b"
      (.and (situation "b")
       (.and (.cmp (.sinceRise (situation "b")) .ge pImmediateStopWindow)
             (.not (otherRoadway "b")))))
    (.not officerControl)

/-- Obligation: a9 (obligation): shall bring the vehicle to an; a10 (standard): immediate stop -/
def obligation : Formula := atRest "s"

def rule : Rule :=
  { id := "NRS_484B_353_1_o1"
    laws := ["NRS-484B-353-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "approaching_stopped_school_bus"
          kind := .requires .halt
          shown := atRest "s"
          when := .tt } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "immediate stop"
          concepts := ["drv.motion.at_rest"]
          params := ["p.immediate_stop_window", "p.halt_speed_tolerance"]
          convention := "a stop owed at once is immediate where the vehicle is at rest once the stop has been owed for a driver perception-reaction time plus the braking time from an urban speed at a comfortable deceleration"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_353_1_o1
