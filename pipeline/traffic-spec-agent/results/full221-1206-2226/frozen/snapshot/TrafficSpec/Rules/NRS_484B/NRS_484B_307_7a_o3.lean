/-
  NRS_484B_307_7a_o3 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:
    f2 (subject): (a) Vehicular traffic
    f3 (condition): facing the signal
    f4 (sibling): is permitted to cautiously enter the intersection only to make the movement indicated by the arrow signal, or other such movement as is permitted by other signal indications displayed at the same time.
    f5 (subject): Such vehicular traffic
    f6 (sibling): must yield the right-of-way to pedestrians lawfully within the intersection or an adjacent crosswalk
    f7 (obligation): and yield the right-of-way
    f8 (condition): to other traffic
    f9 (condition): lawfully
    f10 (condition): within the intersection.

  Elements (span → atoms, derived):
    f1: atoms ['dev.traffic_signal'], derived []
    f2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    f5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f7: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    f8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    f10: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    f2/f5: `ru_aggregate s DEF-NRS-484A-285::traffic` and `ru_aggregate s DEF-NRS-484A-320::vehicle`,
      conjoined, as the subject's class.
    f1: some traffic-signal head h (`existsDevice traffic_signal`) shows
      flashing_yellow_arrow(left), (right) or (u_turn) (`dev_traffic_signal_shows`), whatever else it
      shows ("alone or in combination").
    f3: h governs a travel region c (`existsRegion travel_region`, `dev_governs h c`) whose entrance
      end is an intersection x (`existsRegion intersection`, `st_lane_enters c x`), and the subject
      occupies c (`rel_occupies s c`) or occupies x having last entered it from c
      (`since (rel_occupies s x) (rel_occupies s c)`).
    f8/f10/f9: for every road user o of the scene that is not the subject (`same` negated), is of
      DEF-NRS-484A-285::traffic, occupies the same x (`rel_occupies o x`) and complies with the rules
      of purpose device_instruction (`lawful (purpose deviceInstruction) o`).
    f7: where o approaches s within p.conflict_horizon (`prim_closest_approach_within s o`) to a
      closest-approach centre distance below p.conflict_clearance
      (`prim_closest_approach_distance s o`), s is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance)
      or its longitudinal acceleration is at most minus p.conflict_response_deceleration.
    The obligation restates the applicability's whole selection of h, c and x (rule 3c) before
    quantifying over o, so the x o must occupy is the intersection the subject's governed carrier
    enters, at every such selection.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the head, the intersection, the carrier, the other road user. -/
def vH : Arg := .var "h"
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vO : Arg := .var "o"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

def occ (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit aggTraffic] [])
       (.atom "ru_aggregate" [vS, .lit aggVehicle] [])

/-- f1: head h displays a flashing yellow turn arrow, alone or with other states. -/
def showsFya : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vH, .lit "flashing_yellow_arrow(left)"] [])
    (.or (.atom "dev_traffic_signal_shows" [vH, .lit "flashing_yellow_arrow(right)"] [])
         (.atom "dev_traffic_signal_shows" [vH, .lit "flashing_yellow_arrow(u_turn)"] []))

/-- f3: h governs carrier c, c enters intersection x, and the subject occupies c or occupies x having
    last entered it from c. -/
def facing : Formula :=
  .and (.atom "dev_governs" [vH, vC] [])
    (.and (.atom "st_lane_enters" [vC, vX] [])
      (.or (occ vS vC) (.since (occ vS vX) (occ vS vC))))

/-- The whole selection of h, x and c (f1 and f3). -/
def selection : Formula := .and facing showsFya

/-- Applicability: f1 (trigger) and f3 (condition). -/
def applicability : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c" selection))

/-- f8, f9, f10 and the conflict of f7: o is other traffic lawfully within x on a conflicting
    closest approach to the subject. -/
def conflicting : Formula :=
  .and (.not (.same vO vS))
    (.and (.atom "ru_aggregate" [vO, .lit aggTraffic] [])
      (.and (occ vO vX)
        (.and (.lawful (.purpose .deviceInstruction) "o")
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- f7: precedence granted — at rest or decelerating. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: f7 (obligation): and yield the right-of-way -/
def obligation : Formula :=
  .forallDevice (.lit "traffic_signal") "h"
    (.forallRegion (.lit "intersection") "x"
      (.forallRegion (.lit "travel_region") "c"
        (.implies selection
          (.forallUser "o" (.implies conflicting yields)))))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o3"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_7a_o3
