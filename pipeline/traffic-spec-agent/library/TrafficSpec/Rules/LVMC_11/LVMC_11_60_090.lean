/-
  LVMC_11_60_090 — LVMC-11-60-090

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (subject): Any cab
    c2 (trigger): upon leaving
    c3 (trigger): any stand
    c4 (reference): designated in accordance with the provisions of this Section
    c5 (obligation): shall execute a right-hand turn
    c6 (condition): when a sign is posted giving notice of this requirement
    c7 (condition): at the first
    c8 (condition): street
    c9 (condition): intersection after it leaves such stand

  Elements (span → atoms, derived):
    c1: atoms ['ru.taxicab'], derived []
    c2: atoms ['rel.occupies'], derived ['drv.position.leaves_region']
    c3: atoms ['st.curb_zone'], derived []
    c5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    c6: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    c7: atoms ['rel.occupies', 'st.intersection'], derived []
    c9: atoms ['rel.occupies', 'st.intersection', 'st.curb_zone'], derived ['drv.position.enters_region', 'drv.position.leaves_region']

  How each span is written:
    c1: `ru_taxicab s` is the class of the binder.
    c2, c3, c6 (`leftStandSigned k`): s leaves the curb zone k (drv.position.leaves_region) and, at
        that observation, some regulatory sign d of code right_turn_only whose conditions hold for s
        (prim.conditions_hold) governs (dev.governs) a travel region r s's footprint overlaps
        (rel.occupies). k is a curb zone (st.curb_zone) of kind taxicab_stand.
    c7, c9 (`firstAfter x k`): "s's occupancy of an intersection has risen only once since it left
        k, at its entry into x". With `inInt` = s's footprint overlaps some intersection:
        `noRiseSinceLeft` = since(¬rises inInt, leftStandSigned k) — no rise since leaving k;
        `entryIsFirst x` = s enters x (drv.position.enters_region) at an observation where
        `noRiseSinceLeft` turns false, i.e. the entry into x is the first rise since leaving k
        (`rises (¬ noRiseSinceLeft)`: held at the observation before, fails here);
        `firstAfter` = no further rise since that entry, written as: at the last observation at
        which s occupied x (the one before it leaves x: since(¬occupies x, Φ ∧ occupies x)), Φ =
        since(inInt, entryIsFirst x) held — s occupied some intersection at every observation from
        the entry into x to then. Since s occupies x at that observation, an unbroken occupancy is
        exactly the absence of a further rise. Together: exactly one rise since leaving k, and it is
        the entry into x. This is the count the record states (risen exactly once) written without
        a count literal: the node declares no literal, and `count … .eq 1` would carry a bare `1`.
    c2/c5 at x: the judged observation is the one at which s leaves x (drv.position.leaves_region).
    c5 (obligation): s's heading change since it entered x
        (drv.motion.heading_change_since_entry, step p.heading_since_step_carla_scene_graph) is at
        most minus p.turn_heading_min. The obligation re-selects x with the applicability's whole
        selection (`selX`), and requires the turn at every x so selected.
    c8: the assumption asm.within_city_limits.
    c4: residue (the record's).
  History: every search into the past (since, rises) reads only the recording; the leaving of k
  must be observed in it.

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

/-- Class of `s`: ru.taxicab -/
def clsS : Formula := .atom "ru_taxicab" [vS] []

/-- c6: a right_turn_only regulatory sign whose conditions hold for s governs a travel region s's
    footprint overlaps. -/
def signGoverningS : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "right_turn_only"] [])
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- c2, c3, c6: s leaves the stand k while the sign governs it. -/
def leftStandSigned : Formula :=
  .and (.derived "drv_position_leaves_region" [vS, .var "k"] []) signGoverningS

/-- c7: s's footprint overlaps some intersection (variable name `y`). -/
def inInt (y : String) : Formula :=
  .existsRegion (.lit "intersection") y (.atom "rel_occupies" [vS, .var y] [])

/-- No rise of s's intersection occupancy since it left k (with the sign). -/
def noRiseSinceLeft : Formula :=
  .since (.not (.rises (inInt "y1"))) leftStandSigned

/-- c9: s enters x at the first rise of its intersection occupancy since leaving k. -/
def entryIsFirst : Formula :=
  .and (.derived "drv_position_enters_region" [vS, .var "x"] [])
       (.rises (.not noRiseSinceLeft))

/-- s's footprint overlaps x. -/
def inX : Formula := .atom "rel_occupies" [vS, .var "x"] []

/-- c7, c9: x is the first intersection after k: since leaving k, s's occupancy of an intersection
    has risen exactly once, at its entry into x. Written as: at the last observation at which s
    occupied x (the one before it leaves x), s had occupied some intersection at every observation
    since that first-rise entry into x (so its occupancy rose no more). The outer `since` reads the
    inner one at that last observation in x. -/
def firstAfter : Formula :=
  .since (.not inX) (.and (.since (inInt "y2") entryIsFirst) inX)

/-- The whole selection of x (free): s leaves x now, and x is the first intersection after a
    taxicab stand k that s left while the sign governed it. -/
def selX : Formula :=
  .and (.derived "drv_position_leaves_region" [vS, .var "x"] [])
    (.existsRegion (.lit "curb_zone") "k"
      (.and (.atom "st_curb_zone_kind" [.var "k", .lit "taxicab_stand"] []) firstAfter))

/-- Applicability: c2 (trigger): upon leaving; c3 (trigger): any stand; c6 (condition): when a sign is posted giving notice of this requirement; c7 (condition): at the first; c8 (condition): street; c9 (condition): intersection after it leaves such stand -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "intersection") "x" selX)

/-- Obligation: c5 (obligation): shall execute a right-hand turn -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selX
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
    purposes := [.deviceInstruction]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["Names the provisions under which a stand is designated, no rule of the corpus; the designation itself is what st.curb_zone of kind taxicab_stand records."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_60_090
