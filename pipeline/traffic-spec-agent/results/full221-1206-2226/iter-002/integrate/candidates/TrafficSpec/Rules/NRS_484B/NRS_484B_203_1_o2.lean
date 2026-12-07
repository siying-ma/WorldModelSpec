/-
  NRS_484B_203_1_o2 — NRS-484B-203-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): Drivers of vehicles
    s3 (condition): proceeding in opposite directions
    s4 (sibling): shall pass each other keeping to the right
    s5 (boilerplate): and
    s6 (condition): upon highways having width for not more than one line of traffic in each direction
    s7 (subject): each driver
    s8 (obligation): shall give to the other at least one-half of the paved portion of the highway
    s9 (standard): as nearly as possible

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms [], derived ['drv.interaction.passes_oncoming', 'drv.motion.at_rest']
    s6: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s8: atoms ['rel.occupies', 'st.lane'], derived ['drv.motion.moves_against_carrier', 'drv.position.lateral_intrusion']

  How each span is written:
    s2/s7: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; the other vehicle `o`
      is a road user other than `s` (`not (same s o)`) of the same aggregate.
    s3: `s` and `o` are not at rest (`drv_motion_at_rest` with p.halt_speed_tolerance, negated) and
      pass each other travelling opposite ways (`drv_interaction_passes_oncoming s o` with
      p.oncoming_heading_tolerance).
    s6: some region `l0` of kind lane that `s` occupies (`rel_occupies s l0`) has a count of lanes
      in its direction (`st_lane_adjacency_count l0`) at most the literal one; the opposing lane of
      the obligation is held to the same count bound ("in each direction").
    s8/s9: for every such `o` and every lane `l` that `o` occupies, against whose designated
      direction `s` moves (`drv_motion_moves_against_carrier s l`, p.halt_speed_tolerance,
      p.oncoming_heading_tolerance) and whose count in its direction is at most one, the reach of
      `s`'s body across the boundary of `l` (`drv_position_lateral_intrusion s l`) is at most
      p.half_road_encroachment_tolerance.

  Literals the text states (each written through its Units constructor):
    s6: 1 count — one (no Units constructor carries a count; written `Q.ofInt 1` in unit `.count`)

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_203_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vO : Arg := .var "o"
def vL0 : Arg := .var "l0"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHalfRoadEncroachmentTolerance : Term := .param "p.half_road_encroachment_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s6: the literal "one" line of traffic, a count. -/
def oneLine : Term := .lit (Q.ofInt 1) .count

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- A road user is a vehicle (DEF-NRS-484A-320::vehicle). -/
def isVehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, vehicleAggregate] []

/-- A road user is not at rest. -/
def moving (x : Arg) : Formula := .not (.derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance])

/-- s6: a lane whose count of lanes in its direction is at most one. -/
def oneLineLane (l : Arg) : Formula :=
  .cmp (.measure "st_lane_adjacency_count" [l]) .le oneLine

/-- s2/s3/s7: `o` is another vehicle, not at rest, passing `s` travelling the opposite way. -/
def oncomingVehicle : Formula :=
  .and (.not (.same vS vO))
    (.and (isVehicle vO)
      (.and (moving vO)
        (.derived "drv_interaction_passes_oncoming" [vS, vO] [pOncomingHeadingTolerance])))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle vS

/-- Applicability: s3 (condition): proceeding in opposite directions; s6 (condition): upon highways having width for not more than one line of traffic in each direction -/
def applicability : Formula :=
  .and (moving vS)
    (.and (.existsRegion (.lit "lane") "l0" (.and (.atom "rel_occupies" [vS, vL0] []) (oneLineLane vL0)))
      (.existsUser "o" oncomingVehicle))

/-- Obligation: s8 (obligation): shall give to the other at least one-half of the paved portion of the highway; s9 (standard): as nearly as possible -/
def obligation : Formula :=
  .forallUser "o"
    (.implies oncomingVehicle
      (.forallRegion (.lit "lane") "l"
        (.implies
          (.and (.atom "rel_occupies" [vO, vL] [])
            (.and (.derived "drv_motion_moves_against_carrier" [vS, vL] [pHaltSpeedTolerance, pOncomingHeadingTolerance])
              (oneLineLane vL)))
          (.cmp (.quantity "drv_position_lateral_intrusion" [vS, vL] []) .le pHalfRoadEncroachmentTolerance))))

def rule : Rule :=
  { id := "NRS_484B_203_1_o2"
    laws := ["NRS-484B-203-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as nearly as possible"
          concepts := ["drv.position.lateral_intrusion", "kin.extent"]
          params := ["p.half_road_encroachment_tolerance"]
          convention := "lateral positioning: a vehicle gives the other half as nearly as possible where its body reaches across the centre into the opposing lane by no more than the width of a centre-line marking plus lateral positioning noise; the reach (drv.position.lateral_intrusion, read from the subject's width) enters the bound by degree."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_203_1_o2
