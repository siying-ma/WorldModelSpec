/-
  LVMC_11_40_100_o2 — LVMC-11-40-100

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Every person operating a bicycle, electric bicycle, or electric scooter
    s2 (trigger): upon a roadway
    s3 (sibling): shall ride as near to the right-hand side of the roadway
    s4 (sibling): as practicable
    s5 (obligation): exercising
    s6 (standard): due care
    s7 (condition): when passing
    s8 (condition): a standing vehicle
    s9 (condition): or one proceeding in the same direction

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s2: atoms ['rel.occupies', 'st.roadway'], derived []
    s5: atoms ['rel.surface_gap'], derived []
    s7: atoms [], derived ['drv.interaction.passes_alongside']
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.standing']
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.same_direction'], derived ['drv.motion.at_rest']

  How each is written:
    s1: `ru_aggregate s <id>` for each of the three admitted ids, joined by `or`.
    s2: some region of kind `roadway` the subject occupies (`rel_occupies s r`).
    s7: `drv_interaction_passes_alongside s v` (heading p.following_heading_tolerance, speed
        p.halt_speed_tolerance), `v` a road user quantified over the scene.
    s8: `ru_aggregate v DEF-NRS-484A-320::vehicle` and `drv_motion_standing v`.
    s9: `ru_aggregate v DEF-NRS-484A-320::vehicle`, not `drv_motion_at_rest v` (proceeding), and
        `rel_same_direction s v` (p.following_heading_tolerance), as the element maps it.
    s5/s6: for every such `v`, the lateral component of `rel_surface_gap s v` is at least
        p.bicycle_passing_clearance (surrogate operationalization). The obligation restates the
        applicability's whole selection of `v` (s7, s8, s9) as the antecedent.
  No choice beyond the record's: no narrowing declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_100_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicyclePassingClearance : Term := .param "p.bicycle_passing_clearance"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The road user passed, bound by the quantifiers below. -/
def vV : Arg := .var "v"

/-- Class of `s` (s1): one of the three admitted aggregates, each by its id. -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
         (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- s2: the subject's footprint overlaps some roadway. -/
def onRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- s8: `v` a vehicle (admitted aggregate) standing (drv.motion.standing). -/
def standingVehicle : Formula :=
  .and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] [])
       (.derived "drv_motion_standing" [vV] [pHaltSpeedTolerance])

/-- s9: `v` a vehicle proceeding (not at rest) in the same direction as the subject. -/
def proceedingVehicle : Formula :=
  .and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] [])
    (.and (.not (.derived "drv_motion_at_rest" [vV] [pHaltSpeedTolerance]))
          (.atom "rel_same_direction" [vS, vV] [pFollowingHeadingTolerance]))

/-- s7 with s8/s9: the subject passes `v` (drv.interaction.passes_alongside s v), `v` a standing
    vehicle or one proceeding in the same direction. -/
def passedVehicle : Formula :=
  .and (.derived "drv_interaction_passes_alongside" [vS, vV]
          [pFollowingHeadingTolerance, pHaltSpeedTolerance])
       (.or standingVehicle proceedingVehicle)

/-- Applicability: s2 (trigger): upon a roadway; s7 (condition): when passing; s8 (condition): a standing vehicle; s9 (condition): or one proceeding in the same direction -/
def applicability : Formula :=
  .and onRoadway (.existsUser "v" passedVehicle)

/-- Obligation: s5 (obligation): exercising; s6 (standard): due care — for every vehicle so passed,
    the lateral component of the surface gap is at least the passing clearance. -/
def obligation : Formula :=
  .forallUser "v"
    (.implies passedVehicle
      (.cmp (.measure "rel_surface_gap" [vS, vV, .lit "lateral"]) .ge pBicyclePassingClearance))

def rule : Rule :=
  { id := "LVMC_11_40_100_o2"
    laws := ["LVMC-11-40-100"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "due care"
          concepts := ["drv.interaction.passes_alongside", "rel.surface_gap"]
          params := ["p.bicycle_passing_clearance", "p.following_heading_tolerance", "p.halt_speed_tolerance"]
          convention := "door-zone clearance of bicycle facility guidance: a rider passing a standing or slower vehicle keeps a lateral gap of at least the swing of an opened car door (p.bicycle_passing_clearance) between its body and the vehicle's"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_40_100_o2
