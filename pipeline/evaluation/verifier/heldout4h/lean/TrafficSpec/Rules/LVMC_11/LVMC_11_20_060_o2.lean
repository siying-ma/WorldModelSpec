/-
  LVMC_11_20_060_o2 — LVMC-11-20-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    c1 (condition): within a business or residence district
    t1 (trigger): emerging or entering an alley, driveway or building
    o1 (sibling): shall stop such vehicle
    t2 (trigger): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway or driveway
    o2 (obligation): yielding the right-of-way to
    c2 (condition): any pedestrian
    d1 (standard): as may be necessary to avoid collision
    b1 (boilerplate): and
    t3 (sibling): upon entering the roadway
    o3 (sibling): shall yield the right-of-way to
    c3 (sibling): all vehicles approaching on said roadway

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t1: atoms ['st.driveway_or_alley_entrance', 'rel.occupies'], derived []
    t2: atoms ['st.sidewalk', 'rel.occupies'], derived []
    o2: atoms [], derived ['drv.motion.at_rest']
    c2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []

  How each is written:
    s1: the binder's class, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c1: the assumption `asm.in_business_or_residence_district`.
    t1: some region e of kind driveway_or_alley_entrance that s occupies, with e of kind alley or
        of kind property (one atom, two spellings) or recorded private — the record's selection.
    t2: some region w of kind sidewalk that s occupies, at the same observation.
    o2: s at rest (drv_motion_at_rest with p.halt_speed_tolerance), or no conflicting pedestrian.
    c2: every road user p other than s that is a member of DEF-NRS-484A-165::pedestrian.
    d1: conflict = surface gap(s, p) below p.pedestrian_yield_clearance, or the centres approach
        within p.pedestrian_yield_horizon to a closest-approach distance below the clearance.

  No choice beyond the record: no narrowing declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_20_060_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vP : Arg := .var "p"
def vE : Arg := .var "e"
def vW : Arg := .var "w"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianYieldClearance : Term := .param "p.pedestrian_yield_clearance"
def pPedestrianYieldHorizon : Term := .param "p.pedestrian_yield_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2: s's footprint overlaps a sidewalk region. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [vS, vW] [])

/-- t1: s's footprint overlaps an entrance of kind alley, of kind property, or recorded private. -/
def atEntrance : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and (.atom "rel_occupies" [vS, vE] [])
      (.or (.or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "alley"] [])
                (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "property"] []))
           (.atom "st_driveway_or_alley_entrance_private" [vE] [])))

/-- Applicability: c1 (condition): within a business or residence district; t1 (trigger): emerging or entering an alley, driveway or building; t2 (trigger): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway or driveway -/
def applicability : Formula :=
  .and (.asm "asm.in_business_or_residence_district") (.and onSidewalk atEntrance)

/-- d1: pedestrian p is in conflict with s. -/
def conflict : Formula :=
  .or (.cmp (.measure "rel_surface_gap" [vS, vP]) .lt pPedestrianYieldClearance)
      (.and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianYieldHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianYieldHorizon])
                  .lt pPedestrianYieldClearance))

/-- c2: a pedestrian other than s in conflict with it. -/
def pedestrianInConflict : Formula :=
  .existsUser "p"
    (.and (.not (.same vS vP))
      (.and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] []) conflict))

/-- Obligation: o2 (obligation): yielding the right-of-way to; d1 (standard): as may be necessary to avoid collision -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) (.not pedestrianInConflict)

def rule : Rule :=
  { id := "LVMC_11_20_060_o2"
    laws := ["LVMC-11-20-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as may be necessary to avoid collision"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.pedestrian_yield_horizon", "p.pedestrian_yield_clearance"]
          convention := "traffic-conflict technique for vehicle-pedestrian conflicts: yielding is necessary where the bodies are already closer than the clearance (rel.surface_gap) or where, under constant velocities, the two approach within the time-to-collision horizon to a centre distance below the clearance (the danger of a crash of DEF-NRS-484A-210: direction, speed and proximity)"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_20_060_o2
