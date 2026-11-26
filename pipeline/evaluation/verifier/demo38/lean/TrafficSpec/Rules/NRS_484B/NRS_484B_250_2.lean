/-
  NRS_484B_250_2 — NRS-484B-250-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (trigger): When two vehicles enter an intersection from different highways
    b2 (standard): at approximately the same time,
    b3 (subject): the driver of the vehicle
    b4 (condition): on the left
    b5 (obligation): shall yield
    b6 (standard): the right-of-way
    b7 (condition): to the vehicle on the right.
    b8 (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4],
    b9 (exception): this section does not apply at intersections controlled by official traffic-control devices
    b10 (exception): or to vehicles approaching each other from opposite directions,
    b11 (exception): when the driver of one of the vehicles is intending to
    b12 (exception): or is making a left turn.

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    b3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b4: atoms ['rel.bearing'], derived []
    b5: atoms [], derived ['drv.motion.at_rest']
    b7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    b9: atoms ['dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    b10: atoms ['st.lane_direction', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.roadway'], derived []
    b12: atoms [], derived ['drv.motion.left_turn']

  Compositions (span → node, as, map):
    b8: NRS_484B_250_4_o1 as unless map {'ego': 'ego'} scopes b9

  How each is written:
    b1/b3: the subject and v are each `ru_aggregate _ "DEF-NRS-484A-320::vehicle"`, v not the
      subject. "enter an intersection": `since (rel_occupies u i) (enters_region u i ∧ …)`: u
      occupies the intersection i continuously since its latest entry. "from" a carrier c (a lane
      or a roadway, quantified by kind, with `st_lane_enters c i`): u occupied c at the
      observation before that entry, written `prev (rel_occupies u c)` with
      `prev φ := rises (¬φ) ∨ (φ ∧ ¬rises φ)` (φ at the observation before, three-valued). "from
      different highways": no highway h with `st_on_way c h ∧ st_on_way c2 h`.
    b2: |sinceRise(rel_occupies ego i) − sinceRise(rel_occupies v i)| ≤ p.simultaneous_entry_window.
    b4/b7: `rel_bearing ego v "right"`, read at the subject's entry observation (inside the ψ of
      the subject's `since`).
    b9 + b8: controlled(i) is some traffic_signal, stop_sign or yield_sign device d with
      `dev_governs d i`, or `dev_governs d cd` for a carrier cd with `st_lane_enters cd i`; the
      exception's content is `controlled(i) ∧ ¬ruleApplies NRS_484B_250_4_o1 {ego ↦ ego}` (the
      unless composition), negated in the selection.
    b10–b12: excepted where the scalar product of `st_lane_direction` of c and c2 is below
      −p.opposite_direction_tolerance and (int.left_turn of ego or of v at i, or
      drv.motion.left_turn of ego or of v); negated in the selection.
    b5/b6: for the selected v, `drv_motion_at_rest ego` or not (prim_closest_approach_within ego v
      ∧ prim_closest_approach_distance ego v < p.right_of_way_clearance), horizon
      p.right_of_way_horizon.
    Applicability: some intersection i, carrier c, vehicle v and carrier c2 satisfying the
    selection. Obligation: for every i, c, v, c2 satisfying the same selection (written again in
    full, the region-specific b9 exception included, rule 3c), the subject yields to v.
  Choices the record left open: none beyond the above; no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pOppositeDirectionTolerance : Term := .param "p.opposite_direction_tolerance"
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pRightOfWayHorizon : Term := .param "p.right_of_way_horizon"
def pSimultaneousEntryWindow : Term := .param "p.simultaneous_entry_window"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTurnWindow : Term := .param "p.turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The aggregate the node claims (b1, b3, b7). -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit aggVehicle] []

