/-
  LVMC_11_30_050 — LVMC-11-30-050

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (subject): No pedestrian
    c2 (obligation): shall cross a roadway at any place other than by a route at right angles to the curb or by the shortest route to the opposite curb
    c3 (exception): except in a crosswalk

  Elements (span → atoms, derived):
    c1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c2: atoms ['rel.occupies', 'st.roadway', 'st.lane'], derived ['drv.motion.at_rest', 'drv.motion.moves_along_carrier', 'drv.motion.moves_across_carrier']
    c3: atoms ['rel.occupies', 'st.crosswalk'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_050

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingRouteAngleTolerance : Term := .param "p.crossing_route_angle_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    c1: the aggregate atom `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    c2 (crossing, applicability part): s occupies some roadway; s is not at rest
        (drv_motion_at_rest with p.halt_speed_tolerance); s occupies some lane l along which it does
        not move (drv_motion_moves_along_carrier s l with p.halt_speed_tolerance and
        p.pedestrian_along_way_tolerance is false).
    c2 (route, obligation): for every lane l that s occupies, s moves across l
        (drv_motion_moves_across_carrier s l with p.halt_speed_tolerance and
        p.crossing_route_angle_tolerance). Both alternatives of the words ("at right angles to the
        curb", "shortest route to the opposite curb") are this one reading, as the record states.
    c3 (lifts_duty): s occupies no crosswalk, negated in the applicability. It speaks of the road
        user's place, not of the selected lane, so it stays in the applicability alone.
  No choice beyond the record's own narrowing was made.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- c2: s on a roadway. -/
def onRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- c3: s in a crosswalk. -/
def inCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "c" (.atom "rel_occupies" [vS, .var "c"] [])

/-- c2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- c2: s occupies some lane along which it does not move. -/
def notAlongSomeLane : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, .var "l"] [])
      (.not (.derived "drv_motion_moves_along_carrier" [vS, .var "l"]
        [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

/-- Applicability: c2 (crossing a roadway) and c3 (exception, lifts_duty: negated): except in a crosswalk -/
def applicability : Formula :=
  .and onRoadway
    (.and (.not inCrosswalk)
      (.and (.not atRest) notAlongSomeLane))

/-- Obligation: c2 (obligation): shall cross a roadway at any place other than by a route at right angles to the curb or by the shortest route to the opposite curb -/
def obligation : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, .var "l"] [])
      (.derived "drv_motion_moves_across_carrier" [vS, .var "l"]
        [pHaltSpeedTolerance, pCrossingRouteAngleTolerance]))

def rule : Rule :=
  { id := "LVMC_11_30_050"
    laws := ["LVMC-11-30-050"]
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

end TrafficSpec.Rules.LVMC_11_30_050
