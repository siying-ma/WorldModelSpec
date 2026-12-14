/-
  LVMC_11_40_180_C_o1 — LVMC-11-40-180-C

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (C) Whenever any person is riding a bicycle, electric bicycle, or electric scooter
    s2 (trigger): upon a sidewalk
    s3 (obligation): such person shall yield
    s4 (standard): the right-of-way
    s5 (condition): to any pedestrian
    s6 (sibling): and shall give audible signal
    s7 (sibling): before overtaking and passing
    s8 (sibling): such pedestrian

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s2: atoms ['rel.occupies', 'st.sidewalk'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_180_C_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianYieldClearance : Term := .param "p.pedestrian_yield_clearance"
def pPedestrianYieldHorizon : Term := .param "p.pedestrian_yield_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s1: the subject's class is the disjunction of the three admitted aggregates
        (`ru_aggregate s "<id>"`), one leaf per id.
    s2: some region of kind `sidewalk` (st.sidewalk carried by the quantifier's kind) that the
        subject's footprint overlaps (`rel_occupies s r`): the applicability.
    s5: every road user `p` of the scene of the pedestrian aggregate
        (`ru_aggregate p "DEF-NRS-484A-165::pedestrian"`) — a universal in the obligation, so a
        scene with no pedestrian is compliant.
    s4: the danger is `prim_closest_approach_within s p horizon` and the closest-approach
        centre distance (`prim_closest_approach_distance s p horizon`) strictly below the
        clearance; the distance primitive is undefined when there is no approach, where the
        `within` leaf is false and decides the conjunction.
    s3: yielding is `drv_motion_at_rest s halt_speed_tolerance` while such a danger holds.
  No choice beyond the record's own narrowings was made.
-/

def vP : Arg := .var "p"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- Applicability: s2 (trigger): upon a sidewalk -/
def applicability : Formula :=
  .existsRegion (.lit "sidewalk") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- s5 with s4: `p` is a pedestrian and the subject and `p` approach within the horizon to a
    closest distance below the clearance. -/
def danger : Formula :=
  .and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
    (.and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianYieldHorizon])
      (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianYieldHorizon])
        .lt pPedestrianYieldClearance))

/-- Obligation: s3 (obligation): such person shall yield; s4 (standard): the right-of-way;
    s5 (condition): to any pedestrian -/
def obligation : Formula :=
  .forallUser "p" (.implies danger (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_40_180_C_o1"
    laws := ["LVMC-11-40-180-C"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: approaching 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_yield_horizon", "p.pedestrian_yield_clearance"]
          convention := "traffic-conflict technique: direction, speed and proximity give rise to the danger of a crash where, under constant velocities, the centres of the rider and the pedestrian approach within the time-to-collision horizon (p.pedestrian_yield_horizon) to a closest distance below the conflict clearance (p.pedestrian_yield_clearance)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_40_180_C_o1
