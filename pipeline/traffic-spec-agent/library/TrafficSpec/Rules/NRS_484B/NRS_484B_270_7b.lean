/-
  NRS_484B_270_7b — NRS-484B-270-7b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): 7.
    s1 (subject): The operator of a bicycle, an electric bicycle or an electric scooter
    o1 (obligation): shall not: (b) Overtake and pass
    c1 (condition): a motor vehicle
    st1 (standard): unless the operator can do so safely without endangering himself or herself or the occupants of the motor vehicle.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    o1: atoms [], derived ['drv.interaction.draws_ahead_from_behind', 'drv.interaction.wholly_behind']
    c1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []

  How each is written:
    s1 — the class of `s` is the disjunction of the three admitted aggregates (`ru_aggregate` with
         each id). The operator is the tracked road user itself (the record's agency reading).
    o1 + c1 — the rule applies where some road user `m` of the motor vehicle aggregate is drawn
         ahead of from behind by `s` at the observation (`drv_interaction_draws_ahead_from_behind s m`).
    st1 — the obligation takes every such `m` again (same selection: aggregate and the event) and
         requires that, at every observation from the latest one at which `s` lay wholly behind `m`
         (`drv_interaction_wholly_behind s m`) up to and including this one, the pass was safe:
         `since safe (wholly_behind s m ∧ safe)` — `since` is ψ here or φ here and `since` at the
         observation before, so it holds exactly when some earlier-or-current observation had `s`
         wholly behind `m` and `safe` there, and `safe` at every later observation up to now; a
         failure of `safe` at or after the latest such observation falsifies it.
         `safe` at an observation is: (1) `s` in contact (`rel_contact`) with no other road user;
         (2) where neither lies wholly behind the other (abreast), the surface gap `rel_surface_gap`
         from `s` to `m` (read without a component: the distance between the nearest points) is at
         least p.bicycle_passing_clearance; (3) no road user other than `s` and `m` approaches `s`
         within p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach centre
         distance (`prim_closest_approach_distance`) below p.conflict_clearance.
    No choice beyond the record was made: the surface gap is read as the record names it (the
    distance, which while the projections overlap is the lateral gap of the parameter's convention).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_7b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicyclePassingClearance : Term := .param "p.bicycle_passing_clearance"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of road user `v` in an admitted aggregate. -/
def agg (v : String) (id : String) : Formula := .atom "ru_aggregate" [.var v, .lit id] []

/-- `a` lies wholly behind `b`, measured along `b`'s heading. -/
def whollyBehind (a b : String) : Formula :=
  .derived "drv_interaction_wholly_behind" [.var a, .var b] []

/-- `a` draws ahead of `b`, having come up from behind it (an event). -/
def drawsAhead (a b : String) : Formula :=
  .derived "drv_interaction_draws_ahead_from_behind" [.var a, .var b] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  .or (.or (agg "s" "DEF-NRS-484A-025::bicycle") (agg "s" "DEF-NRS-484B-017::electric_bicycle"))
      (agg "s" "DEF-NRS-484B-018::electric_scooter")

/-- The motor vehicle `m` that `s` overtakes and passes at this observation (o1, c1). -/
def passed (mv : String) : Formula :=
  .and (agg mv "DEF-NRS-484A-130::motor_vehicle") (drawsAhead "s" mv)

/-- Applicability: c1 (condition): a motor vehicle -/
def applicability : Formula := .existsUser "m" (passed "m")

/-- (1) `s` is in contact with no other road user. -/
def noContact : Formula :=
  .forallUser "u"
    (.implies (.not (.same (.var "u") vS)) (.not (.atom "rel_contact" [vS, .var "u"] [])))

/-- (2) While abreast of `m`, the body gap to `m` is at least the passing clearance. -/
def gapKept (mv : String) : Formula :=
  .implies (.and (.not (whollyBehind "s" mv)) (.not (whollyBehind mv "s")))
    (.cmp (.measure "rel_surface_gap" [vS, .var mv]) .ge pBicyclePassingClearance)

/-- (3) No road user other than `s` and `m` approaches `s` within the conflict horizon to below
    the conflict clearance. -/
def noConflict (mv : String) : Formula :=
  .forallUser "w"
    (.implies (.and (.not (.same (.var "w") vS)) (.not (.same (.var "w") (.var mv))))
      (.not (.and (.derived "prim_closest_approach_within" [vS, .var "w"] [pConflictHorizon])
                  (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "w"] [pConflictHorizon])
                        .lt pConflictClearance))))

/-- The pass is safe at an observation (st1). -/
def safeAt (mv : String) : Formula := .and noContact (.and (gapKept mv) (noConflict mv))

/-- Obligation: o1 (obligation): shall not: (b) Overtake and pass; st1 (standard): unless the operator can do so safely without endangering himself or herself or the occupants of the motor vehicle. -/
def obligation : Formula :=
  .forallUser "m"
    (.implies (passed "m")
      (.since (safeAt "m") (.and (whollyBehind "s" "m") (safeAt "m"))))

def rule : Rule :=
  { id := "NRS_484B_270_7b"
    laws := ["NRS-484B-270-7b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "can do so safely without endangering himself or herself or the occupants of the motor vehicle"
          concepts := ["drv.interaction.wholly_behind", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact", "rel.surface_gap"]
          params := ["p.bicycle_passing_clearance", "p.conflict_horizon", "p.conflict_clearance"]
          convention := "Endangering the occupants of the motor vehicle is read as contact with it (rel.contact) or passing it, while abreast, with a body gap (rel.surface_gap) below the door-and-mirror-zone clearance of bicycle facility design (p.bicycle_passing_clearance); endangering the rider is read as contact with any road user or a serious conflict of the traffic-conflict technique: another road user approaching the rider within the time-to-collision horizon (p.conflict_horizon) to a closest-approach centre distance below the clearance at which bodies nearly touch (p.conflict_clearance). Each is read at every observation of the pass, from the latest observation at which the rider lay wholly behind the motor vehicle to the observation at which it draws ahead."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_270_7b
