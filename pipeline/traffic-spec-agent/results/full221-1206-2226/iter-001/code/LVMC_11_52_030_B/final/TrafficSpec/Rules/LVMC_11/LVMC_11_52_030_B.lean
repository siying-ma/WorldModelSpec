/-
  LVMC_11_52_030_B — LVMC-11-52-030-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): The parking of vehicles is prohibited or restricted
    s2 (condition): in certain zones as set forth in this Section
    s3 (condition): The location of such zones shall be established by posting appropriate signage or other durable markings, by painting curbs or the edges of road surfaces in accordance with the colors listed below, or by a combination thereof
    s4 (trigger): (B) Yellow indicates a zone for
    s5 (exception): (1) Commercial vehicles to stop, stand or park
    s6 (exception): for the purpose of loading or unloading freight in accordance with the conditions and times posted on an accompanying sign
    s7 (exception): and (2) Taxicabs to stop, stand, park
    s8 (exception): for the purpose of loading, unloading or waiting for passengers in accordance with the conditions and times posted on an accompanying sign

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.standing']
    s2: atoms ['rel.occupies', 'st.curb_zone'], derived []
    s3: atoms ['st.curb_zone'], derived []
    s4: atoms ['rel.occupies', 'st.curb_zone'], derived []
    s5: atoms ['ru.aggregate=DEF-LVMC-11-02-070::commercial_vehicle'], derived ['drv.motion.at_rest']
    s6: atoms ['sig.door_open', 'dev.zone_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['ru.aggregate=DEF-LVMC-11-02-140::taxicab'], derived ['drv.motion.at_rest']
    s8: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []

  Writing:
    class: ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    s2/s3/s4 (applicability): some curb_zone z that s occupies (rel_occupies) whose colour is yellow.
    s1: not drv_motion_standing(s, p.halt_speed_tolerance).
    s5+s6 (meets_duty, beside the duty): commercial_vehicle aggregate ∧ at rest ∧ sig_door_open (either
      side) ∧ every zone_sign d of kind parking_restricted governing a travel_region r that s occupies
      has prim_conditions_hold(d, s).
    s7+s8 (meets_duty): taxicab aggregate ∧ at rest ∧ the same posted-conditions clause.
    No choice beyond the record's obligation text was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_030_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (condition): in certain zones as set forth in this Section; s3 (condition): The location of such zones shall be established by posting appropriate signage or other durable markings, by painting curbs or the edges of road surfaces in accordance with the colors listed below, or by a combination thereof; s4 (trigger): (B) Yellow indicates a zone for -/
def applicability : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
          (.atom "st_curb_zone_colour" [.var "z", .lit "yellow"] []))

/-- s1: parking read as standing. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s5/s7: any halt. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s6/s8: every parking_restricted zone sign governing a travel region `s` occupies has its
    posted conditions holding for `s`. -/
def postedConditionsHold : Formula :=
  .forallDevice (.lit "zone_sign") "d"
    (.forallRegion (.lit "travel_region") "r"
      (.implies
        (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "parking_restricted"] [])
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))
        (.derived "prim_conditions_hold" [.var "d", vS] [])))

/-- s5 + s6: a commercial vehicle at rest with a door open, under the posted conditions. -/
def freightException : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-070::commercial_vehicle"] [])
    (.and atRest
      (.and (.atom "sig_door_open" [vS] []) postedConditionsHold))

/-- s7 + s8: a taxicab at rest, under the posted conditions. -/
def taxicabException : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-140::taxicab"] [])
    (.and atRest postedConditionsHold)

/-- Obligation: s1 (obligation): The parking of vehicles is prohibited or restricted; s5 (exception, meets_duty: beside the duty): (1) Commercial vehicles to stop, stand or park; s6 (exception, meets_duty: beside the duty): for the purpose of loading or unloading freight in accordance with the conditions and times posted on an accompanying sign; s7 (exception, meets_duty: beside the duty): and (2) Taxicabs to stop, stand, park; s8 (exception, meets_duty: beside the duty): for the purpose of loading, unloading or waiting for passengers in accordance with the conditions and times posted on an accompanying sign -/
def obligation : Formula :=
  .or (.not standing) (.or freightException taxicabException)

def rule : Rule :=
  { id := "LVMC_11_52_030_B"
    laws := ["LVMC-11-52-030-B"]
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

end TrafficSpec.Rules.LVMC_11_52_030_B
