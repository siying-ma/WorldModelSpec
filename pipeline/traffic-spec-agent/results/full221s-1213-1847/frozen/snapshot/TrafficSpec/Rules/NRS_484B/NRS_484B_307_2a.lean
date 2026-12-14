/-
  NRS_484B_307_2a — NRS-484B-307-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 2.
    S2 (condition): When the signal is circular green alone
    S3 (boilerplate): (a)
    S4 (subject): Vehicular traffic
    S5 (condition): facing the signal
    S6 (trigger): may proceed straight through or turn right or left
    S7 (condition): unless another device at the place prohibits either or both such turns
    S8 (subject): Such vehicular traffic, including vehicles turning right or left
    S9 (obligation): must yield the right-of-way
    S10 (condition): to other vehicles
    S11 (condition): and to pedestrians
    S12 (condition): lawfully within the intersection or an adjacent crosswalk
    S13 (condition): at the time the signal is exhibited

  Elements (span → atoms, derived):
    S2: atoms ['dev.traffic_signal'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.intersection'], derived []
    S6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    S8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S9: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    S10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S11: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    S12: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    S13: atoms ['dev.traffic_signal', 'rel.occupies'], derived []

  How each span is written.
    S4/S8: the class of `s` is both admitted aggregates (traffic, vehicle), membership only.
    S2: `greenAlone g` — head g (a `traffic_signal` device) shows `circular_green` and none of the
      other states of the enumeration (each tested as one disjunct of a single negated `or`).
    S5: `approach x g` — the carrier `c` s's footprint overlaps (`rel_occupies`), that enters x
      (`st_lane_enters c x`) and that g governs (`dev_governs g c`): first any lane (`existsRegion
      lane`); a carrier of another travel-region kind only where s overlaps no lane entering x.
    S6: `entered x g` — `since (rel_occupies s x) (enters_region s x ∧ approach x g)`: s is in x and
      has been since its latest entry, at which it was on such an approach under green alone.
    S10/S11: the other road user `o` (not `s`) is of the vehicle aggregate or the pedestrian one.
    S12/S13: `protectedIn o q g` — `since (rel_occupies o q) (rel_occupies o q ∧ rises (greenAlone g))`
      with q either x itself or a crosswalk recorded as marking the entrance (`st_entrance_of q c'`)
      of a travel-region carrier c' that enters x (`st_lane_enters c' x`). `rises` is false at the
      first observation, so a green that rose before the recording protects no one.
    S9: `yields o` — s at rest (`drv_motion_at_rest`, p.halt_speed_tolerance), or its longitudinal
      acceleration at or below −p.conflict_response_deceleration, or no approach within the horizon
      to below the clearance (`prim_closest_approach_within` ∧ `prim_closest_approach_distance` <
      clearance); the pedestrian pair of parameters where o is a pedestrian, the vehicle pair
      otherwise. The selection between the two pairs is written as two guarded disjuncts, since a
      primitive's parameter must be a constant term.
    Obligation: for every intersection x and head g for which the applicability's selection holds
      again (written whole), every protected o is yielded to.
    S7: a residue (the node's).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_2a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vG : Arg := .var "g"
def vC : Arg := .var "c"
def vL : Arg := .var "l"
def vO : Arg := .var "o"
def vQ : Arg := .var "q"
def vK : Arg := .var "k"

def aggTraffic : Arg := .lit "DEF-NRS-484A-285::traffic"
def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"
def aggPedestrian : Arg := .lit "DEF-NRS-484A-165::pedestrian"

def occ (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []
def entersX (c : Arg) : Formula := .atom "st_lane_enters" [c, vX] []
def shows (spelling : String) : Formula := .atom "dev_traffic_signal_shows" [vG, .lit spelling] []

def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

/-- The states of a head other than circular green. -/
def otherStates : List String :=
  [ "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

/-- S2: head g displays circular green and no other state. -/
def greenAlone : Formula :=
  .and (shows "circular_green") (.not (orAll (otherStates.map shows)))

/-- S5: s overlaps an approach carrier c of x that g governs: a lane entering x, or a carrier of
    another travel-region kind entering x where s overlaps no lane entering x; g shows green alone. -/
def approach : Formula :=
  .and
    (.or
      (.existsRegion (.lit "lane") "c"
        (.and (occ vS vC) (.and (entersX vC) (.atom "dev_governs" [vG, vC] []))))
      (.existsRegion (.lit "travel_region") "c"
        (.and (occ vS vC) (.and (entersX vC) (.and (.atom "dev_governs" [vG, vC] [])
          (.not (.existsRegion (.lit "lane") "l" (.and (occ vS vL) (entersX vL)))))))))
    greenAlone

/-- S6: s is within x and has been since its latest entry, at which it approached x under g's green alone. -/
def entered : Formula :=
  .since (occ vS vX) (.and (.derived "drv_position_enters_region" [vS, vX] []) approach)

/-- The applicability's selection of x and g (S2, S5, S6). -/
def selection : Formula := .or approach entered

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, aggTraffic] []) (.atom "ru_aggregate" [vS, aggVehicle] [])

/-- Applicability: S2 (condition): When the signal is circular green alone; S5 (condition): facing the signal; S6 (trigger): may proceed straight through or turn right or left; S7 (condition): unless another device at the place prohibits either or both such turns; S10 (condition): to other vehicles; S11 (condition): and to pedestrians; S12 (condition): lawfully within the intersection or an adjacent crosswalk; S13 (condition): at the time the signal is exhibited -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsDevice (.lit "traffic_signal") "g" selection)

/-- S13: o overlaps region r now and has at every observation since one at which it overlapped r
    and g's green alone rose. -/
def protectedIn (r : Arg) : Formula :=
  .since (occ vO r) (.and (occ vO r) (.rises greenAlone))

/-- S12: o is within x, or within a crosswalk marking the entrance of a carrier that enters x. -/
def isProtected : Formula :=
  .or (protectedIn vX)
    (.existsRegion (.lit "crosswalk") "q"
      (.and (.existsRegion (.lit "travel_region") "k"
              (.and (.atom "st_entrance_of" [vQ, vK] []) (entersX vK)))
            (protectedIn vQ)))

def isPedestrian : Formula := .atom "ru_aggregate" [vO, aggPedestrian] []

/-- The danger of a crash: the centres approach within the horizon to below the clearance. -/
def conflict (h c : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vO] [h])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [h]) .lt c)

/-- S9: s grants precedence to o. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
      (.not (.or
        (.and isPedestrian (conflict pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
        (.and (.not isPedestrian) (conflict pConflictHorizon pConflictClearance)))))

/-- Obligation: S9 (obligation): must yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x" (.forallDevice (.lit "traffic_signal") "g"
    (.implies selection
      (.forallUser "o"
        (.implies
          (.and (.not (.same vO vS))
            (.and (.or (.atom "ru_aggregate" [vO, aggVehicle] []) isPedestrian) isProtected))
          yields))))

def rule : Rule :=
  { id := "NRS_484B_307_2a"
    laws := ["NRS-484B-307-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["the device that may prohibit a turn qualifies the permission to proceed, not the duty to yield: a vehicle that turns where another device prohibits it owes the same yield, so the duty is the same whether or not the words hold"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_2a
