/-
  NRS_484B_600_1c — NRS-484B-600-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): It is unlawful for any person to drive or operate a vehicle of any kind or character at:
    s2 (obligation): A rate of speed greater than
    s3 (condition): that posted by a public authority
    s4 (condition): for the particular portion of highway being traversed.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['kin.speed', 'dev.speed_limit_sign'], derived []
    s3: atoms ['dev.speed_limit_sign'], derived []
    s4: atoms ['dev.governs', 'rel.occupies', 'st.travel_region', 'st.on_way', 'st.highway'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1c

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: the class of `ego` is `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`; "drive or operate"
        is the record's observable reading (agency), carried by nothing further.
    s3: a posted maximum is a device of kind `speed_limit_sign` (dev.speed_limit_sign) whose kind
        attribute is `maximum` or `structure_maximum` (one scene exercises both spellings; branch_2
        shows each); "by a public authority" is the record's status reading (the sign's presence).
    s4: the portion of highway traversed is a region `r` of kind `travel_region` that `ego`
        occupies (`rel_occupies`) and that lies on some `highway` region `h` (`st_on_way r h`); the
        posting is "for" it where the sign governs it (`dev_governs s r`).
    s2: at every such region and every such sign governing it (the applicability's selection
        re-bound whole in the obligation), `kin_speed ego ≤ dev_speed_limit_sign_value s`.
  No choice beyond the record's was made: no narrowing of this file's own.
-/

/-- The aggregate id the subject's class names. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit aggVehicle] []

/-- s4: region `r` (a travel region) is occupied by ego and lies on a highway. -/
def traversed (r : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var r] [])
    (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var r, .var "h"] []))

/-- s3/s4: sign `s` posts a maximum (kind maximum or structure_maximum) and governs region `r`. -/
def postedFor (s r : String) : Formula :=
  .and (.atom "dev_governs" [.var s, .var r] [])
    (.or (.atom "dev_speed_limit_sign_kind" [.var s, .lit "maximum"] [])
         (.atom "dev_speed_limit_sign_kind" [.var s, .lit "structure_maximum"] []))

/-- Applicability: s3 (condition): that posted by a public authority; s4 (condition): for the particular portion of highway being traversed. -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (traversed "r")
      (.existsDevice (.lit "speed_limit_sign") "s" (postedFor "s" "r")))

/-- Obligation: s2 (obligation): A rate of speed greater than -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "r"
    (.implies (traversed "r")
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
