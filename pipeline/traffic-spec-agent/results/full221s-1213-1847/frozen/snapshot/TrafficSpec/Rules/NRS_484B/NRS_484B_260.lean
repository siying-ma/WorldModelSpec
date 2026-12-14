/-
  NRS_484B_260 — NRS-484B-260

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (subject): The driver of a vehicle
    u2 (trigger): about to enter or cross a highway
    u3 (trigger): from a private way
    u4 (obligation): shall yield the right-of-way
    u5 (condition): to all vehicles approaching on such highway

  Elements (span → atoms, derived):
    u1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    u2: atoms ['rel.occupies', 'st.roadway', 'st.highway', 'st.on_way'], derived ['drv.position.enters_region']
    u3: atoms ['st.driveway_or_alley_entrance', 'rel.occupies', 'st.on_way'], derived []
    u4: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    u5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.travel_region', 'st.on_way', 'st.highway'], derived []

  How each span is written:
    u1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    u2: a highway `h` (st.highway quantifier) and a roadway `r` (st.roadway quantifier) lying on it
        (`st_on_way r h`); `s` has occupied `r` at every observation since its entry into `r`
        (`since (rel_occupies s r) (drv_position_enters_region s r ∧ …)`): the entry observation and
        every later one while `s` stays on `r`.
    u3: `fromPrivate h` — some driveway or alley entrance `e` (st.driveway_or_alley_entrance
        quantifier) whose private attribute is true, lying on `h`, overlapped by `s`'s footprint —
        read at the observation before the entry. The language has no "previous observation"
        operator; for a formula A it is written exactly, at any observation after the first (the
        entry, a rise, is never the first), as `(A ∧ ¬rises A) ∨ rises (¬A)`: where A holds here it
        held before unless it rose here; where it does not hold here it held before exactly when its
        negation rose here.
    u4: violated where `s` is not at rest (drv_motion_at_rest, p.halt_speed_tolerance) and an
        approaching vehicle `v` closes on `s` within p.yield_critical_gap
        (prim_closest_approach_within) to a closest centre distance at most p.conflict_clearance
        (prim_closest_approach_distance), the two read together.
    u5: `v` is another road user (`¬ same v s`) of the vehicle aggregate whose footprint overlaps a
        travel region (st.travel_region quantifier) lying on the same `h`.
    One region across formulas: the obligation repeats the applicability's whole selection of `h`
    (roadway, entry, private entrance before the entry) before reading the vehicles on it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_260

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAggregate] []

/-- u3: `s`'s footprint overlaps a driveway or alley entrance whose private attribute is true and
    that lies on highway `h`. -/
def onPrivateEntrance (h : String) : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and (.atom "rel_occupies" [vS, .var "e"] [])
      (.and (.atom "st_driveway_or_alley_entrance_private" [.var "e"] [])
        (.atom "st_on_way" [.var "e", .var h] [])))

/-- A formula at the previous observation, at any observation but the first:
    `(A ∧ ¬rises A) ∨ rises (¬A)`. -/
def previously (a : Formula) : Formula :=
  .or (.and a (.not (.rises a))) (.rises (.not a))

/-- u2 + u3: `s` occupies a roadway `r` lying on `h`, and has at every observation since its entry
    into `r`, at the observation before which it overlapped a private entrance lying on `h`. -/
def selection (h : String) : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "st_on_way" [.var "r", .var h] [])
      (.since (.atom "rel_occupies" [vS, .var "r"] [])
        (.and (.derived "drv_position_enters_region" [vS, .var "r"] [])
          (previously (onPrivateEntrance h)))))

/-- Applicability: u2 (trigger): about to enter or cross a highway; u3 (trigger): from a private way -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h" (selection "h")

/-- u5 + u4: some vehicle `v` other than `s`, on a travel region lying on `h`, approaching `s`
    under constant velocities within the critical gap to a closest centre distance at most the
    conflict clearance. -/
def approachingVehicle (h : String) : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (.atom "ru_aggregate" [.var "v", .lit vehicleAggregate] [])
        (.and
          (.existsRegion (.lit "travel_region") "tr"
            (.and (.atom "rel_occupies" [.var "v", .var "tr"] [])
              (.atom "st_on_way" [.var "tr", .var h] [])))
          (.and (.derived "prim_closest_approach_within" [vS, .var "v"] [pYieldCriticalGap])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pYieldCriticalGap])
              .le pConflictClearance)))))

/-- Obligation: u4 (obligation): shall yield the right-of-way — `s` at rest, or no vehicle
    approaching on the highway selected as in the applicability. -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.not (.existsRegion (.lit "highway") "h"
      (.and (selection "h") (approachingVehicle "h"))))

def rule : Rule :=
  { id := "NRS_484B_260"
    laws := ["NRS-484B-260"]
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
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_260
