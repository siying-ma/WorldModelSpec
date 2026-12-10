/-
  NRS_484B_477_2 — NRS-484B-477-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (subject): 2. A person
    f2 (obligation): shall not stop, stand or park
    f3 (subject): a vehicle
    f4 (condition): within an alley
    f5 (condition): in such position as to block the driveway or entrance to any abutting property.

  Elements (span → atoms, derived):
    f1: atoms ['ru.subject'], derived []
    f2: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    f3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f4: atoms ['rel.occupies', 'st.alley'], derived []
    f5: atoms ['rel.occupies', 'st.driveway_or_alley_entrance'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    f1, f3: the class of `s` is the judged road user (`ru_subject`) that is a member of the
      admitted aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    f4: some region of kind `alley` that s's footprint overlaps (`rel_occupies`).
    f5: some region of kind `driveway_or_alley_entrance`, of kind attribute driveway, private_road
      or property (not alley), that s's footprint overlaps; its `private` attribute is not read
      ("any abutting property").
    f2: violated where s is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) and none of the
      three halt exceptions of DEF-NRS-484A-260 holds:
      (a) conflict with other traffic: some other road user o (`same` excludes s) lies in s's path
          ahead (`drv_interaction_in_path_ahead`) with a body gap (`rel_surface_gap`, the distance)
          at most p.queue_standstill_gap, or approaches s within p.conflict_horizon
          (`prim_closest_approach_within`) to a closest-approach centre distance
          (`prim_closest_approach_distance`) below p.conflict_clearance;
      (b) a police officer's stop direction: a `human_direction` device of role police_officer and
          indication stop governing (`dev_governs`) a `travel_region` s occupies;
      (c) an official traffic-control device: a `stop_sign`, or a `traffic_signal` showing
          circular_red, red_arrow (any direction, four disjuncts) or flashing_red, governing a
          `travel_region` c s occupies that enters (`st_lane_enters`) an `intersection` x s does not
          occupy, s within p.stop_point_tolerance (`st_region_geometry_distance`) of x, or of a
          `stop_line` or `crosswalk` l marking c's entrance (`st_entrance_of`).
      The device quantifier is written outermost in (b) and (c), so a scene with no device decides
      the exception false at once.
-/

/-- The admitted aggregate of f3. -/
def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, vehicleAggregate] [])

/-- f4: s's footprint overlaps an alley. -/
def inAlley : Formula :=
  .existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] [])

/-- f5: s's footprint overlaps an entrance to abutting property (driveway, private road or property). -/
def onPropertyEntrance : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and (.atom "rel_occupies" [vS, .var "e"] [])
      (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "driveway"] [])
        (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "private_road"] [])
          (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "property"] []))))

/-- Applicability: f4 (condition): within an alley; f5 (condition): in such position as to block the driveway or entrance to any abutting property. -/
def applicability : Formula := .and inAlley onPropertyEntrance

/-- f2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- f2 exception (a): necessary to avoid conflict with other traffic. -/
def conflictException : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- f2 exception (b): the stop directions of a police officer governing a travel region s occupies. -/
def policeException : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, .var "r"] [])
            (.atom "dev_governs" [.var "h", .var "r"] [])))))

/-- s short of intersection `x` entered through carrier `c` and at its stop point: within the
    tolerance of a stop line or crosswalk marking c's entrance, or of x itself. -/
def atStopPoint : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
      (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
        (.or (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pStopPointTolerance)
          (.or
            (.existsRegion (.lit "stop_line") "l"
              (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
                (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance)))
            (.existsRegion (.lit "crosswalk") "w"
              (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
                (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pStopPointTolerance)))))))

/-- Device `d` governs a carrier s occupies, and s halts at that carrier's stop point. -/
def governsApproach (d : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (.atom "dev_governs" [.var d, .var "c"] []) atStopPoint))

/-- The red indications a halt obeys. -/
def showsRed (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])))))

/-- f2 exception (c): in compliance with an official traffic-control device. -/
def deviceException : Formula :=
  .or (.existsDevice (.lit "stop_sign") "k" (governsApproach "k"))
    (.existsDevice (.lit "traffic_signal") "g" (.and (showsRed "g") (governsApproach "g")))

/-- Obligation: f2 (obligation): shall not stop, stand or park -/
def obligation : Formula :=
  .or (.not atRest) (.or conflictException (.or policeException deviceException))

def rule : Rule :=
  { id := "NRS_484B_477_2"
    laws := ["NRS-484B-477-2"]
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_477_2
