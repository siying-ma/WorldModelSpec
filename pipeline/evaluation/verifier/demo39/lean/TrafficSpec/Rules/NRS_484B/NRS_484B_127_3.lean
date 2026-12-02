/-
  NRS_484B_127_3 — NRS-484B-127-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    y0 (boilerplate): 3.
    y1 (subject): Motor vehicles
    y2 (trigger): being driven upon any highway
    y3 (condition): outside of a business district
    y4 (condition): in a caravan or motorcade
    y5 (condition): whether or not towing other vehicles
    y6 (obligation): shall be operated to allow sufficient space between each such vehicle or combination of vehicles
    y7 (standard): so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger

  Elements (span → atoms, derived):
    y1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    y2: atoms ['st.highway', 'rel.occupies'], derived []
    y6: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'rel.surface_gap'], derived ['drv.interaction.following']

  How each is written:
    y1: binder class `ru_aggregate ego "DEF-NRS-484A-130::motor_vehicle"`.
    y2: `existsRegion highway h (rel_occupies ego h)`; "being driven" is the record's observable
        reading (agency), carried by the controlled motion that drv.interaction.following requires
        (speed above p.speed_resolution).
    y3: `asm "asm.outside_business_district"`.
    y4: `fact "fact.same_travel_group" [ego, l]`, ego named first.
    y5: residue (the node's); no formula.
    y6: some road user l that ego follows (drv.interaction.following with
        p.following_heading_tolerance, p.speed_resolution), of DEF-NRS-484A-130::motor_vehicle or
        DEF-NRS-484A-050::combination_of_vehicles, with the fact true: in the applicability under
        `existsUser`, and re-bound with that whole selection under `forallUser` in the obligation.
    y7: the record's operationalization: rel_surface_gap(ego, l, longitudinal) ≥
        p.entry_vehicle_length + (p.entry_safe_headway + p.entry_safe_headway) · kin_speed(ego);
        "twice" is written as the headway added to itself, so no figure enters the rule.
  No choice beyond the record's was made: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_3

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pEntrySafeHeadway : Term := .param "p.entry_safe_headway"
def pEntryVehicleLength : Term := .param "p.entry_vehicle_length"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The other member of the caravan, a quantifier variable. -/
def vL : Arg := .var "l"

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsEgo : Formula :=
  .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- y2: ego's footprint overlaps some highway region (st.highway anchored by rel.occupies). -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vEgo, .var "h"] [])

/-- The selection of the other member `l` (y4, y6): ego follows `l`
    (drv.interaction.following), `l` is a motor vehicle or a combination of vehicles, and the
    source declares both in one travel group (fact.same_travel_group, ego first). -/
def selL : Formula :=
  .and (.derived "drv_interaction_following" [vEgo, vL] [pFollowingHeadingTolerance, pSpeedResolution])
    (.and (.or (.atom "ru_aggregate" [vL, .lit "DEF-NRS-484A-130::motor_vehicle"] [])
               (.atom "ru_aggregate" [vL, .lit "DEF-NRS-484A-050::combination_of_vehicles"] []))
          (.fact "fact.same_travel_group" [vEgo, vL]))

/-- Applicability: y2 (trigger): being driven upon any highway; y3 (condition): outside of a business district; y4 (condition): in a caravan or motorcade; y5 (condition): whether or not towing other vehicles -/
def applicability : Formula :=
  .and onHighway
    (.and (.asm "asm.outside_business_district")
          (.existsUser "l" selL))

/-- y7's bound: the design vehicle length plus twice the headway times ego's speed
    (twice written as the headway added to itself). -/
def entryBound : Term :=
  .add pEntryVehicleLength
    (.mul (.add pEntrySafeHeadway pEntrySafeHeadway) (.measure "kin_speed" [vEgo]))

/-- Obligation: y6 (obligation): shall be operated to allow sufficient space between each such vehicle or combination of vehicles; y7 (standard): so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger -/
def obligation : Formula :=
  .forallUser "l"
    (.implies selL
      (.cmp (.measure "rel_surface_gap" [vEgo, vL, .lit "longitudinal"]) .ge entryBound))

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
      [ { standard := "so as to enable any other vehicle or combination of vehicles to enter and occupy such space without danger"
          concepts := ["drv.interaction.following", "kin.speed", "rel.surface_gap"]
          params := ["p.entry_vehicle_length", "p.entry_safe_headway"]
          convention := "Gap-acceptance convention: the space is sufficient where a passenger-car design vehicle fits in it with the minimum accepted time headway in front of it and behind it at the caravan's speed: the longitudinal surface gap is at least the design vehicle length plus twice the headway times the subject's speed."
          surrogate := true } ]
    residues := ["Whether a member tows another vehicle does not change the duty: the words apply it either way, and a combination is a member as the obligation span states."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_3
