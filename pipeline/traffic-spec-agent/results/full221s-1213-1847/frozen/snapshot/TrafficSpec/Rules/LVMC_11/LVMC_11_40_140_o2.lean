/-
  LVMC_11_40_140_o2 — LVMC-11-40-140

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The operator of a bicycle, electric bicycle, or electric scooter
    s2 (condition): within a business or residence district
    s3 (trigger): entering into or emerging from an alley, driveway or building
    s4 (sibling): shall stop such vehicle
    s5 (condition): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway, driveway or building
    s6 (obligation): yielding the right-of-way to
    s7 (condition): any pedestrian
    s8 (standard): as may be necessary to avoid collision

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle', 'ru.aggregate=DEF-LVMC-11-02-083::electric_scooter'], derived []
    s3: atoms ['rel.occupies', 'st.driveway_or_alley_entrance'], derived []
    s5: atoms ['rel.occupies', 'st.sidewalk', 'st.region_geometry'], derived []
    s6: atoms [], derived ['drv.motion.at_rest']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []

  How each span is written:
    s1: class = disjunction of the three ru_aggregate atoms on `s`.
    s2: `.asm "asm.in_business_or_residence_district"` in the applicability.
    s3: some region `d` of kind driveway_or_alley_entrance with rel_occupies s d.
    s5: some region `w` of kind sidewalk with rel_occupies s w, or st_region_geometry_distance s w
        ≤ p.stop_point_tolerance (the applicability text of the record).
    s7: the obligation quantifies over every road user `p` of the scene; the duty binds for those
        with ru_aggregate p DEF-NRS-484A-165::pedestrian (the subject itself is no pedestrian).
    s8: prim_closest_approach_within s p (horizon) ∧ prim_closest_approach_distance s p (horizon)
        < p.pedestrian_yield_clearance ("below" read as strict).
    s6: drv_motion_at_rest s (p.halt_speed_tolerance) wherever such a conflict holds.
  No narrowing of my own: the record's applicability and obligation are written as stated.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_140_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianYieldClearance : Term := .param "p.pedestrian_yield_clearance"
def pPedestrianYieldHorizon : Term := .param "p.pedestrian_yield_horizon"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The quantified variables: the entrance region, the sidewalk region, a road user of the scene. -/
def vD : Arg := .var "d"
def vW : Arg := .var "w"
def vP : Arg := .var "p"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-LVMC-11-02-082::electric_bicycle, ru.aggregate=DEF-LVMC-11-02-083::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-082::electric_bicycle"] [])
         (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-083::electric_scooter"] []))

/-- s2: the declared assumption. -/
def inDistrict : Formula := .asm "asm.in_business_or_residence_district"

/-- s3: the subject's footprint overlaps a driveway or alley entrance region. -/
def atEntrance : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "d" (.atom "rel_occupies" [vS, vD] [])

/-- s5: the subject's footprint overlaps a sidewalk region, or its body lies within the stop-point
    tolerance of one (the place immediately prior to driving onto it). -/
def atSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w"
    (.or (.atom "rel_occupies" [vS, vW] [])
         (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pStopPointTolerance))

/-- Applicability: s2 (condition): within a business or residence district; s3 (trigger): entering into or emerging from an alley, driveway or building; s5 (condition): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway, driveway or building; s7 (condition): any pedestrian -/
def applicability : Formula :=
  .and inDistrict (.and atEntrance atSidewalk)

/-- s7: `p` is a pedestrian (admitted aggregate). -/
def isPedestrian : Formula :=
  .atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s8: yielding is necessary — under constant velocities the centres approach within the horizon
    to a closest distance below the conflict clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianYieldHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianYieldHorizon])
             .lt pPedestrianYieldClearance)

/-- s6: yielding read as the subject at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: s6 (obligation): yielding the right-of-way to; s8 (standard): as may be necessary to avoid collision -/
def obligation : Formula :=
  .forallUser "p" (.implies (.and isPedestrian conflict) atRest)

def rule : Rule :=
  { id := "LVMC_11_40_140_o2"
    laws := ["LVMC-11-40-140"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as may be necessary to avoid collision"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_yield_horizon", "p.pedestrian_yield_clearance"]
          convention := "traffic-conflict technique: yielding is necessary where, under constant velocities, the centres of the rider and the pedestrian approach within the time-to-collision horizon (p.pedestrian_yield_horizon) to a closest distance below the conflict clearance (p.pedestrian_yield_clearance)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_40_140_o2
