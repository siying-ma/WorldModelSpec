/-
  LVMC_11_43_010_B_o2 — LVMC-11-43-010-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): The following regulations pertain to the operation of
    b2 (subject): vehicles
    b3 (condition): within a roundabout
    b4 (subject): (B) The operator of a vehicle
    b5 (trigger): entering a roundabout
    b6 (sibling): shall yield the right-of-way to vehicles already in the roundabout
    b7 (obligation): and wait
    b8 (standard): for a gap
    b9 (condition): in traffic
    b10 (condition): before entering

  Elements (span → atoms, derived):
    b2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b3: atoms ['rel.occupies', 'st.roundabout'], derived []
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b5: atoms ['rel.occupies', 'st.roundabout'], derived ['drv.position.enters_region']
    b7: atoms [], derived ['drv.position.enters_region']
    b9: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    b10: atoms ['rel.occupies'], derived ['drv.position.enters_region']

  How each is written:
    b2, b4: the class of s, ru_aggregate(s, "DEF-NRS-484A-320::vehicle").
    b3, b5, b10: the applicability, some region r of kind roundabout that s enters at the
      observation, drv_position_enters_region(s, r) (the concept reads rel.occupies; the region
      quantifier over kind `roundabout` carries st.roundabout). The duty is judged at that
      observation of entry ("before entering" fixes the moment the gap is judged).
    b7, b8, b9: the obligation, at the entry: for every road user t of the scene other than s
      (`same` excludes the subject) of the aggregate DEF-NRS-484A-285::traffic, not
      [prim_closest_approach_within(s, t; p.yield_critical_gap) and
       prim_closest_approach_distance(s, t; p.yield_critical_gap) < p.conflict_clearance].
      Where t does not approach within the horizon the distance is undefined, but the false
      first conjunct decides the conflict false.
  No choice beyond the record's: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_43_010_B_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (b2, b4): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The entry into a roundabout region `r` (b3, b5, b10): drv.position.enters_region(s, r), its
    occupancy (rel.occupies) read by the concept. -/
def entersRoundabout : Formula :=
  .existsRegion (.lit "roundabout") "r" (.derived "drv_position_enters_region" [vS, .var "r"] [])

/-- Applicability: b3 (condition): within a roundabout; b5 (trigger): entering a roundabout;
    b10 (condition): before entering — the observation of entry into a roundabout region. -/
def applicability : Formula := entersRoundabout

/-- A road user `t` of the traffic (b9) is in conflict with `s` (b8): under constant velocities
    their centres come closest within p.yield_critical_gap at a centre distance below
    p.conflict_clearance. -/
def conflict (t : Arg) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, t] [pYieldCriticalGap])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, t] [pYieldCriticalGap]) .lt
             pConflictClearance)

/-- Obligation: b7 (obligation): and wait; b8 (standard): for a gap; b9 (condition): in traffic —
    at the entry, no road user of the traffic other than `s` is in conflict with it. -/
def obligation : Formula :=
  .forallUser "t"
    (.implies
      (.and (.not (.same (.var "t") vS))
            (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] []))
      (.not (conflict (.var "t"))))

def rule : Rule :=
  { id := "LVMC_11_43_010_B_o2"
    laws := ["LVMC-11-43-010-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "a gap: an interval in the traffic long enough for the vehicle to enter without the danger of a crash"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance"]
          convention := "Gap acceptance with the traffic-conflict technique: the gap is open where no road user of the traffic, under constant velocities, comes closest to the entering vehicle within the critical headway (p.yield_critical_gap) at a centre distance below the conflict clearance (p.conflict_clearance); a smaller time to that approach is no gap."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_43_010_B_o2
