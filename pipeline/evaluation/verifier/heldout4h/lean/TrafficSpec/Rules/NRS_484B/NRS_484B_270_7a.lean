/-
  NRS_484B_270_7a — NRS-484B-270-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (boilerplate): 7.
    f2 (subject): The operator of a bicycle, an electric bicycle or an electric scooter
    f3 (standard): shall not: (a) Intentionally
    f4 (obligation): interfere with the movement
    f5 (trigger): of a motor vehicle
    f6 (boilerplate): or

  Elements (span → atoms, derived):
    f2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    f4: atoms ['kin.accel_longitudinal'], derived []
    f5: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_7a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    f2: the class of `s` is the disjunction of the three admitted aggregates (ru_aggregate with the
        aggregate id); "the operator of" is the record's agency reading (the device's conduct).
    f5: every road user `v` other than `s` (`not (same v s)`) of the aggregate
        DEF-NRS-484A-130::motor_vehicle, quantified inside the obligation (not in the applicability,
        which is `tt` as the record states); `v` is tied to `s` by the closest-approach primitives.
    f3 + f4: the forbidden conjunction, as the record's operationalization states it: `s` not at
        rest (drv.motion.at_rest with p.halt_speed_tolerance), the centres approach within
        p.conflict_horizon (prim.closest_approach_within), the closest centre distance below
        p.conflict_clearance (prim.closest_approach_distance), and `v`'s kin.accel_longitudinal at
        most minus p.conflict_response_deceleration. Where the centres do not approach, the
        `within` conjunct is false and decides the conjunction.
  No choice beyond the record's was made: no narrowing of this session's own.
-/

def vV : Arg := .var "v"

def aggregate (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  .or (aggregate vS "DEF-NRS-484A-025::bicycle")
    (.or (aggregate vS "DEF-NRS-484B-017::electric_bicycle")
      (aggregate vS "DEF-NRS-484B-018::electric_scooter"))

/-- Applicability: always, for `s` of its class; the motor vehicle (f5) is quantified in the obligation. -/
def applicability : Formula := .tt

/-- f3 + f4: the rider moving into a conflict with `v` that forces `v` to brake. -/
def interferes : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.and (.derived "prim_closest_approach_within" [vS, vV] [pConflictHorizon])
      (.and (.cmp (.quantity "prim_closest_approach_distance" [vS, vV] [pConflictHorizon]) .lt
               pConflictClearance)
        (.cmp (.measure "kin_accel_longitudinal" [vV]) .le (.neg pConflictResponseDeceleration))))

/-- Obligation: f3 (standard): shall not: (a) Intentionally; f4 (obligation): interfere with the movement; f5: of a motor vehicle -/
def obligation : Formula :=
  .forallUser "v"
    (.implies (.and (.not (.same vV vS)) (aggregate vV "DEF-NRS-484A-130::motor_vehicle"))
      (.not interferes))

def rule : Rule :=
  { id := "NRS_484B_270_7a"
    laws := ["NRS-484B-270-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "Intentionally (interfering): a state of mind"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.halt_speed_tolerance", "p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration"]
          convention := "intent read through the rider's own conduct: the rider is moving (not at rest within the standstill tolerance) while its centre and the motor vehicle's approach within p.conflict_horizon to below p.conflict_clearance and the motor vehicle brakes at least p.conflict_response_deceleration (traffic-conflict technique)"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_7a
