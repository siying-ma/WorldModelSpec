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
    s7: atoms ['ru.aggregate=DEF-LVMC-11-02-140::taxicab'], derived []
    s8: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_030_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/- How each span is written.
   s1: the class is the admitted aggregate DEF-NRS-484A-320::vehicle; "parking" is
       drv.motion.standing (at rest, no door open), so the duty is `not standing`.
   s2/s3/s4: some curb zone (st.curb_zone, quantified by its kind) that s occupies
       (rel.occupies) and whose painted colour is yellow (st_curb_zone_colour). Its establishment
       is presumed from its presence (the record's status reading).
   s5/s6: residues, not written.
   s7/s8 (meets_duty, beside the duty): s is in the taxicab aggregate
       (ru_aggregate DEF-LVMC-11-02-140::taxicab) and every zone sign of kind parking_restricted
       that governs a travel region s occupies has its conditions holding for s
       (prim_conditions_hold). No halt condition of its own (the record's note).
   No choice beyond the record's was made; `narrowings` is empty. -/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (condition): in certain zones as set forth in this Section; s3 (condition): The location of such zones shall be established by posting appropriate signage or other durable markings, by painting curbs or the edges of road surfaces in accordance with the colors listed below, or by a combination thereof; s4 (trigger): (B) Yellow indicates a zone for -/
def applicability : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
          (.atom "st_curb_zone_colour" [.var "z", .lit "yellow"] []))

/-- s1: s is standing (parked) — at rest with no door open. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s7: s is a taxicab (the admitted aggregate, claimed whole). -/
def taxicab : Formula := .atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-140::taxicab"] []

/-- s8: every parking_restricted zone sign governing a travel region s occupies has its
    conditions holding for s. -/
def signConditionsHold : Formula :=
  .forallDevice (.lit "zone_sign") "d"
    (.implies
      (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "parking_restricted"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                    (.atom "rel_occupies" [vS, .var "r"] []))))
      (.derived "prim_conditions_hold" [.var "d", vS] []))

/-- Obligation: s1 (obligation): The parking of vehicles is prohibited or restricted; s5 (exception, meets_duty: beside the duty): (1) Commercial vehicles to stop, stand or park; s6 (exception, meets_duty: beside the duty): for the purpose of loading or unloading freight in accordance with the conditions and times posted on an accompanying sign; s7 (exception, meets_duty: beside the duty): and (2) Taxicabs to stop, stand, park; s8 (exception, meets_duty: beside the duty): for the purpose of loading, unloading or waiting for passengers in accordance with the conditions and times posted on an accompanying sign -/
def obligation : Formula :=
  .or (.not standing) (.and taxicab signConditionsHold)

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
    residues := ["The commercial-vehicle permission adds no restriction and lifts nothing the duty imposes. The duty is not to park, and parking is read as standing: at rest with no door open. A commercial vehicle stopping, standing or parking to load or unload freight is read, as s6 says, through an open door, so it is not standing and meets the duty whether or not it is a commercial vehicle. The verdict is the same whether or not these words hold.", "The freight purpose and the posted conditions qualify only the commercial-vehicle permission of s5. A vehicle loading or unloading through an open door is not parked under the rule's reading of DEF-NRS-484A-155, so the duty is met whether or not the posted conditions hold for it. These words change no verdict."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_030_B
