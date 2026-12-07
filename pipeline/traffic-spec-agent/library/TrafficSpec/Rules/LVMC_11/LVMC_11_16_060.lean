/-
  LVMC_11_16_060 — LVMC-11-16-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): The prima facie speed limit is twenty-five miles per hour
    s2 (trigger): on all streets and highways
    s3 (exception): unless a different speed limit is posted as set forth in this Title

  Elements (span → atoms, derived):
    s1: atoms ['kin.speed'], derived []
    s2: atoms ['rel.occupies', 'st.highway'], derived []
    s3: atoms ['dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  Literals the text states (each written through its Units constructor):
    s1: 25 mph — twenty-five miles per hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    class (ru.subject): `ru_subject s`.
    s2: some region of kind `highway` (the way between its boundary lines; a street is such a way)
        that s's footprint overlaps (`rel_occupies s h`).
    s3 (lifts_duty, negated in the applicability): some region of kind `travel_region` that s
        occupies, governed (`dev_governs d r`) by a device of kind `speed_limit_sign` whose kind is
        maximum, structure_maximum or zone (a minimum states no limit), whose limit is in effect there
        and whose value (`dev_speed_limit_sign_value`) is not twenty-five miles per hour. "In effect":
        every `speed_limit_beacon` governing that region flashes, read only where that sign is the
        only speed limit sign governing the region (`definedWhen`, so two or more signs on a
        beacon-governed region leave it undecided, as the record states); no beacon, in effect.
    s1: `kin_speed s ≤ 25 mph` (the literal, `Units.mph 25`); any speed above it is violated.
  No choice beyond the record's own reading was made: `narrowings` is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_16_060

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal of s1: twenty-five miles per hour. -/
def limit25 : Term := .lit (Units.mph 25) .metrePerSecond

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def gov (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Class of `s`: ru.subject -/
def clsS : Formula := .atom "ru_subject" [vS] []

/-- s2: s occupies a highway (a street being a highway inside a city). -/
def onHighway : Formula := .existsRegion (.lit "highway") "h" (occ "s" "h")

/-- s3: the sign `d` is of a kind that states a limit. -/
def statesLimit : Formula :=
  .or (.atom "dev_speed_limit_sign_kind" [.var "d", .lit "maximum"] [])
    (.or (.atom "dev_speed_limit_sign_kind" [.var "d", .lit "structure_maximum"] [])
      (.atom "dev_speed_limit_sign_kind" [.var "d", .lit "zone"] []))

/-- s3: `d` is the only speed limit sign governing `r`. -/
def onlySign : Formula :=
  .forallDevice (.lit "speed_limit_sign") "d2" (.implies (gov "d2" "r") (.same (.var "d2") (.var "d")))

/-- s3: `d`'s limit is in effect at `r`: every beacon governing `r` flashes, read where `d` is the
    only speed limit sign governing `r` (undecided where two or more do). -/
def inEffect : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.implies (gov "b" "r") (.definedWhen onlySign (.atom "dev_speed_limit_beacon_flashing" [.var "b"] [])))

/-- s3: the sign's value differs from twenty-five miles per hour. -/
def differs : Formula := .not (.cmp (.measure "dev_speed_limit_sign_value" [.var "d"]) .eq limit25)

/-- s3: a different speed limit is posted for a travel region s occupies. -/
def posted : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (occ "s" "r")
      (.existsDevice (.lit "speed_limit_sign") "d"
        (.and (gov "d" "r") (.and statesLimit (.and inEffect differs)))))

/-- Applicability: s2 (trigger): on all streets and highways; s3 (exception, lifts_duty: negated): unless a different speed limit is posted as set forth in this Title -/
def applicability : Formula := .and onHighway (.not posted)

/-- Obligation: s1 (obligation): The prima facie speed limit is twenty-five miles per hour -/
def obligation : Formula := .cmp (.measure "kin_speed" [vS]) .le limit25

def rule : Rule :=
  { id := "LVMC_11_16_060"
    laws := ["LVMC-11-16-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_16_060
