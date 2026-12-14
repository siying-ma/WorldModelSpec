/-
  NRS_484B_560_7a — NRS-484B-560-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): 7. It is unlawful for the driver of any vehicle
    a2 (trigger): (a) When crossing at grade any track or tracks of a railroad
    a3 (obligation): to fail to completely cross the track or tracks without stopping
    a4 (condition): due to insufficient: (1) Space for the vehicle on the opposite side of the railroad crossing; or (2) Undercarriage clearance of the vehicle; or
    a6 (definitional): 8. As used in this section, “completely cross” means to travel across a railroad track or tracks in such a manner that the trailing end of the vehicle is 15 feet or more past the nearest rail of the railroad track or tracks

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a2: atoms ['rel.occupies', 'st.railway_crossing'], derived ['drv.position.enters_region']
    a3: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest']
    a4: atoms ['rel.occupies', 'st.railway_crossing'], derived ['drv.motion.at_rest']
    a6: atoms ['st.region_geometry', 'st.railway_crossing', 'rel.occupies'], derived []

  Literals the text states (each written through its Units constructor):
    a6: 15 ft — 15 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_7a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
  a1: the class of `s` is membership of the admitted aggregate DEF-NRS-484A-320::vehicle
      (`ru_aggregate`), the driver read through the vehicle's controlled motion (the record's
      observable reading).
  a2 + a6: applicability. Some railroad crossing `c` (`st.railway_crossing`, kind `railroad`) that
      `s` has not completely crossed: its footprint overlaps `c` now (`rel_occupies`), or `s`
      entered `c` at an earlier observation (`drv.position.enters_region`) and at every observation
      since then the ground distance from its body to `c` (`st_region_geometry_distance`) has stayed
      below the text's 15 ft (`Units.feet 15`). Reaching that distance ends the stretch.
  a4: carried by the same stretch: the halt the obligation forbids is one made while on, or within
      15 ft of, the crossing before completely crossing; the record reads every such halt as one the
      named causes explain.
  a3: obligation. `s` is not at rest (`drv.motion.at_rest`, `p.halt_speed_tolerance`), unless
      (i) the halt is necessary to avoid conflict with other traffic: some other road user of the
      scene, of whatever class, whose centre approaches `s`'s under constant velocities within
      `p.conflict_horizon` (`prim_closest_approach_within`) to a closest-approach centre distance
      below `p.conflict_clearance` (`prim_closest_approach_distance`); or (ii) it complies with
      directions: on a travel region `s`'s footprint overlaps, a governing (`dev_governs`) police
      officer's stop direction (`dev.human_direction` role police_officer, indication stop), stop
      sign, or traffic signal head displaying circular_red, a red arrow (any of its directions:
      the record's `red_arrow` names no direction) or flashing_red.
  No choice beyond the record's was made.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

def vC : Arg := .var "c"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vO : Arg := .var "o"

/-- a6: 15 feet, the text's figure. -/
def completelyCrossed : Term := .lit (Units.feet 15) .metre

/-- a2/a6: `s` has entered crossing `c` and not completely crossed it. -/
def onCrossingStretch : Formula :=
  .or (.atom "rel_occupies" [vS, vC] [])
    (.since (.cmp (.measure "st_region_geometry_distance" [vS, vC]) .lt completelyCrossed)
      (.derived "drv_position_enters_region" [vS, vC] []))

/-- Applicability: a2 (trigger): (a) When crossing at grade any track or tracks of a railroad; a4 (condition): due to insufficient: (1) Space for the vehicle on the opposite side of the railroad crossing; or (2) Undercarriage clearance of the vehicle; or -/
def applicability : Formula :=
  .existsRegion (.lit "railway_crossing") "c"
    (.and (.atom "st_railway_crossing_kind" [vC, .lit "railroad"] []) onCrossingStretch)

/-- The halt (DEF-NRS-484A-260 'any halting, even momentarily'). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Exception: necessary to avoid conflict with other traffic. -/
def avoidsConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
          pConflictClearance)))

def showsStop : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])))))

/-- Exception: in compliance with the directions of a police officer or an official traffic-control
    device governing a travel region `s` occupies. -/
def directed : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.or
        (.existsDevice (.lit "human_direction") "d"
          (.and (.atom "dev_governs" [vD, vR] [])
            (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
              (.atom "dev_human_direction_indication" [vD, .lit "stop"] []))))
        (.or
          (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vR] []))
          (.existsDevice (.lit "traffic_signal") "d"
            (.and (.atom "dev_governs" [vD, vR] []) showsStop)))))

/-- Obligation: a3 (obligation): to fail to completely cross the track or tracks without stopping -/
def obligation : Formula :=
  .or (.not atRest) (.or avoidsConflict directed)

def rule : Rule :=
  { id := "NRS_484B_560_7a"
    laws := ["NRS-484B-560-7a"]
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

end TrafficSpec.Rules.NRS_484B_560_7a
