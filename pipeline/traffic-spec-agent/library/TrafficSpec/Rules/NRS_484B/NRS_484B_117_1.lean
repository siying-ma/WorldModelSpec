/-
  NRS_484B_117_1 — NRS-484B-117-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): the driver of a vehicle
    s3 (obligation): shall not drive upon or within any sidewalk area
    s4 (exception): except at a permanent or temporary driveway or alley entrance
    s5 (boilerplate): A person who violates this subsection is guilty of a misdemeanor

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.sidewalk'], derived ['drv.motion.at_rest']
    s4: atoms ['rel.occupies', 'st.driveway_or_alley_entrance'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_117_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; 'the driver' is the
        record's observable (agency) reading: the vehicle's own motion is what the duty judges.
    s3: 'upon or within any sidewalk area' is some region of kind `sidewalk` (st.sidewalk) the
        footprint of `s` overlaps (rel_occupies s p), in the applicability; 'shall not drive' is
        the duty that `s` be at rest, the claimed concept drv.motion.at_rest called with the
        reading's p.halt_speed_tolerance, in the obligation.
    s4: lifts_duty, negated in the applicability: no region e of kind `driveway_or_alley_entrance`
        (st.driveway_or_alley_entrance) that the footprint of `s` overlaps (rel_occupies s e) and
        that is of kind `alley` (st_driveway_or_alley_entrance_kind e alley) or recorded private
        (st_driveway_or_alley_entrance_private e). The exception speaks of the subject's place,
        not of the sidewalk region selected, and the obligation quantifies over no region, so it
        stays in the applicability alone.
  Case `within_sidewalk_area` (requires halt): its situation is the applicability itself, so
  `when` is `tt`; `shown` is the obligation (s at rest).
  No choice was left open by the record: no narrowing of this session's own.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s3: the footprint of `s` overlaps some sidewalk region. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "p" (.atom "rel_occupies" [vS, .var "p"] [])

/-- s4: the footprint of `s` overlaps a driveway or alley entrance of kind alley or recorded private. -/
def atEntrance : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and (.atom "rel_occupies" [vS, .var "e"] [])
      (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "alley"] [])
           (.atom "st_driveway_or_alley_entrance_private" [.var "e"] [])))

/-- Applicability: s3's place, and s4 (exception, lifts_duty: negated): except at a permanent or temporary driveway or alley entrance -/
def applicability : Formula := .and onSidewalk (.not atEntrance)

/-- Obligation: s3 (obligation): shall not drive upon or within any sidewalk area — `s` at rest. -/
def obligation : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

def rule : Rule :=
  { id := "NRS_484B_117_1"
    laws := ["NRS-484B-117-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "within_sidewalk_area", kind := .requires .halt, shown := obligation } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_117_1
