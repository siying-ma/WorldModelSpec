/-
  NRS_484B_127_3 — NRS-484B-127-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Motor vehicles
    s2 (trigger): being driven upon any highway
    s3 (trigger): outside of a business district
    s4 (trigger): in a caravan or motorcade,
    s5 (condition): whether or not towing other vehicles,
    s6 (obligation): shall be operated to allow sufficient space between each such vehicle or combination of vehicles
    s7 (standard): so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s2: atoms ['st.highway', 'rel.occupies'], derived []
    s6: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'rel.surface_gap', 'st.lane'], derived ['drv.interaction.following']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_3

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pEntryVehicleLength : Term := .param "p.entry_vehicle_length"
def pMergeAcceptHeadway : Term := .param "p.merge_accept_headway"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: the binder class `ru_aggregate ego "DEF-NRS-484A-130::motor_vehicle"`.
    s2: some region of kind `highway` the subject occupies (`rel_occupies ego h`); "being driven"
        is the record's observable reading (controlled motion), carried by the following
        concept's own speed test.
    s3: the declared assumption `asm.outside_business_district`.
    s4: the declared fact `fact.same_travel_group (ego, m)` of the pair.
    s5: residue (no restriction).
    s6: the member selection — a road user `m`, not the subject, and a region `l` of kind `lane`
        such that `drv_interaction_following ego m l` (p.same_direction_tolerance,
        p.speed_resolution), `m` is of DEF-NRS-484A-130::motor_vehicle or of
        DEF-NRS-484A-050::combination_of_vehicles, and the fact of s4 holds. The applicability asks
        that some such pair exist; the obligation repeats the whole selection under `forallUser`
        / `forallRegion` (every such member and lane).
    s7: the longitudinal surface gap `rel_surface_gap ego m "longitudinal"` is at least
        p.entry_vehicle_length + 2 × p.merge_accept_headway × kin_speed ego; the factor 2 is
        written as the sum of the two headway terms (no numeric literal is declared).
  No choice beyond the record's was made: `narrowings` is empty.
-/

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- s2: the subject's footprint overlaps a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vEgo, .var "h"] [])

/-- s6 (with s4): road user `m` is a fellow member of the caravan the subject follows directly in
    lane `l`. -/
def memberFollowed (m l : String) : Formula :=
  .and (.not (.same vEgo (.var m)))
    (.and (.derived "drv_interaction_following" [vEgo, .var m, .var l]
            [pSameDirectionTolerance, pSpeedResolution])
      (.and (.or (.atom "ru_aggregate" [.var m, .lit "DEF-NRS-484A-130::motor_vehicle"] [])
                 (.atom "ru_aggregate" [.var m, .lit "DEF-NRS-484A-050::combination_of_vehicles"] []))
            (.fact "fact.same_travel_group" [vEgo, .var m])))

/-- Applicability: s2 (trigger): being driven upon any highway; s3 (trigger): outside of a business district; s4 (trigger): in a caravan or motorcade,; s5 (condition): whether or not towing other vehicles, -/
def applicability : Formula :=
  .and onHighway
    (.and (.asm "asm.outside_business_district")
      (.existsUser "m" (.existsRegion (.lit "lane") "l" (memberFollowed "m" "l"))))

/-- s7: the gap the entering vehicle and its two accepted headways need at the subject's speed. -/
def requiredGap : Term :=
  let headwayRun : Term := .mul pMergeAcceptHeadway (.measure "kin_speed" [vEgo])
  .add pEntryVehicleLength (.add headwayRun headwayRun)

/-- Obligation: s6 (obligation): shall be operated to allow sufficient space between each such vehicle or combination of vehicles; s7 (standard): so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger. -/
def obligation : Formula :=
  .forallUser "m" (.forallRegion (.lit "lane") "l"
    (.implies (memberFollowed "m" "l")
      (.cmp (.measure "rel_surface_gap" [vEgo, .var "m", .lit "longitudinal"]) .ge requiredGap)))

def rule : Rule :=
  { id := "NRS_484B_127_3"
    laws := ["NRS-484B-127-3"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.outside_business_district"]
    intentions := []
    facts := ["fact.same_travel_group"]
    operationalizations :=
      [ { standard := "sufficient space … so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger"
          concepts := ["kin.speed", "rel.surface_gap"]
          params := ["p.entry_vehicle_length", "p.merge_accept_headway"]
          convention := "Gap-acceptance convention for a vehicle entering a gap between two vehicles: the gap must hold the entering vehicle's length plus an accepted headway ahead of and behind it at the subject's speed: the longitudinal surface gap to the member followed is at least p.entry_vehicle_length + 2 × p.merge_accept_headway × v_subject, the speed entering by its degree."
          surrogate := false } ]
    residues := ["The duty is the same whether or not the motor vehicle tows other vehicles: the words state no restriction."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_3
