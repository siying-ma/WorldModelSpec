/-
  LVMC_11_20_060_o3 — LVMC-11-20-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    c1 (condition): within a business or residence district
    t1 (trigger): emerging or entering an alley, driveway or building
    o1 (sibling): shall stop such vehicle
    t2 (sibling): immediately prior to driving onto a sidewalk or onto the sidewalk area extending across any alleyway or driveway
    o2 (sibling): yielding the right-of-way to
    c2 (sibling): any pedestrian
    d1 (sibling): as may be necessary to avoid collision
    b1 (boilerplate): and
    t3 (trigger): upon entering the roadway
    o3 (obligation): shall yield the right-of-way to
    c3 (condition): all vehicles approaching on said roadway

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t1: atoms ['st.driveway_or_alley_entrance', 'rel.occupies'], derived []
    t3: atoms ['st.roadway', 'rel.occupies'], derived ['drv.position.enters_region']
    c3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.roadway', 'prim.closest_approach_within'], derived []

  How each is written:
    s1: the binder `s`'s class is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c1: `.asm "asm.in_business_or_residence_district"` in the applicability.
    t1: a region `e` of kind driveway_or_alley_entrance whose kind is alley or property, or whose
        private attribute is recorded true (the record's reading of alley / building / driveway);
        `s`'s footprint overlaps `e` (rel_occupies) at the entry and at every observation since.
    t3: a region `r` of kind roadway; `.since (occ s r ∧ occ s e) (enters_region s r ∧ occ s e)`.
    c3 + o3: in the obligation, for every roadway r and entrance e satisfying the same selection
        (restated whole, rule 3c), `s` is at rest (drv.motion.at_rest, p.halt_speed_tolerance) or
        there is no vehicle v ≠ s occupying r with prim.closest_approach_within(s, v,
        p.yield_critical_gap) and rel_surface_gap(s, v) < kin_speed(v) · p.yield_critical_gap.
  No choice beyond the record was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_20_060_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate `DEF-NRS-484A-320::vehicle` of a road user. -/
def vehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle vS

/-- t1: the entrance `e` is of kind alley, of kind property (a building), or recorded private
    (a driveway, DEF-NRS-484A-190, read through the private attribute). -/
def entranceQualifies : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "alley"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "property"] [])
         (.atom "st_driveway_or_alley_entrance_private" [.var "e"] []))

/-- t1 + t3: since the observation at which `s` entered roadway `r` while overlapping entrance `e`,
    `s` has overlapped both `r` and `e` at every observation. -/
def emergedOnto : Formula :=
  .since
    (.and (.atom "rel_occupies" [vS, .var "r"] []) (.atom "rel_occupies" [vS, .var "e"] []))
    (.and (.derived "drv_position_enters_region" [vS, .var "r"] [])
          (.atom "rel_occupies" [vS, .var "e"] []))

/-- The whole selection of the pair (r, e): a qualifying entrance and the since formula. -/
def selected : Formula := .and entranceQualifies emergedOnto

/-- Applicability: c1 (condition): within a business or residence district; t1 (trigger): emerging or entering an alley, driveway or building; t3 (trigger): upon entering the roadway; c3 (condition): all vehicles approaching on said roadway -/
def applicability : Formula :=
  .and (.asm "asm.in_business_or_residence_district")
    (.existsRegion (.lit "roadway") "r"
      (.existsRegion (.lit "driveway_or_alley_entrance") "e" selected))

/-- c3 + o3: a vehicle `v` other than `s` on the same roadway `r`, closing on `s` within the
    critical gap, and nearer to `s` (body gap) than its speed times the critical gap. -/
def dangerousApproach : Formula :=
  .existsUser "v"
    (.and (vehicle (.var "v"))
      (.and (.not (.same (.var "v") vS))
        (.and (.atom "rel_occupies" [.var "v", .var "r"] [])
          (.and (.derived "prim_closest_approach_within" [vS, .var "v"] [pYieldCriticalGap])
            (.cmp (.measure "rel_surface_gap" [vS, .var "v"]) .lt
                  (.mul (.measure "kin_speed" [.var "v"]) pYieldCriticalGap))))))

/-- Obligation: o3 (obligation): shall yield the right-of-way to -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.forallRegion (.lit "driveway_or_alley_entrance") "e"
      (.implies selected
        (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
             (.not dangerousApproach))))

def rule : Rule :=
  { id := "LVMC_11_20_060_o3"
    laws := ["LVMC-11-20-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "shall yield the right-of-way to (DEF-NRS-484A-210: approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash)"
          concepts := ["drv.motion.at_rest", "kin.speed", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.yield_critical_gap", "p.halt_speed_tolerance"]
          convention := "gap acceptance at an unsignalized entry: the subject proceeds onto the roadway only where every vehicle approaching on it is farther than the distance it covers at its own speed within the critical gap; a nearer approaching vehicle is the danger of a crash and the subject must be at rest"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_20_060_o3
