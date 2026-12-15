/-
  NRS_484B_210_2 — NRS-484B-210-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (subject): 2. The driver of a vehicle
    u2 (obligation): may overtake and pass another vehicle upon the right only
    u3 (standard): under conditions permitting such movement in safety.

  Elements (span → atoms, derived):
    u1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    u2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived ['drv.interaction.passes_alongside', 'drv.motion.at_rest']

  How each span is written:
    u1: the binder class is ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    u2: the applicability: some road user v other than s, ru_aggregate(v, vehicle), not
        drv_motion_at_rest(v) (p.halt_speed_tolerance), drv_interaction_passes_alongside(s, v)
        (p.following_heading_tolerance, p.halt_speed_tolerance), and rel_bearing(s, v, "left")
        (the lateral component of v's bearing in s's frame positive). `.not (.same s v)` only
        keeps s from being its own candidate.
    u3: the obligation: for every road user w of the scene other than s, whatever its class, not
        (prim_closest_approach_within(s, w; p.conflict_horizon) and
         prim_closest_approach_distance(s, w; p.conflict_horizon) < p.conflict_clearance).
  No choice beyond the record's own reading was needed; no narrowing is added.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_210_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s` (u1): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, aggVehicle] []

/-- u2: `s` passes the road user `v` on the right: `v` a vehicle, not at rest, `s` side by side
    with it, faster, travelling the same way, and `v` to `s`'s left. -/
def passesOnRight (v : Arg) : Formula :=
  .and (.not (.same vS v))
    (.and (.atom "ru_aggregate" [v, aggVehicle] [])
      (.and (.not (.derived "drv_motion_at_rest" [v] [pHaltSpeedTolerance]))
        (.and (.derived "drv_interaction_passes_alongside" [vS, v]
                [pFollowingHeadingTolerance, pHaltSpeedTolerance])
              (.atom "rel_bearing" [vS, v, .lit "left"] []))))

/-- Applicability (u2): `s` passes some vehicle upon the right at the judged observation. -/
def applicability : Formula := .existsUser "v" (passesOnRight (.var "v"))

/-- u3: road user `w` comes, under constant velocities, within the conflict clearance of `s`
    within the horizon. -/
def nearApproach (w : Arg) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, w] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, w] [pConflictHorizon]) .lt pConflictClearance)

/-- Obligation (u3): the pass is made in safety — no other road user of the scene, whatever its
    class, makes a near approach to `s`. -/
def obligation : Formula :=
  .forallUser "w" (.implies (.not (.same vS (.var "w"))) (.not (nearApproach (.var "w"))))

def rule : Rule :=
  { id := "NRS_484B_210_2"
    laws := ["NRS-484B-210-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "conditions permitting such movement in safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the pass is made in safety where no road user of the scene approaches the subject, under constant velocities, to a centre distance below the conflict clearance within the time-to-collision horizon"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_210_2
