/-
  NRS_484B_307_5a_o2 — NRS-484B-307-5a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 5.
    S2 (condition): Where the signal is a green straight-through arrow alone
    S3 (boilerplate): (a)
    S4 (subject): Vehicular traffic
    S5 (condition): facing the signal
    S6 (trigger): may proceed straight through
    S7 (sibling): but must not turn right or left
    S8 (subject): Such vehicular traffic
    S9 (obligation): must yield the right-of-way
    S10 (condition): to other vehicles
    S11 (condition): and to pedestrians
    S12 (condition): lawfully within the intersection or an adjacent crosswalk
    S13 (condition): at the time the signal is exhibited

  Elements (span → atoms, derived):
    S2: atoms ['dev.traffic_signal'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.travel_region'], derived []
    S6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    S8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S9: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    S10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S11: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    S12: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    S13: atoms ['dev.traffic_signal', 'rel.occupies'], derived []

  How each span is written:
    S4/S8  `clsS`: s is of DEF-NRS-484A-285::traffic and of DEF-NRS-484A-320::vehicle (ru_aggregate).
    S2     `arrowAlone`: the head g (a `traffic_signal` device) shows green_arrow(straight) and shows
           none of the other indications the enumeration spells (one disjunction over the
           enumeration, negated): "alone" is the head displaying that state and no other.
    S5     `facing`: s overlaps (rel_occupies) an approach carrier c of x (st_lane_enters c x) that g
           governs (dev_governs g c), lanes first: a `lane` c, or a `travel_region` c where s overlaps
           no lane entering x — the guard the st.lane_enters contract prescribes.
    S6     `engagedVia` branch (B): s overlaps x and has at every observation since its entry into x
           (drv_position_enters_region) at which it was facing g through such a carrier while the
           arrow showed alone (`since`).
    S10/S11 o is of DEF-NRS-484A-320::vehicle or of DEF-NRS-484A-165::pedestrian, o not s (`same`).
    S12/S13 `protectedIn q`: o overlaps q now and at every observation since one at which it
           overlapped q and the arrow alone rose (`since`, `rises`); q is x itself, or a crosswalk
           recorded as marking the entrance (st_entrance_of) of a travel-region carrier that enters x.
    S9     `yields`: s at rest (drv_motion_at_rest, p.halt_speed_tolerance), or decelerating at or
           beyond p.conflict_response_deceleration (kin_accel_longitudinal), or no approach of the
           centres within the horizon to below the clearance (prim_closest_approach_within and
           prim_closest_approach_distance), with the pedestrian horizon/clearance where o is a
           pedestrian and the vehicle ones otherwise (two implications, since a primitive's horizon
           must be a constant term).
    Obligation: for every intersection x and traffic signal head g through which the rule is
    engaged (the applicability's selection written again whole), for every such o, `yields`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_5a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vO : Arg := .var "o"
def vX : Arg := .var "x"
def vG : Arg := .var "g"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of an admitted aggregate. -/
def inAggregate (who : Arg) (agg : String) : Formula := .atom "ru_aggregate" [who, .lit agg] []
def isTraffic (who : Arg) : Formula := inAggregate who "DEF-NRS-484A-285::traffic"
def isVehicle (who : Arg) : Formula := inAggregate who "DEF-NRS-484A-320::vehicle"
def isPedestrian (who : Arg) : Formula := inAggregate who "DEF-NRS-484A-165::pedestrian"

def occupies (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []
def entersX (c : Arg) : Formula := .atom "st_lane_enters" [c, vX] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (isTraffic vS) (isVehicle vS)

/-- g shows the indication. -/
def shows (ind : String) : Formula := .atom "dev_traffic_signal_shows" [vG, .lit ind] []

/-- Every indication a head may show other than the green straight-through arrow. -/
def otherIndications : List String :=
  [ "circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark",
    "unknown",
    "green_arrow(left)", "green_arrow(right)", "green_arrow(u_turn)",
    "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)",
    "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)",
    "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)",
    "flashing_yellow_arrow(straight)", "flashing_yellow_arrow(u_turn)" ]

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- S2: g displays green_arrow(straight) and no other state. -/
def arrowAlone : Formula :=
  .and (shows "green_arrow(straight)") (.not (anyOf (otherIndications.map shows)))

/-- S5: s overlaps carrier `c`, an approach to x, that g governs. -/
def approachVia (c : Arg) : Formula :=
  .and (occupies vS c) (.and (entersX c) (.atom "dev_governs" [vG, c] []))

/-- S5: s faces g through an approach carrier of x, lanes first. -/
def facing : Formula :=
  .or
    (.existsRegion (.lit "lane") "c" (approachVia (.var "c")))
    (.existsRegion (.lit "travel_region") "c2"
      (.and (approachVia (.var "c2"))
        (.not (.existsRegion (.lit "lane") "l" (.and (occupies vS (.var "l")) (entersX (.var "l")))))))

/-- Engaged through intersection x and head g: (A) facing g with the arrow alone, or (B) within x
    at every observation since it entered x facing g with the arrow alone. -/
def engagedVia : Formula :=
  .or
    (.and facing arrowAlone)
    (.and (occupies vS vX)
      (.since (occupies vS vX)
        (.and (.derived "drv_position_enters_region" [vS, vX] []) (.and facing arrowAlone))))

/-- Applicability: S2, S5, S6 — some intersection x and traffic signal head g engage the rule. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsDevice (.lit "traffic_signal") "g" engagedVia)

/-- S12/S13: o overlaps q now and at every observation since one at which it overlapped q and the
    arrow alone rose. -/
def protectedIn (q : Arg) : Formula :=
  .since (occupies vO q) (.and (occupies vO q) (.rises arrowAlone))

/-- S12: o lawfully within x, or within a crosswalk marking the entrance of a carrier entering x. -/
def protectedUser : Formula :=
  .or (protectedIn vX)
    (.existsRegion (.lit "crosswalk") "q"
      (.and
        (.existsRegion (.lit "travel_region") "e"
          (.and (.atom "st_entrance_of" [.var "q", .var "e"] []) (entersX (.var "e"))))
        (protectedIn (.var "q"))))

/-- s and o approach within horizon `h` to a centre distance below clearance `c`. -/
def conflict (h c : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vO] [h])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [h]) .lt c)

/-- S9: s yields to o. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
      (.and
        (.implies (isPedestrian vO)
          (.not (conflict pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance)))
        (.implies (.not (isPedestrian vO))
          (.not (conflict pConflictHorizon pConflictClearance)))))

/-- Obligation: S9 (obligation): must yield the right-of-way — through each x and g that engage the
    rule, to every other vehicle or pedestrian lawfully within x or an adjacent crosswalk. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallDevice (.lit "traffic_signal") "g"
      (.implies engagedVia
        (.forallUser "o"
          (.implies
            (.and (.not (.same vO vS))
              (.and (.or (isVehicle vO) (isPedestrian vO)) protectedUser))
            yields))))

def rule : Rule :=
  { id := "NRS_484B_307_5a_o2"
    laws := ["NRS-484B-307-5a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_5a_o2
