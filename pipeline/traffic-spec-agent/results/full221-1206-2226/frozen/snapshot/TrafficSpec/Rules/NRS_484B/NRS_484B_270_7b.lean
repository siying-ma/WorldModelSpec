/-
  NRS_484B_270_7b — NRS-484B-270-7b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (boilerplate): 7.
    g2 (subject): The operator of a bicycle, an electric bicycle or an electric scooter
    g3 (obligation): shall not: (b) Overtake and pass
    g4 (trigger): a motor vehicle
    g5 (standard): unless the operator can do so safely without endangering himself or herself or the occupants of the motor vehicle

  Elements (span → atoms, derived):
    g2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    g3: atoms [], derived ['drv.interaction.passes_from_behind', 'drv.interaction.wholly_behind']
    g4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_7b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicyclePassingClearance : Term := .param "p.bicycle_passing_clearance"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    g2: the subject's class is the disjunction of the three admitted aggregates, each `ru_aggregate`
        on `s` with the aggregate id as its literal.
    g4: the vehicle passed is a road user `v` other than `s` (`.not (.same s v)`) of the aggregate
        DEF-NRS-484A-130::motor_vehicle.
    g3: overtaking and passing is `drv_interaction_passes_from_behind s v` with
        p.following_heading_tolerance; it is the event the applicability reads. The pass judged is
        the stretch since the latest observation at which `s` lay wholly behind `v`
        (`drv_interaction_wholly_behind s v`), read with `.since` (the latest such observation is the
        one whose following stretch is shortest, so the existential of `since` is it).
    g5: at every observation of that stretch: no contact (`rel_contact s v`), and where the
        projections on the rider's heading share a length (`rel_longitudinal_overlap s v` above zero)
        the lateral component of `rel_surface_gap s v` (across the rider's heading) is at least
        p.bicycle_passing_clearance. The rider is the subject of both relations, as the
        operationalization's convention measures on the rider's heading.
  No choice beyond the record's own narrowings was made.
-/

def vV : Arg := .var "v"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- g4 + g3: `v` is a motor vehicle other than `s`, and `s` passes it from behind here. -/
def passesMotorVehicle : Formula :=
  .and (.not (.same vS vV))
    (.and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-130::motor_vehicle"] [])
      (.derived "drv_interaction_passes_from_behind" [vS, vV] [pFollowingHeadingTolerance]))

/-- Applicability: g4 (trigger): a motor vehicle -/
def applicability : Formula := .existsUser "v" passesMotorVehicle

/-- g5 at one observation: no contact, and the door-and-mirror-zone clearance wherever abreast. -/
def safeHere : Formula :=
  .and (.not (.atom "rel_contact" [vS, vV] []))
    (.implies (.cmp (.measure "rel_longitudinal_overlap" [vS, vV]) .gt zeroMetres)
      (.cmp (.measure "rel_surface_gap" [vS, vV, .lit "lateral"]) .ge pBicyclePassingClearance))

/-- Obligation: g3 (obligation): shall not: (b) Overtake and pass; g5 (standard): unless the operator can do so safely without endangering himself or herself or the occupants of the motor vehicle -/
def obligation : Formula :=
  .forallUser "v"
    (.implies passesMotorVehicle
      (.since safeHere (.derived "drv_interaction_wholly_behind" [vS, vV] [])))

def rule : Rule :=
  { id := "NRS_484B_270_7b"
    laws := ["NRS-484B-270-7b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "safely without endangering himself or herself or the occupants of the motor vehicle"
          concepts := ["rel.contact", "rel.longitudinal_overlap", "rel.surface_gap"]
          params := ["p.bicycle_passing_clearance"]
          convention := "door and mirror zone clearance: throughout the pass, the rider's body does not touch the motor vehicle's and, wherever the two are abreast (projections on the rider's heading sharing a length), the lateral gap between the bodies is at least p.bicycle_passing_clearance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_7b
