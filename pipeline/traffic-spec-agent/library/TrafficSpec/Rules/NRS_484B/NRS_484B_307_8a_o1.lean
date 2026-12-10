/-
  NRS_484B_307_8a_o1 — NRS-484B-307-8a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (trigger): 8. Where the signal is a steady red signal alone
    d2 (subject): (a) Vehicular traffic
    d3 (condition): facing the signal
    d4 (obligation): must stop
    d5 (condition): before entering the crosswalk on the nearest side of the intersection
    d6 (condition): where the sign or pavement marking indicates where the stop must be made
    d7 (condition): or in the absence of any such crosswalk, sign or marking, then before entering the intersection
    d8 (sibling): and, except as otherwise provided in paragraphs (c) and (d) [(c) is appended below, NRS-484B-307-8d], must remain stopped or standing until the green signal is shown
    d9 (sibling): (c) After complying with the requirement to stop, vehicular traffic facing such a signal and situated on the extreme right of the highway may proceed into the intersection for a right turn only when the intersecting highway is two-directional or one-way to the right, or vehicular traffic facing such a signal and situated on the extreme left of a one-way highway may proceed into the intersection for a left turn only when the intersecting highway is one-way to the left, but must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection

  Elements (span → atoms, derived):
    d1: atoms ['dev.traffic_signal'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d3: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    d4: atoms ['drv.motion.at_rest'], derived []
    d5: atoms ['drv.position.enters_region', 'prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_direction', 'st.region_geometry', 'st.intersection'], derived []
    d6: atoms ['st.stop_line', 'st.entrance_of', 'prim.region_offset_along', 'st.region_geometry'], derived []
    d7: atoms ['drv.position.enters_region', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'prim.region_offset_along', 'st.region_geometry'], derived []

  How each span is written.
    d2: `ru_aggregate s traffic ∧ ru_aggregate s vehicle` — traffic narrowed to vehicles.
    d3: the carrier c is a `travel_region` s occupies (`rel_occupies`) that enters an intersection x
        (`st_lane_enters c x`), under the guard the record states: c is a lane s occupies
        (`existsRegion lane`, `same`), or no lane s occupies enters x. "Facing" is the governance
        of c by a head (`dev_governs`).
    d1: steady red alone governing c: some `traffic_signal` head governing c shows `circular_red`,
        and no head governing c shows any other state of the enumeration (every spelling other
        than `circular_red`, arrows in each direction, `dark` and `unknown` included, as the
        record says "any other state").
    d5–d7: the place P: the stop line `st_entrance_of` records as marking c (d6; `st.stop_line` is
        by its contract the place a pavement line or a sign indicates); where every stop line's
        entrances are observed and none marks c, the crosswalk marking c (d5); where neither,
        x (d7). The event is `drv_position_enters_region s P` at the judged observation, with s
        still occupying c there.
    d4: the act: `drv_motion_at_rest s p.halt_speed_tolerance`, s on c, its footprint off P,
        P ahead along c's designated direction (`prim_region_offset_along s P c > 0`) and the
        body-to-P distance (`st_region_geometry_distance s P`) at most p.stop_point_tolerance.
        The search: `since (enters P) (since Φ Act)`, Φ = s off P and not at the approach start
        (s on c, off P, P ahead, farther than p.stop_point_tolerance). The inner `since` fails at
        the event (s is on P), so the outer one reads it at the observation before the entry:
        the act found with no approach start and no overlap of P after it, so an earlier
        occurrence of the event ends the search. `since` reads the recording only, so
        a search that exhausts it decides from what it holds.
    The obligation repeats the selection of c, x and P and owes the duty through every selected
    carrier and place (`forallRegion`, implications).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
def enters (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def entranceOf (p c : String) : Formula := .atom "st_entrance_of" [.var p, .var c] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Every state of a signal head other than `circular_red`. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: φs => .or φ (anyOf φs)

/-- d1/d3: steady red alone governs carrier `c`. -/
def redAlone (c : String) : Formula :=
  .and
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (.atom "dev_governs" [.var "d", .var c] []) (shows "d" "circular_red")))
    (.not (.existsDevice (.lit "traffic_signal") "e"
      (.and (.atom "dev_governs" [.var "e", .var c] [])
            (anyOf (otherStates.map (shows "e"))))))

