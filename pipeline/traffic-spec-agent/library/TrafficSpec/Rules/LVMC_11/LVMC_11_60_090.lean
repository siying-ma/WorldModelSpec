/-
  LVMC_11_60_090 — LVMC-11-60-090

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    v1 (subject): Any cab
    v2 (trigger): upon leaving any stand
    v3 (condition): designated in accordance with the provisions of this Section
    v4 (obligation): shall execute a right-hand turn
    v5 (condition): when a sign is posted giving notice of this requirement
    v6 (condition): at the first
    v7 (condition): street
    v8 (condition): intersection after it leaves such stand

  Elements (span → atoms, derived):
    v1: atoms ['ru.taxicab'], derived []
    v2: atoms ['rel.occupies', 'st.curb_zone'], derived ['drv.position.leaves_region']
    v3: atoms ['st.curb_zone'], derived []
    v4: atoms ['st.intersection', 'rel.occupies'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    v5: atoms ['dev.regulatory_sign', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'rel.occupies'], derived []
    v6: atoms ['st.intersection', 'rel.occupies'], derived ['drv.position.enters_region']
    v8: atoms ['st.intersection', 'rel.occupies', 'st.curb_zone'], derived ['drv.position.leaves_region']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_090

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    v1: the class `ru_taxicab s`.
    v7: the assumption `asm.within_city_limits` (the node's), conjoined into the applicability.
    v4 + v8 (the leaving of x): the judged observation is one at which s leaves an intersection x
        (`drv_position_leaves_region s x`).
    v6 (the latest entry e into x): `since (¬ enters s x) (enters s x ∧ Φ)`: at the latest
        observation e at which s entered x (`drv_position_enters_region`), Φ held.
    v2 + v3 + v8 (first intersection after leaving such stand), inside Φ: some curb zone r of kind
        taxicab_stand with `rises (¬ A r)` at e, where
        `A r := since (¬ ∃ intersection y, enters s y) (leaves s r)`: s left r at some observation
        and has entered no intersection since. `rises (¬ A r)` at e is `A r` at the observation
        before e and not at e; since s enters x at e, it says exactly that s left r at an
        observation strictly earlier than e and entered no intersection between that leaving and e.
    v5, inside Φ: some regulatory sign d of code right_turn_only that governs a travel region l
        s occupies at e and that enters x (`st_lane_enters l x`), or governs x itself.
    v4 (the duty): for every intersection x selected as above (the whole selection written again,
        rule 3c), the heading change of s since its latest entry into x
        (`drv_motion_heading_change_since_entry s x` with step
        `p.heading_since_step_carla_scene_graph`), read at the observation at which s leaves x, is
        at most minus `p.turn_heading_min`.
  No choice beyond the record's was needed: no narrowing of my own.
-/

/-- Class of `s`: ru.taxicab -/
def clsS : Formula := .atom "ru_taxicab" [vS] []

def entersR (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []
def leavesR (r : String) : Formula := .derived "drv_position_leaves_region" [vS, .var r] []

/-- s has entered some intersection here. -/
def entersAnyIntersection : Formula :=
  .existsRegion (.lit "intersection") "y" (entersR "y")

/-- s left the curb zone `r` at some observation and has entered no intersection since. -/
def leftStandNoIntersectionSince : Formula :=
  .since (.not entersAnyIntersection) (leavesR "r")

/-- v2, v3, v8 at the entry e into x: s left a taxicab_stand curb zone strictly before e and entered
    no intersection between that leaving and e. -/
def firstAfterStand : Formula :=
  .existsRegion (.lit "curb_zone") "r"
    (.and (.atom "st_curb_zone_kind" [.var "r", .lit "taxicab_stand"] [])
          (.rises (.not leftStandNoIntersectionSince)))

/-- v5 at the entry e into x: a right_turn_only regulatory sign governs a travel region s occupies
    that enters x, or governs x. -/
def signForX : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "right_turn_only"] [])
          (.or (.existsRegion (.lit "travel_region") "l"
                  (.and (.atom "rel_occupies" [vS, .var "l"] [])
                    (.and (.atom "st_lane_enters" [.var "l", .var "x"] [])
                          (.atom "dev_governs" [.var "d", .var "l"] []))))
               (.atom "dev_governs" [.var "d", .var "x"] [])))

/-- The whole selection of the intersection x: s leaves x here, and at its latest entry into x, x
    was the first intersection after a taxicab stand and a right_turn_only sign gave notice. -/
def selectsX : Formula :=
  .and (leavesR "x")
    (.since (.not (entersR "x"))
      (.and (entersR "x") (.and firstAfterStand signForX)))

/-- Applicability: v2 (trigger): upon leaving any stand; v3 (condition): designated in accordance with the provisions of this Section; v5 (condition): when a sign is posted giving notice of this requirement; v6 (condition): at the first; v7 (condition): street; v8 (condition): intersection after it leaves such stand -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "intersection") "x" selectsX)

/-- Obligation: v4 (obligation): shall execute a right-hand turn -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selectsX
      (.cmp (.quantity "drv_motion_heading_change_since_entry" [vS, .var "x"]
               [pHeadingSinceStepCarlaSceneGraph])
            .le (.neg pTurnHeadingMin)))

def rule : Rule :=
  { id := "LVMC_11_60_090"
    laws := ["LVMC-11-60-090"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    purposes := [.deviceInstruction]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_60_090
