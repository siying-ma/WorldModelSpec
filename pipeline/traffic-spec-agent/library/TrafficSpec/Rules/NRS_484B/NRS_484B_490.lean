/-
  NRS_484B_490 — NRS-484B-490

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    v1 (trigger): When official traffic-control devices are erected prohibiting parking
    v2 (condition): upon a narrow highway
    v3 (subject): a person
    v4 (obligation): shall not park
    v5 (subject): a vehicle
    v6 (condition): upon any such highway

  Elements (span → atoms, derived):
    v1: atoms ['dev.regulatory_sign', 'prim.conditions_hold', 'dev.governs', 'st.travel_region', 'st.curb_zone', 'rel.occupies'], derived []
    v2: atoms ['dev.zone_sign', 'dev.governs', 'st.highway', 'st.on_way', 'st.travel_region'], derived []
    v3: atoms ['ru.subject'], derived []
    v4: atoms ['sig.door_open'], derived ['drv.motion.at_rest']
    v5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    v6: atoms ['rel.occupies', 'st.highway', 'st.on_way', 'st.travel_region'], derived []

  How each span is written:
    v5: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    v3: `ru_subject s` in the applicability (the vehicle judged is the subject; agency reading is
        the record's).
    v6: a highway region `h` s occupies (`rel_occupies`), and a travel region `r` lying on `h`
        (`st_on_way r h`) that s occupies.
    v2: a zone sign `z` of kind narrow_highway, not an end sign, governing `r` (`dev_governs z r`).
    v1: either a regulatory sign `d` of code no_parking, no_standing or no_stopping whose conditions
        hold for s (`prim_conditions_hold d s`) governing `r`, or a curb zone `c` of kind no_parking
        or no_stopping lying on `h` that s occupies.
    v4: the obligation is `¬ at_rest ∨ temporary loading`, at_rest through `drv_motion_at_rest`
        with `p.halt_speed_tolerance`; temporary loading is a door of s open (either side) at some
        observation of the current halt — in the past since s came to rest (`since at_rest
        (door ∧ at_rest)`) or now or later before it moves on (`until at_rest (door ∧ at_rest)`) —
        and the time since at_rest last rose at most `p.commercial_loading_dwell_time`.

  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_490

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- v2: a narrow_highway zone sign (not an end sign) governs the travel region `r`. -/
def narrowZoneGoverns : Formula :=
  .existsDevice (.lit "zone_sign") "z"
    (.and (.atom "dev_zone_sign_kind" [.var "z", .lit "narrow_highway"] [])
      (.and (.not (.atom "dev_zone_sign_end" [.var "z"] []))
        (.atom "dev_governs" [.var "z", .var "r"] [])))

/-- v1, sign limb: a regulatory sign prohibiting parking, its conditions holding for s, governs `r`. -/
def prohibitingSign : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and
      (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_parking"] [])
        (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_standing"] [])
          (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_stopping"] [])))
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.atom "dev_governs" [.var "d", .var "r"] [])))

/-- v1, marking limb: s occupies a curb zone of kind no_parking or no_stopping lying on `h`. -/
def prohibitingCurb : Formula :=
  .existsRegion (.lit "curb_zone") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (.atom "st_on_way" [.var "c", .var "h"] [])
        (.or (.atom "st_curb_zone_kind" [.var "c", .lit "no_parking"] [])
          (.atom "st_curb_zone_kind" [.var "c", .lit "no_stopping"] []))))

/-- Applicability: v1 (trigger): When official traffic-control devices are erected prohibiting parking; v2 (condition): upon a narrow highway; v6 (condition): upon any such highway -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "highway") "h"
      (.and (.atom "rel_occupies" [vS, .var "h"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "st_on_way" [.var "r", .var "h"] [])
            (.and (.atom "rel_occupies" [vS, .var "r"] [])
              (.and narrowZoneGoverns (.or prohibitingSign prohibitingCurb)))))))

/-- v4: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- v4: a door of s open, either side. -/
def doorOpen : Formula :=
  .or (.atom "sig_door_open" [vS, .lit "traffic"] [])
    (.atom "sig_door_open" [vS, .lit "curb"] [])

def doorAtRest : Formula := .and doorOpen atRest

/-- v4: a door open at some observation of the current halt: since s came to rest, or now or
    later before it moves on. -/
def doorDuringHalt : Formula :=
  .or (.since atRest doorAtRest) (.until atRest doorAtRest)

/-- v4: the halt is a temporary loading or unloading. -/
def temporaryLoading : Formula :=
  .and doorDuringHalt (.cmp (.sinceRise atRest) .le pCommercialLoadingDwellTime)

/-- Obligation: v4 (obligation): shall not park -/
def obligation : Formula := .or (.not atRest) temporaryLoading

def rule : Rule :=
  { id := "NRS_484B_490"
    laws := ["NRS-484B-490"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking, .deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_490
