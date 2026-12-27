/-
  NRS_484B_620_2 — NRS-484B-620-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (trigger): 2. After the establishment of a speed zone and the installation of appropriate signs to control speed,
    f2 (subject): it is unlawful for any person
    f3 (trigger): to drive
    f4 (subject): a motor vehicle
    f5 (condition): upon the road
    f6 (boilerplate): and
    f7 (condition): in the speed zone
    f8 (obligation): in excess of the speed therein authorized.

  Elements (span → atoms, derived):
    f1: atoms ['dev.zone_sign', 'dev.speed_limit_sign', 'dev.governs'], derived []
    f2: atoms ['ru.subject'], derived []
    f3: atoms ['kin.speed'], derived []
    f4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    f7: atoms ['dev.governs', 'dev.zone_sign', 'rel.occupies', 'st.travel_region'], derived []
    f8: atoms ['kin.speed', 'dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs'], derived []

  How each span is written:
    f2, f4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; `ru_subject s`
      is conjoined into the applicability.
    f5: the record's assumption, negated: the trace declares its scene is not within the limits of
      an incorporated city (`.not (.asm "asm.within_city_limits")`); undeclared leaves it unknown.
    f1, f7: some travel region `r` the subject occupies (`rel_occupies s r`) is governed by a zone
      sign of kind `speed_zone` (`existsDevice zone_sign z`, `dev_governs z r`,
      `dev_zone_sign_kind z speed_zone`) and by a speed limit sign `d` of a maximum kind
      (`maximum`, `structure_maximum` or `zone`) governing `r` (`dev_governs d r`).
    f8: the limit of `d` is in effect where every speed limit beacon governing `r` is flashing
      (no beacon: in effect); the duty is, for every such `r` and `d` (the applicability's whole
      selection restated), `kin_speed s ≤ dev_speed_limit_sign_value d`.
    f3: driving is read through `kin_speed` in the obligation (the record's observable reading).

  Choice the record left open (declared in `narrowings`):
    f8: the ontology's beacon is "mounted with a speed sign"; no atom relates a beacon to a sign,
      so a beacon is taken to belong to the speed limit sign governing the same region: the
      limit is in effect unless a beacon governing that region is not flashing.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_620_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vZ : Arg := .var "z"
def vB : Arg := .var "b"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- f7: region `r` lies in a speed zone: a zone sign of kind `speed_zone` governs it. -/
def inSpeedZone : Formula :=
  .existsDevice (.lit "zone_sign") "z"
    (.and (.atom "dev_governs" [vZ, vR] [])
      (.atom "dev_zone_sign_kind" [vZ, .lit "speed_zone"] []))

/-- f8: speed limit sign `d` states a maximum. -/
def maximumKind : Formula :=
  .or (.atom "dev_speed_limit_sign_kind" [vD, .lit "maximum"] [])
    (.or (.atom "dev_speed_limit_sign_kind" [vD, .lit "structure_maximum"] [])
      (.atom "dev_speed_limit_sign_kind" [vD, .lit "zone"] []))

/-- f8: the limit at `r` is in effect: every speed limit beacon governing `r` is flashing. -/
def inEffect : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.implies (.atom "dev_governs" [vB, vR] [])
      (.atom "dev_speed_limit_beacon_flashing" [vB] []))

/-- The selection of region `r` and sign `d` (f1, f7, f8). -/
def selection : Formula :=
  .and (.atom "rel_occupies" [vS, vR] [])
    (.and inSpeedZone
      (.and (.atom "dev_governs" [vD, vR] [])
        (.and maximumKind inEffect)))

/-- Applicability: f1 (trigger): 2. After the establishment of a speed zone and the installation of appropriate signs to control speed,; f3 (trigger): to drive; f5 (condition): upon the road; f7 (condition): in the speed zone -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.not (.asm "asm.within_city_limits"))
      (.existsRegion (.lit "travel_region") "r"
        (.existsDevice (.lit "speed_limit_sign") "d" selection)))

/-- Obligation: f8 (obligation): in excess of the speed therein authorized. -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "r"
    (.forallDevice (.lit "speed_limit_sign") "d"
      (.implies selection
        (.cmp (.measure "kin_speed" [vS]) .le (.measure "dev_speed_limit_sign_value" [vD]))))

def rule : Rule :=
  { id := "NRS_484B_620_2"
    laws := ["NRS-484B-620-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "f8"
          why := "No atom relates a speed limit beacon to the sign it is mounted with; a beacon is taken to belong to the speed limit sign governing the same region, so the sign's limit is in effect unless a beacon governing that region is not flashing (no beacon: in effect)."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_620_2
