/-
  NRS_484B_113_2 — NRS-484B-113-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle:
    s2 (obligation): Shall not back into an intersection, on or over a crosswalk, or around a
    s3 (condition): street
    s4 (condition): corner.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['st.intersection', 'st.crosswalk', 'rel.occupies', 'kin.yaw_rate'], derived ['drv.motion.backing']
    s4: atoms ['st.intersection', 'rel.occupies'], derived []

  How each is written:
    s1 — the class of `ego`: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`. The applicability is
         `.tt`: the record binds the prohibition at every observation of a vehicle.
    s2 — the obligation is the negation of three limbs, each a state at the judged observation:
         (a) "back into an intersection": for some intersection `i`,
             `since (backing ∧ occupies ego i) (backing ∧ rises (occupies ego i))` — the footprint
             came to overlap `i` at an observation at which ego was backing, and ego has backed
             with its footprint over `i` at every observation since (the record's "having backed
             continuously since the observation at which its footprint came to overlap I").
             Before the first observation the past is unknown, as Core's `since` reads it.
         (b) "on or over a crosswalk": backing while the footprint overlaps some crosswalk `c`.
         (c) "around a street corner" (s3, s4): backing while the footprint overlaps some
             intersection `j` and |kin.yaw_rate| is above p.yaw_rate_resolution (strict: "above"),
             where asm.within_city_limits holds (the ways meeting there are streets).
         Backing is `drv_motion_backing ego` with p.speed_resolution as its tolerance.
    s3 — asm.within_city_limits, conjoined into limb (c) as the record's obligation places it.
    s4 — the corner is read over the intersection region (st.intersection, rel.occupies) of limb (c).

  Each region quantifier is anchored by rel_occupies on ego. No choice beyond the record's own
  narrowings was made, so `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_113_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: the prohibition binds a vehicle at every observation. -/
def applicability : Formula := .tt

/-- drv.motion.backing of ego, with the speed resolution as its tolerance. -/
def backing : Formula := .derived "drv_motion_backing" [vEgo] [pSpeedResolution]

/-- ego's footprint overlaps the region bound to `r`. -/
def occupies (r : String) : Formula := .atom "rel_occupies" [vEgo, .var r] []

/-- (a) Backing into an intersection: entered backing, and backing over it ever since. -/
def backIntoIntersection : Formula :=
  .existsRegion (.lit "intersection") "i"
    (.since (.and backing (occupies "i"))
            (.and backing (.rises (occupies "i"))))

/-- (b) Backing on or over a crosswalk. -/
def backOverCrosswalk : Formula :=
  .and backing (.existsRegion (.lit "crosswalk") "c" (occupies "c"))

/-- (c) Backing around a street corner: over an intersection, the heading turning, in a city. -/
def backAroundCorner : Formula :=
  .and backing
    (.and (.existsRegion (.lit "intersection") "j" (occupies "j"))
      (.and (.cmp (.abs (.measure "kin_yaw_rate" [vEgo])) .gt pYawRateResolution)
            (.asm "asm.within_city_limits")))

/-- Obligation: s2 (obligation): Shall not back into an intersection, on or over a crosswalk, or
    around a (s3) street (s4) corner. -/
def obligation : Formula :=
  .not (.or backIntoIntersection (.or backOverCrosswalk backAroundCorner))

def rule : Rule :=
  { id := "NRS_484B_113_2"
    laws := ["NRS-484B-113-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_113_2
