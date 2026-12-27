/-
  LVMC_11_20_070 — LVMC-11-20-070

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (subject): No driver
    e2 (obligation): shall enter an intersection or a marked crosswalk
    e3 (standard): unless there is sufficient space on the other side of the intersection or crosswalk to accommodate the vehicle he is operating without obstructing the passage of other vehicles or pedestrians
    e4 (condition): notwithstanding any traffic-control signal indication to proceed.

  Elements (span → atoms, derived):
    e1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e2: atoms ['st.intersection', 'st.crosswalk', 'rel.occupies'], derived ['drv.position.enters_region']

  How each span is written:
    e1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the driver read through
        the vehicle, the record's observable reading).
    e2: the rule applies where `s` enters (drv.position.enters_region) some region `x` that is an
        intersection (a quantifier over kind `intersection`), or a crosswalk (kind `crosswalk`)
        whose marked attribute is true (`st_crosswalk_marked`). The obligation re-selects the same
        regions with the whole selection (kind, marked attribute for a crosswalk, entry by `s`) and
        states the duty for every region so selected.
    e3: the space beyond `x` is insufficient where some road user `v`, not `s`, lies in `s`'s path
        ahead (drv.interaction.in_path_ahead), is at rest (drv.motion.at_rest with
        p.halt_speed_tolerance), and either overlaps `x` (rel.occupies) or overlaps a lane `c`
        (kind `lane`, rel.occupies) along which its gap to `x` (prim.region_gap_along v x c) is
        less than `s`'s full length (kin_extent "length") plus p.queue_standstill_gap.
        The comparison is strict, as the record's "less than".
    e4: residue (the duty holds whatever a signal shows); no formula.

  No choice was left open beyond the record's statement; no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_20_070

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `s` enters region `x` at the observation (drv.position.enters_region). -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, .var "x"] []

/-- A marked crosswalk: the crosswalk's marked attribute is true. -/
def markedX : Formula := .atom "st_crosswalk_marked" [.var "x"] []

/-- Applicability (e2): `s` enters an intersection, or a crosswalk whose marked attribute is true. -/
def applicability : Formula :=
  .or
    (.existsRegion (.lit "intersection") "x" entersX)
    (.existsRegion (.lit "crosswalk") "x" (.and markedX entersX))

/-- `s`'s full length plus the standstill spacing of queued vehicles. -/
def storageNeeded : Term := .add (.measure "kin_extent" [vS, .lit "length"]) pQueueStandstillGap

/-- e3: some halted road user `v` other than `s`, in `s`'s path ahead, lies on `x`, or lies on a
    lane `c` along which its gap to `x` is less than `s`'s length plus the standstill gap. -/
def queueBlocks : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "v"] [])
        (.and (.derived "drv_motion_at_rest" [.var "v"] [pHaltSpeedTolerance])
          (.or (.atom "rel_occupies" [.var "v", .var "x"] [])
            (.existsRegion (.lit "lane") "c"
              (.and (.atom "rel_occupies" [.var "v", .var "c"] [])
                (.cmp (.quantity "prim_region_gap_along" [.var "v", .var "x", .var "c"] [])
                  .lt storageNeeded)))))))

/-- Obligation (e2, e3): at every intersection, and every marked crosswalk, that `s` enters here,
    no halted road user in `s`'s path ahead leaves insufficient space beyond it. -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "intersection") "x" (.implies entersX (.not queueBlocks)))
    (.forallRegion (.lit "crosswalk") "x" (.implies (.and markedX entersX) (.not queueBlocks)))

def rule : Rule :=
  { id := "LVMC_11_20_070"
    laws := ["LVMC-11-20-070"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "sufficient space on the other side ... to accommodate the vehicle ... without obstructing the passage of other vehicles or pedestrians"
          concepts := ["drv.interaction.in_path_ahead", "drv.motion.at_rest", "kin.extent", "prim.region_gap_along", "rel.occupies", "st.lane"]
          params := ["p.halt_speed_tolerance", "p.queue_standstill_gap"]
          convention := "queue storage: the space beyond the region is sufficient where no halted road user in the vehicle's path ahead (a queue) lies on the region, or lies beyond it nearer than the vehicle's own length plus the standstill spacing of queued vehicles, measured along the lane that road user occupies"
          surrogate := false } ]
    residues := ["the words say the duty holds whatever a signal shows; they add no condition, the duty being the same whether or not a signal indicates proceed"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_20_070
