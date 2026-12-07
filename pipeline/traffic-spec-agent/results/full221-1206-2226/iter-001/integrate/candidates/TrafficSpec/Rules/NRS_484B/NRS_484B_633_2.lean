/-
  NRS_484B_633_2 — NRS-484B-633-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): 2. It is unlawful for any person
    t2 (trigger): to drive
    t3 (subject): a vehicle
    t4 (condition): over any bridge or other elevated structure constituting a part of a highway
    t5 (obligation): at a speed which is greater than the maximum speed which can be maintained with safety to the bridge or structure,
    t6 (condition): when such structure is signposted as provided in this section [(3) appended below].
    t7 (condition): 3. The Department of Transportation upon request from any local authority shall, or upon its own initiative may, conduct an investigation of any bridge or other elevated structure constituting a part of a highway constructed and maintained under the authority granted by chapter 408 of NRS, and if it thereupon finds that such structure cannot with safety to itself withstand vehicles traveling at the speed otherwise permissible under chapters 484A to 484E, inclusive, of NRS, the Department shall determine and declare the maximum speed of vehicles which such structure can safely withstand,
    t8 (condition): and shall cause or permit suitable signs stating such maximum speed to be erected and maintained at a distance of 100 feet before each end of such structure.

  Elements (span → atoms, derived):
    t1: atoms ['ru.subject'], derived []
    t2: atoms ['kin.speed'], derived []
    t3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t4: atoms ['rel.occupies', 'st.elevated_structure', 'st.highway', 'st.on_way'], derived []
    t5: atoms ['kin.speed', 'dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    t6: atoms ['dev.speed_limit_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    t7: atoms ['dev.speed_limit_sign', 'st.elevated_structure'], derived []
    t8: atoms ['dev.speed_limit_sign', 'dev.governs', 'st.travel_region'], derived []

  How each is written:
    t1  `ru_subject s` in the applicability.
    t3  the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t4  some `elevated_structure` region `e` that `s` occupies (`rel_occupies`) and that lies on some
        `highway` region `h` (`st_on_way e h`).
    t6/t7/t8  some `travel_region` `r` that `s` occupies, governed (`dev_governs`) by some
        `speed_limit_sign` `d` of kind `structure_maximum` whose limit is in effect there.
    t5  at every travel region `r` `s` occupies and every `structure_maximum` speed limit sign `d`
        in effect governing it, `kin_speed s ≤ dev_speed_limit_sign_value d` (the same selection of
        `r` and `d` as the applicability, written again).
    t2  "to drive" is the motion the obligation judges through `kin_speed` (the record's
        applicability names no motion condition).
    Beacon reading (t5, chosen): a sign's limit is in effect at `r` where every
        `speed_limit_beacon` governing `r` is flashing; with no beacon governing `r` the posted
        limit is in effect. No atom ties a beacon to a particular sign, so the beacon is the one
        governing the same travel region.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_633_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vE : Arg := .var "e"
def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vB : Arg := .var "b"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t4: `s` is over an elevated structure lying on a highway. -/
def onStructure : Formula :=
  .existsRegion (.lit "elevated_structure") "e"
    (.and (.atom "rel_occupies" [vS, vE] [])
      (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [vE, vH] [])))

/-- The limit of a speed limit sign governing `r` is in effect there by the beacon reading: every
    speed limit beacon governing `r` is flashing. -/
def inEffect : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.implies (.atom "dev_governs" [vB, vR] [])
      (.atom "dev_speed_limit_beacon_flashing" [vB] []))

/-- t6/t7/t8: `d` is a structure_maximum speed limit sign governing the travel region `r` that `s`
    occupies, its limit in effect. -/
def structureSign : Formula :=
  .and (.atom "rel_occupies" [vS, vR] [])
    (.and (.atom "dev_governs" [vD, vR] [])
      (.and (.atom "dev_speed_limit_sign_kind" [vD, .lit "structure_maximum"] [])
        inEffect))

/-- Applicability: t2 (trigger): to drive; t4 (condition): over any bridge or other elevated structure constituting a part of a highway; t6 (condition): when such structure is signposted as provided in this section [(3) appended below].; t7 (condition): 3. The Department of Transportation upon request from any local authority shall, or upon its own initiative may, conduct an investigation of any bridge or other elevated structure constituting a part of a highway constructed and maintained under the authority granted by chapter 408 of NRS, and if it thereupon finds that such structure cannot with safety to itself withstand vehicles traveling at the speed otherwise permissible under chapters 484A to 484E, inclusive, of NRS, the Department shall determine and declare the maximum speed of vehicles which such structure can safely withstand,; t8 (condition): and shall cause or permit suitable signs stating such maximum speed to be erected and maintained at a distance of 100 feet before each end of such structure. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and onStructure
      (.existsRegion (.lit "travel_region") "r"
        (.existsDevice (.lit "speed_limit_sign") "d" structureSign)))

/-- Obligation: t5 (obligation): at a speed which is greater than the maximum speed which can be maintained with safety to the bridge or structure, -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "r"
    (.forallDevice (.lit "speed_limit_sign") "d"
      (.implies structureSign
        (.cmp (.measure "kin_speed" [vS]) .le (.measure "dev_speed_limit_sign_value" [vD]))))

def rule : Rule :=
  { id := "NRS_484B_633_2"
    laws := ["NRS-484B-633-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "t5"
          why := "The structure_maximum sign's limit is read as in effect at a travel region where every speed limit beacon governing that region is flashing, and in effect where no beacon governs it: no atom ties a beacon to one sign, so the beacon is the one governing the same region."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_633_2
