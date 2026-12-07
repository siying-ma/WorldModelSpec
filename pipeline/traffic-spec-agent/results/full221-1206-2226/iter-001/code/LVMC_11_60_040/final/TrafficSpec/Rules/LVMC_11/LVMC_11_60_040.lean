/-
  LVMC_11_60_040 — LVMC-11-60-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): The operator of a taxicab
    t2 (obligation): shall not stand or park such vehicle
    t3 (condition): upon any
    t4 (condition): street
    t5 (condition): at any place other than in a taxicab stand
    t6 (condition): so designated as provided herein
    t7 (exception): This provision shall not prevent the operator of a taxicab from temporarily stopping
    t8 (exception): in accordance with other stopping or parking regulations
    t9 (exception): at any place for the purpose of and while actually engaged in the expeditious loading or unloading of passengers

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-LVMC-11-02-140::taxicab'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.standing']
    t3: atoms ['rel.occupies', 'st.highway'], derived []
    t5: atoms ['rel.occupies', 'st.curb_zone'], derived []
    t6: atoms ['st.curb_zone'], derived []
    t7: atoms [], derived ['drv.motion.at_rest']
    t9: atoms ['sig.door_open'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    t1: the class of `s` is `ru_aggregate s "DEF-LVMC-11-02-140::taxicab"`.
    t2: "such vehicle" is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, stated in the
        applicability (the thing stood or parked is a vehicle); "shall not stand or park" is
        `not (drv_motion_standing s p.halt_speed_tolerance)`.
    t3/t4: some region of kind `highway` that `s` occupies; the city limit of 'street' is the
        assumption `asm.within_city_limits`.
    t5/t6: no region of kind `curb_zone` of kind `taxicab_stand` that `s` occupies.
    t7/t9 (meets_duty, beside the duty): `drv_motion_at_rest s p.halt_speed_tolerance` with
        `sig_door_open s` (any door open), as a disjunct of the obligation.
    t8: residue (the node's).
  No choice was left open beyond these.
-/

/-- Class of `s`: ru.aggregate=DEF-LVMC-11-02-140::taxicab -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-140::taxicab"] []

/-- t2: "such vehicle". -/
def isVehicle : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t3/t4: upon a street (a highway, the city limit carried by the assumption). -/
def onStreet : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] []))

/-- t5/t6: in a designated taxicab stand. -/
def inTaxicabStand : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
          (.atom "st_curb_zone_kind" [.var "z", .lit "taxicab_stand"] []))

/-- Applicability: t3 (condition): upon any; t4 (condition): street; t5 (condition): at any place other than in a taxicab stand; t6 (condition): so designated as provided herein -/
def applicability : Formula :=
  .and isVehicle (.and onStreet (.not inTaxicabStand))

/-- t2: standing (which covers parking). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- t7/t9: a temporary stop while passengers load or unload (a halt with a door open). -/
def loadingStop : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
       (.atom "sig_door_open" [vS] [])

/-- Obligation: t2 (obligation): shall not stand or park such vehicle; t7 (exception, meets_duty: beside the duty): This provision shall not prevent the operator of a taxicab from temporarily stopping; t8 (exception, meets_duty: beside the duty): in accordance with other stopping or parking regulations; t9 (exception, meets_duty: beside the duty): at any place for the purpose of and while actually engaged in the expeditious loading or unloading of passengers -/
def obligation : Formula := .or (.not standing) loadingStop

def rule : Rule :=
  { id := "LVMC_11_60_040"
    laws := ["LVMC-11-60-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The provision only declines to prevent such a stop; whether it accords with the other stopping or parking regulations is judged by those regulations themselves. Under this provision a halt with a door open is no standing (DEF-NRS-484A-250), so the verdict is the same whether or not the words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_60_040
