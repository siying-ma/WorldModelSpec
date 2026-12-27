/-
  LVMC_11_20_060_o1 — LVMC-11-20-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    c1 (condition): within a business or residence district
    t1 (trigger): emerging or entering an alley, driveway or building
    o1 (obligation): shall stop such vehicle
    t2 (trigger): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway or driveway
    o2 (sibling): yielding the right-of-way to
    c2 (sibling): any pedestrian
    d1 (sibling): as may be necessary to avoid collision
    b1 (boilerplate): and
    t3 (sibling): upon entering the roadway
    o3 (sibling): shall yield the right-of-way to
    c3 (sibling): all vehicles approaching on said roadway

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t1: atoms ['st.driveway_or_alley_entrance', 'rel.occupies'], derived []
    o1: atoms [], derived ['drv.motion.at_rest']
    t2: atoms ['st.sidewalk', 'rel.occupies', 'kin.path_length'], derived ['drv.position.enters_region']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_20_060_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class); 'the driver' is the
        record's observable reading (the vehicle's controlled motion), not restated.
    c1: the declared assumption `asm.in_business_or_residence_district`.
    t1: an entrance e (a region of kind `driveway_or_alley_entrance`) the subject's footprint
        overlaps (`rel_occupies s e`) at the observation of the entry, that is of kind `alley`, of
        kind `property` (a building), or recorded private (`st_driveway_or_alley_entrance_private`,
        the driveway, never read from the kind).
    t2: a sidewalk region w (kind `sidewalk`) the subject enters at the observation
        (`drv_position_enters_region s w`).
    o1 + t2 ('immediately prior'): at the entry, `onceWithin .path p.stop_point_tolerance s`
        (`drv_motion_at_rest s` with p.halt_speed_tolerance, and not `rel_occupies s w`): a halt
        off the sidewalk within the last stop-point tolerance of path the subject travelled
        (a `.path` window reads kin.path_length).
  Rule 3c: the obligation repeats the applicability's whole selection of w and e and states the
  duty for every selected pair (the record: "at that entry", each entry selected).
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t1: the entrance e is of kind alley, of kind property (a building), or recorded private. -/
def entranceQualifies (e : Arg) : Formula :=
  .or (.or (.atom "st_driveway_or_alley_entrance_kind" [e, .lit "alley"] [])
           (.atom "st_driveway_or_alley_entrance_kind" [e, .lit "property"] []))
      (.atom "st_driveway_or_alley_entrance_private" [e] [])

/-- t1 + t2 for a selected sidewalk w and entrance e: s enters w while overlapping e. -/
def entersFromEntrance (w e : Arg) : Formula :=
  .and (.derived "drv_position_enters_region" [vS, w] [])
       (.and (.atom "rel_occupies" [vS, e] []) (entranceQualifies e))

/-- Applicability: c1 (condition): within a business or residence district; t1 (trigger): emerging or entering an alley, driveway or building; t2 (trigger): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway or driveway -/
def applicability : Formula :=
  .and (.asm "asm.in_business_or_residence_district")
    (.existsRegion (.lit "sidewalk") "w"
      (.existsRegion (.lit "driveway_or_alley_entrance") "e"
        (entersFromEntrance (.var "w") (.var "e"))))

/-- o1: at rest, off the sidewalk w, at some observation within the last stop-point tolerance of path. -/
def haltedShort (w : Arg) : Formula :=
  .onceWithin .path pStopPointTolerance "s"
    (.and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
          (.not (.atom "rel_occupies" [vS, w] [])))

/-- Obligation: o1 (obligation): shall stop such vehicle -/
def obligation : Formula :=
  .forallRegion (.lit "sidewalk") "w"
    (.forallRegion (.lit "driveway_or_alley_entrance") "e"
      (.implies (entersFromEntrance (.var "w") (.var "e")) (haltedShort (.var "w"))))

def rule : Rule :=
  { id := "LVMC_11_20_060_o1"
    laws := ["LVMC-11-20-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_20_060_o1
