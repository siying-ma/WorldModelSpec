/-
  LVMC_11_12_070_B — LVMC-11-12-070-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): (B)
    s1 (condition): Said driver having so yielded
    s2 (condition): may proceed
    s3 (boilerplate): and
    s4 (subject): the drivers of all other vehicles
    s5 (trigger): approaching the intersection on the through highway
    s6 (obligation): shall yield right-of-way
    s7 (condition): to the vehicle about to enter or cross the through highway

  Elements (span → atoms, derived):
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway'], derived ['drv.position.enters_region', 'drv.road.priority_way_at']
    s6: atoms [], derived ['drv.position.enters_region']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']

  Compositions (span → node, as, map):
    s1: LVMC_11_12_070_A_o2 as compliance map {'s': 'v'}

  How each span is written:
    s4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s5: `approach x` — some intersection x (quantifier kind `intersection`), travel region c
        (kind `travel_region`) and highway h (kind `highway`) with: s enters x here
        (drv_position_enters_region s x); s occupies x since s occupied c (`since`); c enters x
        (st_lane_enters c x); c lies on h (st_on_way c h); h is the priority way at x
        (drv_road_priority_way_at x h).
        c is a travel region that is no intersection (`¬ st_intersection c`): c is the carrier
        "whose entrance end is the intersection x" (st.lane_enters: "the carrier is an approach to
        that intersection"; a carrier is a lane, roadway, shoulder or bicycle lane or path), and the
        source never records that relation on an intersection (the adapter refuses it), so for an
        intersection c `st_lane_enters c x` is never decided; since s occupies x at its own entry,
        c = x would otherwise leave every entry into a priority intersection unknown. This removes
        no region the relation could hold of (cf. drv.road.priority_way_at's approach: "a travel
        region other than an intersection that enters x").
    s6/s7/s1: the obligation re-selects x by the whole of the applicability's selection
        (`approach x`, every such x) and requires that no road user v other than s, of the vehicle
        aggregate, occupies x here having occupied it continuously since an observation at which v
        entered x (drv_position_enters_region v x) and LVMC_11_12_070_A_o2, with its `s` mapped to
        v, both applied (`ruleApplies`) and was complied with (`rule`). "Both applied and complied
        with at that observation" is written `.atLast .time 0 v (ruleApplies) (rule)`: a window of
        no length holds the judged observation alone (Time.backWindows: covered and adequate), so
        it is the composed rule's compliance there where it applies there, false where it does not
        apply, unknown where that is unknown — the form the gate admits for a compliance
        composition read only where the composed rule is engaged.
    s2: residue (the plan's).
  No choice beyond the record's: no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- A window of no length: `atLast` over it reads its body at the judged observation alone, where its
    `when` holds there (false where it does not). -/
def zeroSeconds : Term := .lit Q.zero .second

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

def occ (who region : String) : Formula := .atom "rel_occupies" [.var who, .var region] []

def enters (who region : String) : Formula :=
  .derived "drv_position_enters_region" [.var who, .var region] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAggregate] []

/-- s5: s, approaching the intersection x on the through highway, enters x here from a travel
    region c it occupied up to the entry, where c enters x and lies on a highway h that is the
    priority way at x. `x` is bound by the caller. -/
def approach : Formula :=
  .and (enters "s" "x")
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "highway") "h"
        (.and (.not (.atom "st_intersection" [.var "c"] []))
         (.and (.since (occ "s" "x") (occ "s" "c"))
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and (.atom "st_on_way" [.var "c", .var "h"] [])
              (.derived "drv_road_priority_way_at" [.var "x", .var "h"] [])))))))

/-- Applicability: s5 (trigger): approaching the intersection on the through highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" approach

/-- s7 + s1: v, another vehicle, occupies x here, having occupied it continuously since an
    observation at which it entered x having complied with LVMC_11_12_070_A_o2. -/
def precedenceVehicle : Formula :=
  .and (.not (.same (.var "v") vS))
    (.and (.atom "ru_aggregate" [.var "v", .lit vehicleAggregate] [])
      (.and (occ "v" "x")
        (.since (occ "v" "x")
          (.and (enters "v" "x")
            (.atLast .time zeroSeconds "v"
              (.ruleApplies "LVMC_11_12_070_A_o2" [("s", "v")])
              (.rule "LVMC_11_12_070_A_o2" [("s", "v")]))))))

/-- Obligation: s6 (obligation): shall yield right-of-way — at every intersection x selected as the
    applicability selects it, no vehicle owed precedence is in x. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies approach (.not (.existsUser "v" precedenceVehicle)))

def rule : Rule :=
  { id := "LVMC_11_12_070_B"
    laws := ["LVMC-11-12-070-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["\"may proceed\" grants the yielding driver permission to go on; it imposes nothing on the through-highway driver this node judges, and its duty is the same whether or not the words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_12_070_B
