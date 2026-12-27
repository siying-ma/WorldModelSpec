/-
  NRS_484B_210_3 — NRS-484B-210-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    v1 (subject): 3. The driver of a vehicle
    v2 (obligation): shall not overtake and pass another vehicle upon the right
    v3 (condition): when such movement requires driving off the paved portion of the highway.

  Elements (span → atoms, derived):
    v1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    v2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived ['drv.interaction.passes_alongside', 'drv.motion.at_rest']
    v3: atoms ['rel.occupies', 'st.shoulder', 'st.roadway', 'st.highway'], derived []

  How each span is written:
    v1 — the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    v2 — the applicability: some road user `v` of the scene that is a vehicle
         (`ru_aggregate v "DEF-NRS-484A-320::vehicle"`), not at rest
         (`drv_motion_at_rest v` false, speed_tolerance p.halt_speed_tolerance), that `s` passes
         alongside (`drv_interaction_passes_alongside s v`, heading_tolerance
         p.following_heading_tolerance, speed_tolerance p.halt_speed_tolerance), and that lies to
         `s`'s left (`rel_bearing s v "left"`: the lateral component of `v` from `s` positive), so
         that `s` passes it on the right. `v` is tied to `s` by the passing relation and the bearing.
    v3 — the obligation, as the record states it: `s` is not off the paved portion, i.e. not
         (a) its footprint overlapping (`rel_occupies`) a shoulder whose `st_shoulder_paved` is
         false, nor (b) overlapping a highway region while overlapping no roadway and no shoulder
         whose `st_shoulder_paved` is true. Each region quantifier is over the kind the record
         names (`shoulder`, `highway`, `roadway`) and anchored to `s` by `rel_occupies`.

  No choice beyond the record's own narrowings was needed; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_210_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAggregate] []

/-- v2: `s` passes the travelling vehicle `v` side by side, with `v` on its left. -/
def passesOnRight (v : String) : Formula :=
  .and (.atom "ru_aggregate" [.var v, vehicleAggregate] [])
    (.and (.not (.derived "drv_motion_at_rest" [.var v] [pHaltSpeedTolerance]))
      (.and (.derived "drv_interaction_passes_alongside" [vS, .var v]
               [pFollowingHeadingTolerance, pHaltSpeedTolerance])
        (.atom "rel_bearing" [vS, .var v, .lit "left"] [])))

/-- Applicability: s passes some travelling vehicle on the right (v2). -/
def applicability : Formula := .existsUser "v" (passesOnRight "v")

/-- v3 (a): the footprint of `s` overlaps a shoulder recorded unpaved. -/
def onUnpavedShoulder : Formula :=
  .existsRegion (.lit "shoulder") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.not (.atom "st_shoulder_paved" [.var "r"] [])))

/-- v3 (b): the footprint of `s` overlaps a highway, and neither a roadway nor a paved shoulder. -/
def offPavementOnHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, .var "h"] [])
      (.and
        (.not (.existsRegion (.lit "roadway") "w" (.atom "rel_occupies" [vS, .var "w"] [])))
        (.not (.existsRegion (.lit "shoulder") "p"
          (.and (.atom "rel_occupies" [vS, .var "p"] [])
            (.atom "st_shoulder_paved" [.var "p"] []))))))

/-- Obligation: while so passing, s does not drive off the paved portion of the highway (v3). -/
def obligation : Formula := .not (.or onUnpavedShoulder offPavementOnHighway)

def rule : Rule :=
  { id := "NRS_484B_210_3"
    laws := ["NRS-484B-210-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_210_3
