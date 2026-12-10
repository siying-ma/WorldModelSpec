/-
  NRS_484B_307_3a — NRS-484B-307-3a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 3.
    S2 (condition): Where the signal is circular green with a green turn arrow
    S3 (boilerplate): (a)
    S4 (subject): Vehicular traffic
    S5 (condition): facing the signal
    S6 (trigger): may proceed to make the movement indicated by the green turn arrow or such other movement as is permitted by the circular green signal
    S7 (subject): but the traffic
    S8 (obligation): must yield the right-of-way
    S9 (condition): to pedestrians
    S10 (condition): lawfully within an adjacent crosswalk
    S11 (condition): and to other traffic
    S12 (condition): lawfully using the intersection
    S13 (condition): at the time the signal is exhibited
    S14 (definitional): Drivers turning in the direction of the arrow when displayed with the circular green are thereby advised that so long as a turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal

  Elements (span → atoms, derived):
    S2: atoms ['dev.traffic_signal'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.intersection'], derived []
    S6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    S7: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S8: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    S9: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    S10: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    S11: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    S12: atoms ['rel.occupies', 'st.intersection'], derived []
    S13: atoms ['dev.traffic_signal', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_3a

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

/-
  How each span is written.
    S4/S7: the subject's class is membership of both admitted aggregates, traffic and vehicle.
    S2: `display g` — g shows circular_green, and a green_arrow of left, right or u_turn, and none of
        the yellow, red, flashing or dark indications (all arrow directions of each excluded).
    S5: `approach x g` — some travel region c that s occupies, that enters x (st_lane_enters) and that
        g governs, c being a lane (a lane equal to c) or, where s occupies no lane entering x, a
        carrier of another kind. The lanes are taken first, as the record's applicability states.
    S6: the movement made under the signal: s has occupied x at every observation since its entry
        into x (drv.position.enters_region), at which entry the S2/S5 selection held (`since`).
    S9/S10: a pedestrian o whose footprint overlaps a crosswalk recorded as marking the entrance
        (st_entrance_of) of a travel region that enters x.
    S11/S12: a road user o of traffic whose footprint overlaps x.
    S13: o has overlapped that region at every observation since one at which it overlapped it and
        g's display rose (`since (occ) (occ ∧ rises display)`).
    S8: s at rest, or decelerating at or beyond p.conflict_response_deceleration, or s and o not
        approaching within the horizon to a centre distance below the clearance; the pedestrian
        horizon/clearance where o is a pedestrian, the vehicle ones otherwise.
  The obligation binds x and g again with the applicability's whole selection (rule 3c); the carrier
  c only selects (the duty owed through it is the same for each c), so each (x, g) is bound for every
  carrier through which it is selected. No reading beyond the record's was chosen.
-/

def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []
def entersInt (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def governs (g c : String) : Formula := .atom "dev_governs" [.var g, .var c] []
def shows (g ind : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit ind] []
def agg (who id : String) : Formula := .atom "ru_aggregate" [.var who, .lit id] []

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def arrowDirs : List String := ["left", "right", "straight", "u_turn"]

/-- S2: circular green with a green turn arrow, and no yellow, red, flashing or dark state. -/
def display (g : String) : Formula :=
  .and (shows g "circular_green")
    (.and (anyOf [shows g "green_arrow(left)", shows g "green_arrow(right)", shows g "green_arrow(u_turn)"])
      (.not (anyOf
        ([shows g "circular_yellow", shows g "circular_red", shows g "flashing_red", shows g "flashing_yellow",
          shows g "dark"]
         ++ arrowDirs.map (fun d => shows g s!"yellow_arrow({d})")
         ++ arrowDirs.map (fun d => shows g s!"red_arrow({d})")
         ++ arrowDirs.map (fun d => shows g s!"flashing_yellow_arrow({d})")))))

/-- S5: s overlaps an approach carrier of x that g governs (lanes first). -/
def approach (x g sfx : String) : Formula :=
  let c := s!"c{sfx}"; let l := s!"l{sfx}"; let n := s!"n{sfx}"
  .existsRegion (.lit "travel_region") c
    (.and (occ "s" c)
      (.and (entersInt c x)
        (.and (governs g c)
          (.or (.existsRegion (.lit "lane") l (.same (.var l) (.var c)))
               (.not (.existsRegion (.lit "lane") n (.and (occ "s" n) (entersInt n x))))))))

/-- S2 with S5: facing g, which displays the combination. -/
def selected (x g sfx : String) : Formula := .and (approach x g sfx) (display g)

/-- S2/S5 now, or (S6) within x since an entry made while selected. -/
def engaged (x g : String) : Formula :=
  .or (selected x g "A")
    (.since (occ "s" x)
      (.and (.derived "drv_position_enters_region" [.var "s", .var x] []) (selected x g "B")))

/-- S9/S10 with S13: a pedestrian in a crosswalk marking an entrance into x since the display rose. -/
def pedestrianInCrosswalk (o x g : String) : Formula :=
  .and (agg o "DEF-NRS-484A-165::pedestrian")
    (.existsRegion (.lit "crosswalk") "w"
      (.and (.existsRegion (.lit "travel_region") "a"
              (.and (.atom "st_entrance_of" [.var "w", .var "a"] []) (entersInt "a" x)))
        (.since (occ o "w") (.and (occ o "w") (.rises (display g))))))

/-- S11/S12 with S13: other traffic within x since the display rose. -/
def trafficInIntersection (o x g : String) : Formula :=
  .and (agg o "DEF-NRS-484A-285::traffic")
    (.since (occ o x) (.and (occ o x) (.rises (display g))))

/-- The danger of a crash: the centres approach within the horizon to below the clearance. -/
def conflict (o : String) (h c : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var o] [h])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var o] [h]) .lt c)

/-- S8: precedence granted to o. -/
def yields (o : String) : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
      (.and
        (.implies (agg o "DEF-NRS-484A-165::pedestrian")
          (.not (conflict o pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance)))
        (.implies (.not (agg o "DEF-NRS-484A-165::pedestrian"))
          (.not (conflict o pConflictHorizon pConflictClearance)))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (agg "s" "DEF-NRS-484A-285::traffic") (agg "s" "DEF-NRS-484A-320::vehicle")

/-- Applicability: S2 (condition): Where the signal is circular green with a green turn arrow; S5 (condition): facing the signal; S6 (trigger): may proceed to make the movement indicated by the green turn arrow or such other movement as is permitted by the circular green signal; S9 (condition): to pedestrians; S10 (condition): lawfully within an adjacent crosswalk; S11 (condition): and to other traffic; S12 (condition): lawfully using the intersection; S13 (condition): at the time the signal is exhibited -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsDevice (.lit "traffic_signal") "g" (engaged "x" "g"))

/-- Obligation: S8 (obligation): must yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallDevice (.lit "traffic_signal") "g"
      (.implies (engaged "x" "g")
        (.forallUser "o"
          (.implies
            (.and (.not (.same (.var "o") vS))
              (.or (pedestrianInCrosswalk "o" "x" "g") (trafficInIntersection "o" "x" "g")))
            (yields "o")))))

def rule : Rule :=
  { id := "NRS_484B_307_3a"
    laws := ["NRS-484B-307-3a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["an advisory to drivers of what opposing traffic faces while the arrow is shown; it requires, permits or conditions nothing of the subject"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_3a
