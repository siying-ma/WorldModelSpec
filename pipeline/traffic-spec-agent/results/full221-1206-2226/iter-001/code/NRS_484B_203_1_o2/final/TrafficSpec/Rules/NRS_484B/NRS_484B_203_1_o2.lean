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

  Literals the text states (each written through its Units constructor):
    s6: 1 count — one

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s2/s7: `ru_aggregate` of the binder (and of the other road user o) with the aggregate id.
    s3: s not at rest (`drv_motion_at_rest` negated, p.halt_speed_tolerance); some road user o,
        not s, a vehicle not at rest, with `drv_interaction_passes_oncoming(s, o)`
        (p.oncoming_heading_tolerance).
    s6: some region l0 of kind lane that s occupies (`rel_occupies`) whose count of lanes in its
        direction (`st_lane_adjacency_count`) is at most the literal one.
    s8/s9: for every such o and every lane l that o occupies, that s moves against
        (`drv_motion_moves_against_carrier`, p.halt_speed_tolerance, p.oncoming_heading_tolerance)
        and whose count is at most one, `drv_position_lateral_intrusion(s, l)` is at most
        p.half_road_encroachment_tolerance.
  The obligation restates the selection of o in full (the applicability's quantifier is not in
  scope there). No reading beyond the record's was chosen.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_203_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHalfRoadEncroachmentTolerance : Term := .param "p.half_road_encroachment_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s6: the literal "one" (line of traffic in each direction), a count. -/
def oneLine : Term := .lit (Units.ratio 1 1) .count

def vehicleId : String := "DEF-NRS-484A-320::vehicle"

/-- s2 / s7: membership of the admitted aggregate `DEF-NRS-484A-320::vehicle`. -/
def isVehicle (x : String) : Formula := .atom "ru_aggregate" [.var x, .lit vehicleId] []

/-- s3: not at rest (moving), `drv.motion.at_rest` with `p.halt_speed_tolerance`. -/
def moving (x : String) : Formula := .not (.derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance])

/-- s6: the lane's count of lanes in its direction is at most the literal one. -/
def oneLineLane (l : String) : Formula :=
  .cmp (.measure "st_lane_adjacency_count" [.var l]) .le oneLine

/-- s3 / s7: the other vehicle `o` — another road user, a vehicle not at rest, passing `s`
    travelling the opposite way (`drv.interaction.passes_oncoming(s, o)`). -/
def otherOncoming (o : String) : Formula :=
  .and (.not (.same vS (.var o)))
    (.and (isVehicle o)
      (.and (moving o)
        (.derived "drv_interaction_passes_oncoming" [vS, .var o] [pOncomingHeadingTolerance])))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- Applicability: s3 (condition): proceeding in opposite directions; s6 (condition): upon highways having width for not more than one line of traffic in each direction -/
def applicability : Formula :=
  .and (moving "s")
    (.and
      (.existsRegion (.lit "lane") "l0"
        (.and (.atom "rel_occupies" [vS, .var "l0"] []) (oneLineLane "l0")))
      (.existsUser "o" (otherOncoming "o")))

/-- Obligation: s8 (obligation): shall give to the other at least one-half of the paved portion of the highway; s9 (standard): as nearly as possible -/
def obligation : Formula :=
  .forallUser "o"
    (.implies (otherOncoming "o")
      (.forallRegion (.lit "lane") "l"
        (.implies
          (.and (.atom "rel_occupies" [.var "o", .var "l"] [])
            (.and (.derived "drv_motion_moves_against_carrier" [vS, .var "l"]
                    [pHaltSpeedTolerance, pOncomingHeadingTolerance])
              (oneLineLane "l")))
          (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "l"] [])
            .le pHalfRoadEncroachmentTolerance))))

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
          concepts := ["drv.position.lateral_intrusion", "kin.extent", "prim.region_lateral_offset"]
          params := ["p.half_road_encroachment_tolerance"]
          convention := "lateral positioning: a vehicle gives the other half as nearly as possible where its body reaches across the centre into the opposing lane by no more than the width of a centre-line marking plus lateral positioning noise; the reach enters the bound by degree."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_203_1_o2
