/-
  NRS_484B_127_3 — NRS-484B-127-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 3.
    s2 (subject): Motor vehicles
    s3 (condition): being driven upon any highway
    s4 (condition): outside of a business district
    s5 (condition): in a caravan or motorcade
    s6 (subject): whether or not towing other vehicles
    s7 (obligation): shall be operated to allow
    s8 (standard): sufficient space
    s9 (condition): between each such vehicle or combination of vehicles
    s10 (standard): so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.highway'], derived ['drv.motion.at_rest']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles'], derived []
    s7: atoms ['rel.surface_gap'], derived []
    s9: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles'], derived ['drv.interaction.follows']

  Writing:
    class (s2, s6, s9): ru_aggregate motor_vehicle OR combination_of_vehicles, for s and for b.
    s3: some highway region h with rel_occupies s h; not drv_motion_at_rest(s, p.halt_speed_tolerance).
    s4: not asm.in_business_district (unknown where undeclared).
    s5 + s9: some road user b, not s, of the member class, with fact.same_procession_members [s, b]
      and drv_interaction_follows(s, b, p.following_heading_tolerance).
    s7/s8/s10: for every such b, rel_surface_gap(s, b, longitudinal) >=
      p.overtaking_vehicle_length + p.overtaking_reentry_headway * kin_speed(s).
    The selection of b is written identically in applicability and obligation (precedingMember).
    No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOvertakingReentryHeadway : Term := .param "p.overtaking_reentry_headway"
def pOvertakingVehicleLength : Term := .param "p.overtaking_vehicle_length"

def zeroMetres : Term := .lit Q.zero .metre

/-- s2/s6/s9: a member of the procession is a motor vehicle or a combination of vehicles. -/
def memberCls (x : String) : Formula :=
  .or (.atom "ru_aggregate" [.var x, .lit "DEF-NRS-484A-130::motor_vehicle"] [])
      (.atom "ru_aggregate" [.var x, .lit "DEF-NRS-484A-050::combination_of_vehicles"] [])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle, ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles -/
def clsS : Formula := memberCls "s"

/-- s5 + s9: `b`, another motor vehicle or combination of vehicles, declared a member of the same
    caravan or motorcade as `s`, is the road user immediately ahead of `s` in its lane. -/
def precedingMember (b : String) : Formula :=
  .and (.not (.same vS (.var b)))
    (.and (memberCls b)
      (.and (.fact "fact.same_procession_members" [vS, .var b])
        (.derived "drv_interaction_follows" [vS, .var b] [pFollowingHeadingTolerance])))

/-- Applicability: s3 (condition): being driven upon any highway; s4 (condition): outside of a business district; s5 (condition): in a caravan or motorcade; s9 (condition): between each such vehicle or combination of vehicles -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] []))
    (.and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
      (.and (.not (.asm "asm.in_business_district"))
        (.existsUser "b" (precedingMember "b"))))

/-- s8 + s10: the space a vehicle needs to enter and occupy the gap without danger: its own length
    plus the re-entry headway at the procession's speed (the subject's). -/
def requiredSpace : Term :=
  .add pOvertakingVehicleLength (.mul pOvertakingReentryHeadway (.measure "kin_speed" [vS]))

/-- Obligation: s7 (obligation): shall be operated to allow; s8 (standard): sufficient space; s10 (standard): so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger -/
def obligation : Formula :=
  .forallUser "b"
    (.implies (precedingMember "b")
      (.cmp (.measure "rel_surface_gap" [vS, .var "b", .lit "longitudinal"]) .ge requiredSpace))

def rule : Rule :=
  { id := "NRS_484B_127_3"
    laws := ["NRS-484B-127-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_district"]
    intentions := []
    facts := ["fact.same_procession_members"]
    operationalizations :=
      [ { standard := "sufficient space"
          concepts := ["rel.surface_gap"]
          params := ["p.overtaking_vehicle_length"]
          convention := "space for one vehicle: the gap must at least hold the length of a design passenger car entering it"
          surrogate := false }
      , { standard := "so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger"
          concepts := ["kin.speed"]
          params := ["p.overtaking_reentry_headway"]
          convention := "re-entry gap acceptance: an entering vehicle needs a time headway, split between the gap in front of it and the gap behind it, at the procession's speed (kin.speed of the subject) added to its own length; the speed enters the bound by degree."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_3
