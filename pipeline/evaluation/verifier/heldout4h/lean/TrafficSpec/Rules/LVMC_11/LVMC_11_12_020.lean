/-
  LVMC_11_12_020 — LVMC-11-12-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): When
    c2 (trigger): authorized markers, buttons, or other indications
    c3 (trigger): are placed within an intersection
    c4 (trigger): indicating the course to be traveled
    c5 (trigger): by vehicles turning thereat
    c6 (subject): no driver of a vehicle
    c7 (obligation): shall disobey the direction of such indications

  Elements (span → atoms, derived):
    c2: atoms ['dev.regulatory_sign', 'dev.governs'], derived []
    c3: atoms ['st.intersection', 'st.lane', 'st.lane_enters', 'st.lane_connectivity', 'dev.governs', 'rel.occupies'], derived []
    c4: atoms ['dev.regulatory_sign', 'dev.governs', 'st.lane'], derived []
    c5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies'], derived ['drv.motion.heading_change_since_entry']
    c6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c7: atoms ['rel.occupies', 'dev.governs', 'dev.regulatory_sign', 'st.lane'], derived []

  How each span is written:
    c6 (subject): the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; the driver is read
      through the vehicle's controlled motion (the record's observable reading), so nothing more.
    c2, c4: a device `m` of kind `regulatory_sign` whose code is `turn_course_marker`
      (`dev_regulatory_sign_code m turn_course_marker`); the course it indicates is the lanes it
      governs (`dev_governs m c`, `c` a lane).
    c3: `assoc m x` — there are lanes `a`, `c` with `st_lane_enters a x`, `st_lane_connectivity a c` and
      `dev_governs m c`: the marker is placed within intersection `x` where it governs a lane into
      which a lane entering `x` leads (relation atoms, never distance).
    c5: `turning s x` — `until (rel_occupies s x) (rel_occupies s x ∧ |heading_change_since_entry s x| ≥
      p.turn_heading_min)`, the concept called with the reviewed step parameter; thereat is the
      intersection `x` the subject occupies (`rel_occupies s x`).
    applicability: some intersection `x` with `rel_occupies s x`, `turning s x` and some device `m`
      with `assoc m x`.
    c7 (obligation): for every intersection `x` selected as in the applicability (the whole
      selection repeated), some device `m` with `assoc m x` and a lane `k` with `dev_governs m k` and
      `rel_occupies s k`: keeping to the course of one of the associated markers.

  Choices the record left open: none; the record states the applicability and the obligation in
  full, and the formulas follow them literally.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_020

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c2/c4: device `m` is a turn course marker. -/
def isMarker (m : String) : Formula :=
  .atom "dev_regulatory_sign_code" [.var m, .lit "turn_course_marker"] []

/-- c2/c3/c4: `assoc(m, x)` — `m` is a turn course marker governing a lane `c` into which a lane `a`
    entering intersection `x` leads. -/
def assoc (m x : String) : Formula :=
  .and (isMarker m)
    (.existsRegion (.lit "lane") "a"
      (.existsRegion (.lit "lane") "c"
        (.and (.atom "st_lane_enters" [.var "a", .var x] [])
          (.and (.atom "st_lane_connectivity" [.var "a", .var "c"] [])
            (.atom "dev_governs" [.var m, .var "c"] [])))))

/-- c5: the subject occupies intersection `x`. -/
def inX (x : String) : Formula := .atom "rel_occupies" [vS, .var x] []

/-- c5: the signed heading change of `s` since it last entered `x`. -/
def headingSinceEntry (x : String) : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, .var x] [pHeadingSinceStepCarlaSceneGraph]

/-- c5: `turning(s, x)` — `s` is in `x` now and, before it leaves `x`, its heading change since entry
    reaches the turn threshold in magnitude (either side). -/
def turning (x : String) : Formula :=
  .until (inX x) (.and (inX x) (.cmp (.abs (headingSinceEntry x)) .ge pTurnHeadingMin))

/-- The selection of the intersection `x`: `s` in it, turning there, and a marker associated with it. -/
def selected (x : String) : Formula :=
  .and (inX x) (.and (turning x) (.existsDevice (.lit "regulatory_sign") "m" (assoc "m" x)))

/-- Applicability: c2 (trigger): authorized markers, buttons, or other indications; c3 (trigger): are placed within an intersection; c4 (trigger): indicating the course to be traveled; c5 (trigger): by vehicles turning thereat -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (selected "x")

/-- Obligation: c7 (obligation): shall disobey the direction of such indications -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (selected "x")
      (.existsDevice (.lit "regulatory_sign") "m"
        (.and (assoc "m" "x")
          (.existsRegion (.lit "lane") "k"
            (.and (.atom "dev_governs" [.var "m", .var "k"] [])
              (.atom "rel_occupies" [vS, .var "k"] []))))))

def rule : Rule :=
  { id := "LVMC_11_12_020"
    laws := ["LVMC-11-12-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_020
