/-
  NRS_484B_600_1c — NRS-484B-600-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): It is unlawful for any person to drive or operate a vehicle of any kind or character at:
    s3 (boilerplate): (c)
    s4 (obligation): A rate of speed greater than that
    s5 (condition): posted by a public authority
    s6 (condition): for the particular portion of highway being traversed

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.halted']
    s4: atoms ['kin.speed', 'dev.speed_limit_sign'], derived []
    s5: atoms ['dev.speed_limit_sign', 'dev.speed_limit_beacon'], derived []
    s6: atoms ['dev.governs', 'rel.occupies', 'st.travel_region', 'st.on_way', 'st.highway'], derived []

  How each span is written:
    s2: class `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`; "drive or operate" as the record's
        observable reading: `not (drv_motion_halted ego [p.speed_resolution])` in the applicability.
    s6: a region `r` of kind travel_region with `rel_occupies ego r` and some region `h` of kind
        highway with `st_on_way r h`; the sign is tied to `r` by `dev_governs s r`.
    s5: a device `s` of kind speed_limit_sign governing `r` (its presence on the road is the
        record's observable reading of "posted by a public authority"), in effect: kind maximum
        or structure_maximum, or kind zone with every speed_limit_beacon `b` governing `r`
        flashing (vacuous where none governs `r`).
    s4: `kin_speed ego <= dev_speed_limit_sign_value s` for every such (r, s); the obligation
        repeats the applicability's whole selection of r and s (rule 3c), quantified universally
        as the record's obligation states ("for every such pair").
  No choice beyond the record's was needed; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1c

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle (s2, "a vehicle of any kind or character"). -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: "to drive or operate" — the vehicle not at rest (drv.motion.halted false), the record's
    observable reading of agency. -/
def driven : Formula := .not (.derived "drv_motion_halted" [vEgo] [pSpeedResolution])

/-- s6: the portion of highway being traversed — the travel region `r` ego's footprint overlaps
    (rel.occupies), lying on a highway `h` (st.on_way, h of kind highway). -/
def traversedPortion (r : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var r] [])
       (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var r, .var "h"] []))

/-- s4/s5: the speed limit sign `s` posts a maximum in effect for region `r`: of kind maximum or
    structure_maximum, or of kind zone with every speed limit beacon governing `r` flashing
    (vacuously where none governs it). A sign of kind minimum posts a floor and is never read. -/
def inEffect (s r : String) : Formula :=
  .or (.or (.atom "dev_speed_limit_sign_kind" [.var s, .lit "maximum"] [])
           (.atom "dev_speed_limit_sign_kind" [.var s, .lit "structure_maximum"] []))
      (.and (.atom "dev_speed_limit_sign_kind" [.var s, .lit "zone"] [])
            (.forallDevice (.lit "speed_limit_beacon") "b"
              (.implies (.atom "dev_governs" [.var "b", .var r] [])
                        (.atom "dev_speed_limit_beacon_flashing" [.var "b"] []))))

/-- s5/s6: the sign `s` is posted for region `r` (dev.governs) and in effect there. -/
def postedFor (s r : String) : Formula :=
  .and (.atom "dev_governs" [.var s, .var r] []) (inEffect s r)

/-- Applicability: s2 (driven); s5 (condition): posted by a public authority; s6 (condition): for
    the particular portion of highway being traversed — some travel region ego traverses on a
    highway has a posted maximum in effect governing it. -/
def applicability : Formula :=
  .and driven
    (.existsRegion (.lit "travel_region") "r"
      (.and (traversedPortion "r")
            (.existsDevice (.lit "speed_limit_sign") "s" (postedFor "s" "r"))))

/-- Obligation: s4 (obligation): A rate of speed greater than that — for every travel region ego
    traverses on a highway and every speed limit sign posted in effect for it (the applicability's
    whole selection, written again), ego's speed is not greater than the sign's value. -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "r"
    (.implies (traversedPortion "r")
      (.forallDevice (.lit "speed_limit_sign") "s"
        (.implies (postedFor "s" "r")
          (.cmp (.measure "kin_speed" [vEgo]) .le
                (.measure "dev_speed_limit_sign_value" [.var "s"])))))

def rule : Rule :=
  { id := "NRS_484B_600_1c"
    laws := ["NRS-484B-600-1c"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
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

end TrafficSpec.Rules.NRS_484B_600_1c