/-- d3: the carrier guard — `c` is a lane s occupies, or no lane s occupies enters `x`. -/
def carrierGuard (c x : String) : Formula :=
  .or (.existsRegion (.lit "lane") "l" (.and (occ "l") (.same (.var "l") (.var c))))
      (.not (.existsRegion (.lit "lane") "m" (.and (occ "m") (laneEnters "m" x))))

/-- d3/d1: the selection of the approach carrier `c` into intersection `x` under red alone. -/
def selection (c x : String) : Formula :=
  .and (occ c) (.and (laneEnters c x) (.and (carrierGuard c x) (redAlone c)))

/-- No stop line marks `c` (every stop line's entrances observed, none listing `c`). -/
def noStopLine (c : String) : Formula :=
  .forallRegion (.lit "stop_line") "q" (.not (entranceOf "q" c))

/-- No crosswalk marks `c`. -/
def noCrosswalk (c : String) : Formula :=
  .forallRegion (.lit "crosswalk") "v" (.not (entranceOf "v" c))

/-- d5–d7: s enters the place of `c` at the observation. -/
def placeEvent (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "p" (.and (entranceOf "p" c) (enters "p")))
    (.or (.and (noStopLine c)
               (.existsRegion (.lit "crosswalk") "w" (.and (entranceOf "w" c) (enters "w"))))
         (.and (noStopLine c) (.and (noCrosswalk c) (enters x))))

/-- Applicability: d1 (trigger): 8. Where the signal is a steady red signal alone; d3 (condition): facing the signal; d5 (condition): before entering the crosswalk on the nearest side of the intersection; d6 (condition): where the sign or pavement marking indicates where the stop must be made; d7 (condition): or in the absence of any such crosswalk, sign or marking, then before entering the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (selection "c" "x") (placeEvent "c" "x")))

/-- P ahead of s along `c`'s designated direction. -/
def ahead (P c : String) : Formula :=
  .cmp (.quantity "prim_region_offset_along" [vS, .var P, .var c] []) .gt zeroMetres

def dist (P : String) : Term := .measure "st_region_geometry_distance" [vS, .var P]

/-- d4: the act — s at rest on `c`, short of P, P ahead and within the stop-point tolerance. -/
def act (c P : String) : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and (occ c)
      (.and (.not (occ P))
        (.and (ahead P c) (.cmp (dist P) .le pStopPointTolerance))))

/-- The approach start: s on `c`, short of P and farther from it than the tolerance. -/
def approachStart (c P : String) : Formula :=
  .and (occ c)
    (.and (.not (occ P))
      (.and (ahead P c) (.cmp (dist P) .gt pStopPointTolerance)))

/-- The act at some observation, s off P and not at the approach start at every observation
    since. -/
def actSince (c P : String) : Formula :=
  .since (.and (.not (occ P)) (.not (approachStart c P))) (act c P)

/-- The search back from the event, read at the observation before the entry (where s enters P,
    `since (enters P) ψ` is ψ here or ψ at the observation before, and ψ fails here since s is on
    P): the act after the approach start and after any earlier occurrence of the event (an
    earlier overlap of P). -/
def search (c P : String) : Formula :=
  .since (enters P) (actSince c P)

/-- The duty through carrier `c` into `x`, for each place the words list. -/
def duty (c x : String) : Formula :=
  .and
    (.forallRegion (.lit "stop_line") "p"
      (.implies (.and (entranceOf "p" c) (enters "p")) (search c "p")))
    (.and
      (.implies (noStopLine c)
        (.forallRegion (.lit "crosswalk") "w"
          (.implies (.and (entranceOf "w" c) (enters "w")) (search c "w"))))
      (.implies (.and (noStopLine c) (.and (noCrosswalk c) (enters x))) (search c x)))

/-- Obligation: d4 (obligation): must stop -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "c"
    (.forallRegion (.lit "intersection") "x"
      (.implies (selection "c" "x") (duty "c" "x")))

def rule : Rule :=
  { id := "NRS_484B_307_8a_o1"
    laws := ["NRS-484B-307-8a"]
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

end TrafficSpec.Rules.NRS_484B_307_8a_o1
