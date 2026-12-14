/-
  NRS_484B_557_o2 — NRS-484B-557

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads
    r2 (condition): and erect official traffic-control devices at such crossings directing a stop
    r3 (condition): When such stop signs are erected
    r4 (subject): the driver of any vehicle
    r5 (sibling): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing
    r6 (condition): and afterward
    r7 (obligation): may proceed only upon
    r8 (standard): exercising due care

  Elements (span → atoms, derived):
    r1: atoms ['st.railway_crossing', 'st.on_way', 'st.highway'], derived []
    r2: atoms ['dev.stop_sign'], derived []
    r3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.on_way', 'st.highway'], derived []
    r4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    r6: atoms ['rel.occupies', 'st.railway_crossing', 'st.region_geometry'], derived ['drv.motion.at_rest']
    r7: atoms [], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    r5: 50 ft — 50 feet
    r5: 15 ft — 15 feet

  How each is written:
    r1: a region `c` of kind railway_crossing with st_railway_crossing_kind = railroad; a highway `h`
        (existsRegion highway) on which `c` lies (st_on_way c h). Dangerous designation is read through
        the presence of the crossing and its stop sign (the record's observable reading).
    r2/r3: a device `d` of kind stop_sign (existsDevice) governing (dev_governs) a travel region `r`
        (existsRegion travel_region, covering every kind that refines it) that `s` occupies
        (rel_occupies), `r` lying on the same highway `h` (st_on_way r h).
    r4: ru_aggregate s "DEF-NRS-484A-320::vehicle".
    r5/r6: the halt is drv_motion_at_rest of `s` with p.halt_speed_tolerance, at an observation at
        which st_region_geometry_distance s c lies in [15 ft, 50 ft] (Units.feet) and r2/r3 hold;
        'afterward' is `since`: from that halt (the halt observation, the present one included) to now
        the body of `s` has been within 50 ft of `c` or on it, written distance ≤ 50 ft alone: the
        distance is zero where the footprint overlaps `c` (st.region_geometry's contract), and an
        occupancy is observed only where the footprint, hence the distance, is defined, so a separate
        `rel_occupies s c` disjunct never decides (the gate found it vacuous). Equivalent, not narrower.
    r7/r8: obligation `at_rest s ∨ ¬ conflict`, conflict = some road user `o` other than `s` (any
        class, a rail vehicle included) with prim_closest_approach_within s o p.conflict_horizon and
        prim_closest_approach_distance s o p.conflict_horizon < p.conflict_clearance.
    Case conflict_after_stop (requires halt): shown = at_rest s, when = conflict.
    Purpose device_instruction.

  No choice beyond the record's words was made: no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_557_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals (r5): 15 feet and 50 feet. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- drv.motion.at_rest of `s`, with the halt speed tolerance. -/
def atRestS : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- st.region_geometry: the ground distance from the body of `s` to the crossing `c`. -/
def distToCrossing : Term := .measure "st_region_geometry_distance" [vS, .var "c"]

/-- r2/r3 with r1's highway: a stop sign governs a travel region `s` occupies, that region lying on
    a highway on which the crossing `c` lies. -/
def underStopSign : Formula :=
  .existsDevice (.lit "stop_sign") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.existsRegion (.lit "highway") "h"
            (.and (.atom "st_on_way" [.var "r", .var "h"] [])
                  (.atom "st_on_way" [.var "c", .var "h"] []))))))

/-- r5 as r6 carries it: the halt — `s` at rest with its body at least 15 ft and at most 50 ft from
    the crossing, under the stop sign. -/
def haltAtCrossing : Formula :=
  .and atRestS
    (.and (.cmp distToCrossing .ge fifteenFeet)
      (.and (.cmp distToCrossing .le fiftyFeet) underStopSign))

/-- r6 'afterward': since the halt, the body of `s` within 50 ft of the crossing or on it. The
    ground distance is zero where the footprint overlaps the crossing (st.region_geometry), and an
    occupancy is observed only where the footprint is defined, so 'on it' is within 'within 50 ft'. -/
def nearCrossing : Formula := .cmp distToCrossing .le fiftyFeet

/-- Applicability: r1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads; r2 (condition): and erect official traffic-control devices at such crossings directing a stop; r3 (condition): When such stop signs are erected; r6 (condition): and afterward -/
def applicability : Formula :=
  .existsRegion (.lit "railway_crossing") "c"
    (.and (.atom "st_railway_crossing_kind" [.var "c", .lit "railroad"] [])
      (.since nearCrossing haltAtCrossing))

/-- r8 (surrogate): some other road user, of whatever class, approaches `s` within the conflict
    horizon to a closest-approach centre distance below the conflict clearance. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
          .lt pConflictClearance)))

/-- Obligation: r7 (obligation): may proceed only upon; r8 (standard): exercising due care -/
def obligation : Formula := .or atRestS (.not conflict)

def rule : Rule :=
  { id := "NRS_484B_557_o2"
    laws := ["NRS-484B-557"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "conflict_after_stop"
          kind := .requires .halt
          shown := atRestS
          when := conflict } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "exercising due care"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: an approach of two road users to the conflict clearance within the time-to-collision horizon is a serious conflict; proceeding while such a conflict exists with any road user, a train on the track included, is not proceeding with due care"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_557_o2
