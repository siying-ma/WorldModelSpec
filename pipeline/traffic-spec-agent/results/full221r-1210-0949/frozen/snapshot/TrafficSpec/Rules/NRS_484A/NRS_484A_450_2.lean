/-
  NRS_484A_450_2 — NRS-484A-450-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): 2. Every driver of a vehicle
    d2 (trigger): approaching a stop intersection
    d3 (trigger): indicated by a stop sign
    d4 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection.

  Elements (span → atoms, derived):
    d1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d2: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    d3: atoms ['dev.stop_sign', 'dev.governs'], derived []
    d4: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.stop_line', 'st.intersection'], derived ['drv.motion.at_rest']

  How each span is written.
    d1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` is the class of `s`.
    d2: the rule is judged at the observation at which `s` enters an intersection `x`
        (`drv_position_enters_region s x`). The approach carrier is one `s` occupied at the
        observation before the entry: `prevOcc c x` = `since (occupies s x) (¬ occupies s x ∧
        occupies s c)`, which at an entry observation (s in x here, not at the one before) is
        exactly "s occupied c at the observation before". Carriers are taken as `st.lane_enters`
        orders them: one quantifier over travel regions `c` entering `x`, guarded so that `c` is a
        lane (or a kind refining one: `∃ k : lane, same k c`) or no lane `s` occupied there enters `x`.
    d3: a stop sign governs the carrier (`∃ d : stop_sign, dev_governs d c`).
    d4: for every selected carrier (the applicability's whole selection written again; the duty
        owed through each), the places in the order of the words:
        (1) a crosswalk recorded as marking the carrier (`st_entrance_of w c`): a halt
            (`drv_motion_at_rest`, p.halt_speed_tolerance) off it, short of it along the carrier
            (`prim_region_offset_along > 0`) and within p.stop_point_tolerance of it
            (`st_region_geometry_distance ≤`);
        (2) where no crosswalk marks it, a stop line marked on the pavement marking it
            (`st_stop_line_marked_by l pavement`): a halt not past it (offset ≥ 0) within the tolerance;
        (3) where neither marks it, a halt off `x`, short of it and within the tolerance of it.
        The search: from the observation before the entry (`since (occupies s x) (¬ occupies s x ∧ …)`)
        back, by `since (¬ boundary) place`, where the boundary is the approach start (s on the
        carrier, off the mark, short of it and farther than the tolerance from it) or a previous
        entry into `x`. Strong `since`: reaching the recording's start without a halt is false
        (conduct before the recording is not counted).

  Choice left open: where several crosswalks (or several pavement stop lines) are recorded as
  marking the same carrier, a halt at the place of any one of them meets place (1) (resp. (2));
  the record speaks of "that crosswalk" in the singular and does not say.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484A_450_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- `s`'s footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- `s` enters region `x` at this observation. -/
def enters (x : String) : Formula := .derived "drv_position_enters_region" [vS, .var x] []

/-- `s` at rest. -/
def halt : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Signed distance from `s`'s reference point to mark `m` along carrier `c`'s direction. -/
def offAlong (m c : String) : Term := .quantity "prim_region_offset_along" [vS, .var m, .var c] []

/-- Ground distance from `s`'s body to region `m`. -/
def dist (m : String) : Term := .measure "st_region_geometry_distance" [vS, .var m]

/-- Carrier `c` runs into intersection `x` at its entrance end. -/
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- At an entry into `x`: `s` occupied `c` at the observation before. -/
def prevOcc (c x : String) : Formula := .since (occ x) (.and (.not (occ x)) (occ c))

/-- A stop sign governs carrier `c`. -/
def stopGoverned (c d : String) : Formula :=
  .existsDevice (.lit "stop_sign") d (.atom "dev_governs" [.var d, .var c] [])

/-- An approach carrier `c` into `x` governed by a stop sign: a travel region `s` occupied before
    the entry that enters `x`, and either is a lane (or a kind refining one) or no lane `s`
    occupied there enters `x`. -/
def sel (c x : String) : Formula :=
  .and (.and (.and (prevOcc c x) (laneEnters c x))
      (.or (.existsRegion (.lit "lane") (c ++ "_k") (.same (.var (c ++ "_k")) (.var c)))
           (.not (.existsRegion (.lit "lane") (c ++ "_k2")
              (.and (prevOcc (c ++ "_k2") x) (laneEnters (c ++ "_k2") x))))))
    (stopGoverned c (c ++ "_d"))

/-- The approach start for mark `m` on carrier `c`, or a previous entry into `x`. -/
def boundary (c x m : String) : Formula :=
  .or (.and (.and (.and (occ c) (.not (occ m))) (.cmp (offAlong m c) .gt zeroMetres))
        (.cmp (dist m) .gt pStopPointTolerance))
      (enters x)

/-- From the observation before the entry into `x`, back to the boundary: a halt at the place. -/
def search (c x m : String) (place : Formula) : Formula :=
  .since (occ x) (.and (.not (occ x)) (.since (.not (boundary c x m)) place))

/-- (1) A halt short of crosswalk `w`, off it, within the tolerance. -/
def placeCross (c w : String) : Formula :=
  .and (.and (.and halt (.not (occ w))) (.cmp (offAlong w c) .gt zeroMetres))
    (.cmp (dist w) .le pStopPointTolerance)

/-- (2) A halt not past stop line `l`, within the tolerance. -/
def placeLine (c l : String) : Formula :=
  .and (.and halt (.cmp (offAlong l c) .ge zeroMetres)) (.cmp (dist l) .le pStopPointTolerance)

/-- (3) A halt off intersection `x`, short of it, within the tolerance. -/
def placeEdge (c x : String) : Formula :=
  .and (.and (.and halt (.not (occ x))) (.cmp (offAlong x c) .gt zeroMetres))
    (.cmp (dist x) .le pStopPointTolerance)

/-- Crosswalk `w` is recorded as marking carrier `c`. -/
def crossMarks (c w : String) : Formula := .atom "st_entrance_of" [.var w, .var c] []

/-- Stop line `l`, marked on the pavement, is recorded as marking carrier `c`. -/
def lineMarks (c l : String) : Formula :=
  .and (.atom "st_entrance_of" [.var l, .var c] []) (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] [])

/-- The duty through carrier `c` into `x`, the places in the order of the words. -/
def duty (c x : String) : Formula :=
  let w := c ++ "_w"; let w0 := c ++ "_w0"; let l := c ++ "_l"; let l0 := c ++ "_l0"
  .or (.existsRegion (.lit "crosswalk") w (.and (crossMarks c w) (search c x w (placeCross c w))))
    (.and (.not (.existsRegion (.lit "crosswalk") w0 (crossMarks c w0)))
      (.or (.existsRegion (.lit "stop_line") l (.and (lineMarks c l) (search c x l (placeLine c l))))
        (.and (.not (.existsRegion (.lit "stop_line") l0 (lineMarks c l0)))
          (search c x x (placeEdge c x)))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: d2 (trigger): approaching a stop intersection; d3 (trigger): indicated by a stop sign -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (enters "x") (.existsRegion (.lit "travel_region") "c" (sel "c" "x")))

/-- Obligation: d4 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (enters "x")
      (.forallRegion (.lit "travel_region") "c" (.implies (sel "c" "x") (duty "c" "x"))))

def rule : Rule :=
  { id := "NRS_484A_450_2"
    laws := ["NRS-484A-450-2"]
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

end TrafficSpec.Rules.NRS_484A_450_2
