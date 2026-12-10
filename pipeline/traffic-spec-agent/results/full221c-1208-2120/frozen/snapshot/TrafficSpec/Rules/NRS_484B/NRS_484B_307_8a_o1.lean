/-
  NRS_484B_307_8a_o1 — NRS-484B-307-8a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (trigger): 8. Where the signal is a steady red signal alone:
    g2 (subject): (a) Vehicular traffic
    g3 (condition): facing the signal
    g4 (obligation): must stop before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made, or in the absence of any such crosswalk, sign or marking, then before entering the intersection,
    g5 (sibling): and, except as otherwise provided in paragraphs (c) and (d) [(c) is appended below, NRS-484B-307-8d], must remain stopped or standing until the green signal is shown.
    g6 (sibling): (c) After complying with the requirement to stop, vehicular traffic facing such a signal and situated on the extreme right of the highway may proceed into the intersection for a right turn only when the intersecting highway is two-directional or one-way to the right, or vehicular traffic facing such a signal and situated on the extreme left of a one-way highway may proceed into the intersection for a left turn only when the intersecting highway is one-way to the left, but must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection.

  Elements (span → atoms, derived):
    g1: atoms ['dev.traffic_signal'], derived []
    g2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    g4: atoms ['st.crosswalk', 'st.stop_line', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark', 'drv.position.enters_region', 'drv.motion.at_rest']

  How each span is written.
    g2: `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    g1: a head `h` (a quantifier over `traffic_signal` devices) that shows `circular_red` and none
        of the other displayed states (circular green/yellow, flashing red/yellow, every arrow).
        `dark` and `unknown` are not displayed states a head can show beside a steady red, so they
        are not listed among the "other" states.
    g3: the selection (written whole in the applicability and again in the obligation):
        x an intersection, c a travel region with `st_lane_enters c x`, and `dev_governs h c`;
        the subject on c at the event observation or the one before is read with the entry
        (`entryFromC r` = `enters r ∧ since (enters r) (occ c)`, exact at an entry because the
        subject did not enter r at the observation before; `rises ¬occ c` would be the body of
        the unclaimed concept drv.position.leaves_region).
    Event (applicability): the entry from c into x (`drv_position_enters_region s x`), or into a
        crosswalk w with `st_entrance_of w c`. Each entry is its own event; the obligation is
        stated per event.
    g4 (obligation), per event into region r (x, or such a crosswalk w), for every selection:
        the halt is `drv_position_halted_short_of_entrance_mark s c x` (speed_tolerance
        p.halt_speed_tolerance, stop_point_tolerance p.stop_point_tolerance), searched back by
        `since`: S := since (¬outside ∧ ¬prevEvent r) halted. `outside` is the approach start's
        condition: on c, and for x and for every stop line and crosswalk recorded as marking c,
        off it (`rel_occupies`), short of it along c (`prim_region_offset_along` > 0) and farther
        from the body than p.stop_point_tolerance (`st_region_geometry_distance`). The previous
        event is the subject's entry into r from c (`entryFromC r`). Because the
        current event itself is such an entry, S at the event observation reduces to the halt
        there; the search over the earlier observations is S at the observation before, read as
        `rises ¬S` (¬S here, S at the observation before). The duty is therefore
        `halted ∨ rises (¬S)`. `since` reads only the recording, so a halt not recorded is not
        found. Several carriers: the obligation quantifies every selection (∀ x, c, h).
    Choice: `outside` requires the subject to be clear of x as well as of every mark of c. Where a
        mark of c exists it lies before x, so being clear upstream of the mark already places the
        body clear of x; where none exists x is the place. One condition serves both branches.
    drv.motion.at_rest: the halt the search looks for is written `halted ∧ at_rest` (the
        definition of "stop", DEF-NRS-484A-255, beside the place of the stop). The concept
        halted_short_of_entrance_mark already requires at_rest with the same tolerance, so the
        conjunct changes no value; it states the record's g4 mapping, which claims at_rest
        directly. The halt at the event observation itself is the concept alone.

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

/-- The subject's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- The subject enters region `r` at this observation. -/
def entersR (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []

/-- The entry into `r` from c: the subject enters `r` and occupies c at this observation or the
    one before. `since (enters r) (occ c)` is `occ c` here, or `enters r` here and the same at the
    observation before; at an entry the subject did not enter `r` at the observation before (it
    was not in `r` there), so at the entry it reads exactly "occ c here or at the observation
    before". -/
def entryFromC (r : String) : Formula := .and (entersR r) (.since (entersR r) (occ "c"))

/-- Mark (or region) `l` marks carrier c's entrance. -/
def entranceOf (l : String) : Formula := .atom "st_entrance_of" [.var l, .var "c"] []

/-- The halt at the stopping place of the approach through c into x. -/
def halted : Formula :=
  .derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
    [pHaltSpeedTolerance, pStopPointTolerance]

/-- "Stop": complete cessation from movement (DEF-NRS-484A-255). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- The subject is clear upstream of place `p`: off it, short of it along c's direction, and
    farther from it than the stop-point tolerance. -/
def clearOf (p : String) : Formula :=
  .and (.not (occ p))
    (.and (.cmp (.quantity "prim_region_offset_along" [vS, .var p, .var "c"] []) .gt zeroMetres)
      (.cmp (.measure "st_region_geometry_distance" [vS, .var p]) .gt pStopPointTolerance))

/-- The approach start's condition: on c, outside the stopping zone upstream of x and of every
    stop line and crosswalk recorded as marking c. -/
def outside : Formula :=
  .and (occ "c")
    (.and (clearOf "x")
      (.and (.forallRegion (.lit "stop_line") "l" (.implies (entranceOf "l") (clearOf "l")))
        (.forallRegion (.lit "crosswalk") "w2" (.implies (entranceOf "w2") (clearOf "w2")))))

/-- The search back from the entry into `r`: the halt at the event observation, or found at the
    observation before within the approach (no approach start and no earlier entry into `r` from c
    after it). -/
def search (r : String) : Formula :=
  .or halted (.rises (.not (.since (.and (.not outside) (.not (entryFromC r))) (.and halted atRest))))

/-- Steady red alone: circular red shown and no other displayed state. -/
def redAlone : Formula :=
  .and (.atom "dev_traffic_signal_shows" [.var "h", .lit "circular_red"] [])
    (.not (others.foldr (fun k acc => .or (.atom "dev_traffic_signal_shows" [.var "h", .lit k] []) acc) .ff))
where
  others : List String :=
    [ "circular_green", "circular_yellow", "flashing_red", "flashing_yellow"
    , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
    , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
    , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
    , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
    , "flashing_yellow_arrow(u_turn)" ]

/-- The selection of x, c and h (g1, g3); the subject's presence on c is read with the entry
    (`entryFromC`). -/
def selection : Formula :=
  .and (.atom "st_lane_enters" [.var "c", .var "x"] [])
    (.and (.atom "dev_governs" [.var "h", .var "c"] []) redAlone)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: g1 (trigger): 8. Where the signal is a steady red signal alone:; g3 (condition): facing the signal -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "h"
        (.and selection
          (.or (entryFromC "x")
            (.existsRegion (.lit "crosswalk") "w" (.and (entranceOf "w") (entryFromC "w")))))))

/-- Obligation: g4 (obligation): must stop before entering the crosswalk on the nearest side of the intersection where the sign or pavement marking indicates where the stop must be made, or in the absence of any such crosswalk, sign or marking, then before entering the intersection, -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies selection
          (.and (.implies (entryFromC "x") (search "x"))
            (.forallRegion (.lit "crosswalk") "w"
              (.implies (.and (entranceOf "w") (entryFromC "w")) (search "w")))))))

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
