/-
  LVMC_11_43_010_B_o1 — LVMC-11-43-010-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): The following regulations pertain to the operation of
    b2 (subject): vehicles
    b3 (condition): within a roundabout
    b4 (subject): (B) The operator of a vehicle
    b5 (trigger): entering a roundabout
    b6 (obligation): shall yield
    b7 (standard): the right-of-way
    b8 (condition): to vehicles already in the roundabout
    b9 (sibling): and wait for a gap in traffic before entering

  Elements (span → atoms, derived):
    b2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b3: atoms ['rel.occupies', 'st.roundabout'], derived []
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b5: atoms ['rel.occupies', 'st.roundabout'], derived ['drv.position.enters_region']
    b6: atoms [], derived ['drv.position.enters_region']
    b8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.roundabout'], derived ['drv.position.enters_region']

  How each is written:
    b2/b4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    b3/b5: some region `r` of kind `roundabout` (st.roundabout, the quantifier's kind) that `s`
      occupies (rel_occupies s r, the lead-in "within") and enters here
      (drv_position_enters_region s r).
    b6/b8/b7 (obligation): the same selection of `r` is written again (rule 3c), for every such
      region; for every road user `v` other than `s` (`.not (.same s v)`), of the aggregate
      DEF-NRS-484A-320::vehicle, occupying `r` and not itself entering `r` here, it is not the case
      that prim_closest_approach_within(s, v; p.yield_critical_gap) and
      prim_closest_approach_distance(s, v; p.yield_critical_gap) < p.conflict_clearance.
    No choice beyond the record's: the record states the quantifier over v ("every road user v")
    and the conjunction of the two primitives.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_43_010_B_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The roundabout region and the other road user, quantified. -/
def vR : Arg := .var "r"
def vV : Arg := .var "v"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAggregate] []

/-- `s` within the roundabout `r` and entering it at this observation (b3, b5). -/
def entersRoundabout : Formula :=
  .and (.atom "rel_occupies" [vS, vR] [])
       (.derived "drv_position_enters_region" [vS, vR] [])

/-- Applicability: b3 (condition): within a roundabout; b5 (trigger): entering a roundabout -/
def applicability : Formula :=
  .existsRegion (.lit "roundabout") "r" entersRoundabout

/-- b8: `v`, another vehicle, already in `r`: occupying it and not itself entering it here. -/
def alreadyIn : Formula :=
  .and (.not (.same vS vV))
    (.and (.atom "ru_aggregate" [vV, vehicleAggregate] [])
      (.and (.atom "rel_occupies" [vV, vR] [])
            (.not (.derived "drv_position_enters_region" [vV, vR] []))))

/-- b7: `v` in conflict with `s`: centres come closest within the critical gap, at a centre
    distance below the conflict clearance. -/
def inConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vV] [pYieldCriticalGap])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vV] [pYieldCriticalGap])
             .lt pConflictClearance)

/-- Obligation: b6 (obligation): shall yield; b7 (standard): the right-of-way; b8 (condition):
    to vehicles already in the roundabout -/
def obligation : Formula :=
  .forallRegion (.lit "roundabout") "r"
    (.implies entersRoundabout
      (.forallUser "v" (.implies alreadyIn (.not inConflict))))

def rule : Rule :=
  { id := "LVMC_11_43_010_B_o1"
    laws := ["LVMC-11-43-010-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence owed to a vehicle 'approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance"]
          convention := "Gap acceptance at a yield-controlled entry with the traffic-conflict technique: a vehicle already in the roundabout whose centre, under constant velocities, comes closest to the entering vehicle's centre within the critical headway (p.yield_critical_gap) and at a centre distance below the conflict clearance (p.conflict_clearance) is one whose direction, speed and proximity give rise to the danger of a crash; direction and speed enter through the velocities, proximity through the positions."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_43_010_B_o1
