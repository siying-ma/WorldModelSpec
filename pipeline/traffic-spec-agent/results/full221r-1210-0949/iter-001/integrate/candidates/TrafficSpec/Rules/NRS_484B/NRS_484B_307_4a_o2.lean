/-
  NRS_484B_307_4a_o2 — NRS-484B-307-4a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 4.
    S2 (condition): Where the signal is a green turn arrow alone
    S3 (boilerplate): (a)
    S4 (subject): Vehicular traffic
    S5 (condition): facing the signal
    S6 (sibling): may proceed only in the direction indicated by the arrow signal
    S7 (sibling): so long as the arrow is illuminated
    S8 (subject): but the traffic
    S9 (obligation): must yield the right-of-way
    S10 (condition): to pedestrians
    S11 (condition): lawfully within the adjacent crosswalk
    S12 (condition): and to other traffic
    S13 (condition): lawfully using the intersection

  Elements (span → atoms, derived):
    S2: atoms ['dev.traffic_signal'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.intersection'], derived ['drv.position.enters_region']
    S8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S9: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    S10: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    S11: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    S12: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    S13: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    S4/S8: the class of s is ru_aggregate of DEF-NRS-484A-285::traffic and of DEF-NRS-484A-320::vehicle.
    S2: for some traffic_signal device g, g shows green_arrow(d) for d in {left, right, u_turn} and
        shows none of the other states of dev.traffic_signal (the other green arrows included).
    S5: for some intersection x, (A) s occupies a lane c entering x (st_lane_enters) that g governs,
        or a travel_region c entering x that g governs while s occupies no lane entering x; or
        (B) `since`: s has occupied x at every observation since an observation at which it entered x
        (drv.position.enters_region) while on such an approach (latest entry: an exit breaks `since`).
    S9: the duty owed through each x and g so selected (the selection written again in the
        obligation): for every road user o other than s that is S10/S11 a pedestrian occupying a
        crosswalk recorded (st_entrance_of) as marking the entrance of a travel_region carrier that
        enters x, or S12/S13 traffic occupying x: s at rest (drv.motion.at_rest, p.halt_speed_tolerance),
        or kin_accel_longitudinal ≤ −p.conflict_response_deceleration, or not (closest approach
        within the horizon and closest-approach distance below the clearance), with the pedestrian
        horizon/clearance where o is a pedestrian and the general ones otherwise.
    No choice beyond the record's words was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_4a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables: the intersection `x`, the signal head `g`, the other road user `o`. -/
def vX : Arg := .var "x"
def vG : Arg := .var "g"
def vO : Arg := .var "o"

def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

def agg (who : Arg) (id : String) : Formula := .atom "ru_aggregate" [who, .lit id] []
def occ (who : Arg) (r : String) : Formula := .atom "rel_occupies" [who, .var r] []
def entersX (c : String) : Formula := .atom "st_lane_enters" [.var c, vX] []
def governsG (c : String) : Formula := .atom "dev_governs" [vG, .var c] []
def showsG (i : String) : Formula := .atom "dev_traffic_signal_shows" [vG, .lit i] []

/-- The disjunction of a list of formulas (`ff` for none). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [f] => f
  | f :: fs => .or f (anyOf fs)

/-- Every state a traffic signal head may display (dev.traffic_signal). -/
def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def allStates : List String :=
  ["circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"]
  ++ arrowDirs.map (fun d => s!"green_arrow({d})")
  ++ arrowDirs.map (fun d => s!"yellow_arrow({d})")
  ++ arrowDirs.map (fun d => s!"red_arrow({d})")
  ++ arrowDirs.map (fun d => s!"flashing_yellow_arrow({d})")

/-- S2: g displays green_arrow(dir) and no other state. -/
def arrowAlone (dir : String) : Formula :=
  let st := s!"green_arrow({dir})"
  .and (showsG st) (.not (anyOf ((allStates.filter (· != st)).map showsG)))

/-- S2: a green turn arrow alone: left, right or u_turn. -/
def turnArrowAlone : Formula := anyOf (["left", "right", "u_turn"].map arrowAlone)

/-- S5 at one observation: s overlaps an approach carrier c of x that g governs while g displays a
    green turn arrow alone; lanes first, another travel-region carrier only where s overlaps no
    lane entering x. -/
def laneApproach : Formula :=
  .existsRegion (.lit "lane") "c"
    (.and (occ vS "c") (.and (entersX "c") (.and (governsG "c") turnArrowAlone)))
def noLaneEnters : Formula :=
  .not (.existsRegion (.lit "lane") "l" (.and (occ vS "l") (entersX "l")))
def otherApproach : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ vS "c") (.and (entersX "c") (.and noLaneEnters (.and (governsG "c") turnArrowAlone))))
def approach : Formula := .or laneApproach otherApproach

/-- The selection of x and g: (A) on the approach now, or (B) within x at every observation since
    its latest entry into x, at which entry it was on such an approach. -/
def selection : Formula :=
  .or approach
    (.since (occ vS "x") (.and (.derived "drv_position_enters_region" [vS, vX] []) approach))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (agg vS aggTraffic) (agg vS aggVehicle)

/-- Applicability: S2 (condition): Where the signal is a green turn arrow alone; S5 (condition): facing the signal; S10 (condition): to pedestrians; S11 (condition): lawfully within the adjacent crosswalk; S12 (condition): and to other traffic; S13 (condition): lawfully using the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsDevice (.lit "traffic_signal") "g" selection)

/-- S10–S11: o is a pedestrian whose footprint overlaps a crosswalk recorded as marking the entrance
    of a carrier that enters x. -/
def pedInCrosswalk : Formula :=
  .and (agg vO aggPedestrian)
    (.existsRegion (.lit "crosswalk") "w"
      (.and (occ vO "w")
        (.existsRegion (.lit "travel_region") "e"
          (.and (.atom "st_entrance_of" [.var "w", .var "e"] []) (entersX "e")))))

/-- S12–S13: o is traffic whose footprint overlaps x. -/
def trafficInX : Formula := .and (agg vO aggTraffic) (occ vO "x")

/-- No approach of s and o within the horizon to below the clearance. -/
def noConflict (h c : Term) : Formula :=
  .not (.and (.derived "prim_closest_approach_within" [vS, vO] [h])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [h]) .lt c))

/-- S9: s yields to o: at rest, or decelerating at the conflict-response level, or no conflict. -/
def yieldsTo : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
      (.or (.and (agg vO aggPedestrian)
              (noConflict pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
           (.and (.not (agg vO aggPedestrian)) (noConflict pConflictHorizon pConflictClearance))))

/-- The duty owed through x: to every other road user selected by S10–S13. -/
def dutyAt : Formula :=
  .forallUser "o"
    (.implies (.and (.not (.same vO vS)) (.or pedInCrosswalk trafficInX)) yieldsTo)

/-- Obligation: S9 (obligation): must yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallDevice (.lit "traffic_signal") "g" (.implies selection dutyAt))

def rule : Rule :=
  { id := "NRS_484B_307_4a_o2"
    laws := ["NRS-484B-307-4a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_4a_o2