/-- A carrier (st.lane or st.roadway, the kinds b1, b9 and b10 name) bound to `c`, some. -/
def carrierEx (c : String) (body : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") c body) (.existsRegion (.lit "roadway") c body)

/-- A carrier bound to `c`, every one. -/
def carrierAll (c : String) (body : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") c body) (.forallRegion (.lit "roadway") c body)

/-- rel.occupies of road user `u` and region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- φ at the observation before (three-valued): φ ceased here, or φ holds here and did not rise. -/
def prev (φ : Formula) : Formula := .or (.rises (.not φ)) (.and φ (.not (.rises φ)))

/-- b1: `u` occupies intersection `i` continuously since its latest entry
    (drv.position.enters_region), having occupied carrier `c` at the observation before that
    entry; `atEntry` is read at the entry observation too. -/
def entered (u i c : String) (atEntry : Formula) : Formula :=
  .since (occ u i)
    (.and (.derived "drv_position_enters_region" [.var u, .var i] [])
      (.and (prev (occ u c)) atEntry))

/-- b9: intersection `i` is controlled by an official traffic-control device: a traffic signal,
    stop sign or yield sign governing `i` or a carrier entering `i`. -/
def controlledBy (kind : String) (i : String) : Formula :=
  .existsDevice (.lit kind) "d"
    (.or (.atom "dev_governs" [.var "d", .var i] [])
      (carrierEx "cd" (.and (.atom "st_lane_enters" [.var "cd", .var i] [])
                            (.atom "dev_governs" [.var "d", .var "cd"] []))))

def controlled (i : String) : Formula :=
  .or (controlledBy "traffic_signal" i) (.or (controlledBy "stop_sign" i) (controlledBy "yield_sign" i))

/-- b9 with the b8 unless composition: the exception's content does not hold where
    NRS_484B_250_4_o1 applies to the subject. -/
def exB9 (i : String) : Formula :=
  .and (controlled i) (.not (.ruleApplies "NRS_484B_250_4_o1" [("ego", "ego")]))

/-- A component of a carrier's designated direction (st.lane_direction). -/
def dir (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- b10: the approach carriers' directions opposed: scalar product below minus the tolerance. -/
def opposed (c c2 : String) : Formula :=
  .cmp (.add (.mul (dir c "x") (dir c2 "x")) (.mul (dir c "y") (dir c2 "y"))) .lt
    (.neg pOppositeDirectionTolerance)

def leftTurn (u : String) : Formula :=
  .derived "drv_motion_left_turn" [.var u] [pTurnWindow, pLeftTurnMinAngle, pYawRateResolution]

/-- b11/b12: one of the two vehicles intends a left turn at `i` or is making one. -/
def turning (i v : String) : Formula :=
  .or (.intent "int.left_turn" vEgo (.var i))
    (.or (.intent "int.left_turn" (.var v) (.var i))
      (.or (leftTurn "ego") (leftTurn v)))

/-- b1, b2, b4, b7, b9–b12: the selection of intersection `i`, the subject's carrier `c`, the
    other vehicle `v` and its carrier `c2`. -/
def sel (i c v c2 : String) : Formula :=
  .and (.atom "st_lane_enters" [.var c, .var i] [])
  (.and (.not (exB9 i))
  (.and (.not (.same (.var v) vEgo))
  (.and (.atom "ru_aggregate" [.var v, .lit aggVehicle] [])
  -- b1, b4/b7: the subject's entry from c, v to its right (rel.bearing) at that entry
  (.and (entered "ego" i c (.atom "rel_bearing" [vEgo, .var v, .lit "right"] []))
  (.and (.atom "st_lane_enters" [.var c2, .var i] [])
  (.and (entered v i c2 .tt)
  -- b1: from different highways
  (.and (.not (.existsRegion (.lit "highway") "h"
          (.and (.atom "st_on_way" [.var c, .var "h"] []) (.atom "st_on_way" [.var c2, .var "h"] []))))
  -- b2: at approximately the same time
  (.and (.cmp (.abs (.sub (.sinceRise (occ "ego" i)) (.sinceRise (occ v i)))) .le pSimultaneousEntryWindow)
  -- b10–b12
  (.not (.and (opposed c c2) (turning i v)))))))))))

/-- Applicability: b1 (trigger): When two vehicles enter an intersection from different highways; b4 (condition): on the left; b7 (condition): to the vehicle on the right.; b9 (exception, lifts_duty: negated): this section does not apply at intersections controlled by official traffic-control devices; b10 (exception, lifts_duty: negated): or to vehicles approaching each other from opposite directions,; b11 (exception, lifts_duty: negated): when the driver of one of the vehicles is intending to; b12 (exception, lifts_duty: negated): or is making a left turn. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "i"
    (carrierEx "c" (.existsUser "v" (carrierEx "c2" (sel "i" "c" "v" "c2"))))

/-- b5/b6: the subject at rest, or not in conflict with `v`. -/
def yields (v : String) : Formula :=
  .or (.derived "drv_motion_at_rest" [vEgo] [pSpeedResolution])
    (.not (.and (.derived "prim_closest_approach_within" [vEgo, .var v] [pRightOfWayHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var v] [pRightOfWayHorizon])
                      .lt pRightOfWayClearance)))

/-- Obligation: b2 (standard): at approximately the same time,; b5 (obligation): shall yield; b6 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i"
    (carrierAll "c" (.forallUser "v" (carrierAll "c2"
      (.implies (sel "i" "c" "v" "c2") (yields "v")))))

def rule : Rule :=
  { id := "NRS_484B_250_2"
    laws := ["NRS-484B-250-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "at approximately the same time"
          concepts := ["drv.position.enters_region"]
          params := ["p.simultaneous_entry_window"]
          convention := "Two entries count as at approximately the same time where the time between them is at most a two-second time headway: the absolute difference of the times since each vehicle's latest entry into the intersection (Term.sinceRise of each one's occupancy) is at most the window, so the comparison moves with the actual difference."
          surrogate := false }
      , { standard := "the right-of-way: precedence where the two approach \"under such circumstances of direction, speed and proximity as to give rise to the danger of a crash\" (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "Time-to-collision conflict criterion of the traffic conflict technique, as in NRS_484B_250_1: conflict where, under constant velocities, the centres reach their closest approach within the horizon at a centre distance below the clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_2
