/-
  NRS_484B_250_4_o2 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 4.
    s2 (trigger): When a vehicle enters an intersection
    s3 (trigger): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered,
    s4 (trigger): but is inoperative at the time the vehicle enters the intersection,
    s5 (subject): the driver of the vehicle
    s6 (sibling): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    s7 (condition): After making such a stop,
    s8 (obligation): the driver shall proceed
    s9 (standard): cautiously, yielding
    s10 (condition): to vehicles which have previously completed a stop
    s11 (condition): or are within the intersection.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived []
    s3: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    s4: atoms ['dev.inoperative'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['rel.occupies', 'st.lane_enters', 'st.lane', 'st.travel_region', 'st.intersection', 'st.stop_line', 'st.crosswalk', 'st.entrance_of'], derived ['drv.position.halted_at_region', 'drv.position.halted_short_of_region']
    s8: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived ['drv.motion.halted']
    s11: atoms ['rel.occupies', 'st.intersection'], derived []

  How each is written.
    s5  the class of x: `ru_aggregate x DEF-NRS-484A-320::vehicle`.
    s2  the intersection j ranges over `intersection` structures. The entry observation is
        `rises (rel_occupies x j)` (x's footprint begins to overlap j); "has occupied it continuously
        since that entry" is `since (rel_occupies x j) (<entry>)`. No approach carrier is read of
        x: whatever carrier x came by, and whether or not it still overlaps it at the entry.
    s3/s4  j is controlled at the entry observation: some `traffic_signal` head s is uncovered
        (`dev_traffic_signal_uncovered`), inoperative (`dev_inoperative`) and governs some
        `travel_region` d that enters j (`dev_governs s d ∧ st_lane_enters d j`), whichever approach
        of j it is, or governs j itself (`dev_governs s j`): read at x's entry observation, inside
        the `since`.
    s8  x proceeds: x occupies j (the selection) and is not at rest (`¬ drv_motion_halted x` with
        p.speed_resolution), in the applicability and again inside the negated conflict of the
        obligation, as the record states it.
    s10 y is a vehicle, not x, occupying an approach carrier c2 of j (lanes first, `approach`), and
        `since (x occupies j ∧ y occupies c2) (x's entry ∧ since (y occupies c2) (y at rest ∧ y
        occupies c2))`: at x's entry observation y had already been at rest at some observation
        while occupying c2 continuously, and y has kept occupying c2 since.
    s11 or y occupies j now.
    s9  the operationalization: for every such y, not (x occupies j, x not at rest, and either
        (a) `rel_contact x y`, or (b) `prim_closest_approach_within x y H` and the distance
        `prim_closest_approach_distance x y H` below the larger of D and half the sum of the full
        lengths (`kin_extent x length`, `kin_extent y length`)). "Below the larger of two bounds"
        is written as the disjunction of the two comparisons (equivalent), and "below half the
        sum" as twice the distance below the sum (`dist + dist < len x + len y`), so no literal
        divisor enters the rule.
    s7  the stretch after the stop (B). x's approach carrier c of j is taken lanes first (`approach`
        in the applicability, `approachAll` for every such c in the obligation). The stop at c's
        place (`stopAt c j`), in the words' order: some `stop_line` l with
        `st_stop_line_marked_by l pavement ∧ st_entrance_of l c` and
        `drv_position_halted_at_region x l`; or, where no such line marks c (`noLine`), some
        `crosswalk` k with `st_entrance_of k c` and `drv_position_halted_short_of_region x c k`; or,
        where neither marks c, `drv_position_halted_short_of_region x c j`; each with
        p.speed_resolution and p.stop_point_tolerance. `onC c j` is `rel_occupies x c ∧
        ¬ rel_occupies x j`. The stretch: `since (onC c j) (stopAt c j ∧ onC c j)` (x has kept to c
        and out of j since a stop observation; a halt elsewhere is no stop and begins none) and
        `until (onC c j) (<entry into j with the dark head>)` (x keeps to c and out of j until it
        enters j, the head's state read at that entry observation, s4).
    s8  in (B) x proceeds on c, out of j, not at rest (`conflictB`).
    s10 in (B) y's continuous occupation of c2 since its halt is anchored at x's stop:
        `since (onC c j ∧ y occupies c2) (stopAt c j ∧ onC c j ∧ since (y occupies c2) (y at rest ∧
        y occupies c2))`. Which stop observation the `since` reaches back to does not change the
        value: y keeps occupying c2 throughout, so it holds at x's last stop observation exactly
        where it holds at some stop observation.
  The obligation restates the whole selection of j (rule 3c), of c and of y: for every intersection
  j, for (A) where selected and for (B) through every approach carrier c selected, for every owed
  y, no conflict.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pYieldConflictCentreDistance : Term := .param "p.yield_conflict_centre_distance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleId : String := "DEF-NRS-484A-320::vehicle"

/-- Road user `u` is a vehicle (DEF-NRS-484A-320). -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit vehicleId] []

/-- Road user `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` is an approach to intersection `j`. -/
def enters (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []

/-- Road user `u` at rest. -/
def halted (u : String) : Formula := .derived "drv_motion_halted" [.var u] [pSpeedResolution]

/-- Some approach carrier `c` of `j` that `u` occupies, taken lanes first, satisfies `φ`
    (`φ` reads `c`; `l` names the guard's lane variable). -/
def approach (u j c l : String) (φ : Formula) : Formula :=
  .or
    (.existsRegion (.lit "lane") c (.and (occ u c) (.and (enters c j) φ)))
    (.and
      (.not (.existsRegion (.lit "lane") l (.and (occ u l) (enters l j))))
      (.existsRegion (.lit "travel_region") c (.and (occ u c) (.and (enters c j) φ))))

/-- Every approach carrier `c` of `j` that `u` occupies, taken lanes first, satisfies `φ`. -/
def approachAll (u j c l : String) (φ : Formula) : Formula :=
  .and
    (.forallRegion (.lit "lane") c (.implies (.and (occ u c) (enters c j)) φ))
    (.implies
      (.not (.existsRegion (.lit "lane") l (.and (occ u l) (enters l j))))
      (.forallRegion (.lit "travel_region") c (.implies (.and (occ u c) (enters c j)) φ)))

/-- s3/s4: `j` is controlled by some traffic signal head, uncovered and inoperative, that governs
    a travel region `d` entering `j` (whichever approach of `j` it is) or governs `j` itself. -/
def darkSignal (j : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "s"
    (.and (.atom "dev_traffic_signal_uncovered" [.var "s"] [])
      (.and (.atom "dev_inoperative" [.var "s"] [])
        (.or (.existsRegion (.lit "travel_region") "d"
                (.and (.atom "dev_governs" [.var "s", .var "d"] []) (enters "d" j)))
             (.atom "dev_governs" [.var "s", .var j] []))))

/-- s2–s4: x's entry observation into `j` (its footprint overlaps `j` here and did not at the
    observation before, whatever carrier it came by), `j` then controlled by a dark signal. -/
def entry (j : String) : Formula :=
  .and (.rises (occ "x" j)) (darkSignal j)

/-- s2: x occupies `j` and has occupied it continuously since that entry. -/
def selected (j : String) : Formula := .since (occ "x" j) (entry j)

/-- s7: stop line `l` is marked on the pavement and marks carrier `c`'s entrance. -/
def lineMarks (l c : String) : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] [])
    (.atom "st_entrance_of" [.var l, .var c] [])

/-- s7: x makes the stop at the place the words name for its approach carrier `c` of `j`, in the
    words' order: at a pavement stop line marking `c`; only where none marks `c`, short of a
    crosswalk marking `c`; only where neither marks `c`, short of `j`. -/
def stopAt (c j : String) : Formula :=
  let noLine : Formula := .not (.existsRegion (.lit "stop_line") "l0" (lineMarks "l0" c))
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (lineMarks "l" c)
        (.derived "drv_position_halted_at_region" [vX, .var "l"] [pSpeedResolution, pStopPointTolerance])))
    (.or
      (.and noLine
        (.existsRegion (.lit "crosswalk") "k"
          (.and (.atom "st_entrance_of" [.var "k", .var c] [])
            (.derived "drv_position_halted_short_of_region" [vX, .var c, .var "k"]
              [pSpeedResolution, pStopPointTolerance]))))
      (.and noLine
        (.and (.not (.existsRegion (.lit "crosswalk") "k0" (.atom "st_entrance_of" [.var "k0", .var c] [])))
          (.derived "drv_position_halted_short_of_region" [vX, .var c, .var j]
            [pSpeedResolution, pStopPointTolerance]))))

/-- s7: x occupies its approach carrier `c` and not `j`. -/
def onC (c j : String) : Formula := .and (occ "x" c) (.not (occ "x" j))

/-- s7/s4 (B): x has kept to `c` and out of `j` since it made the stop at `c`'s place, and keeps so
    until it enters `j`, `j` then controlled by a dark signal. -/
def selB (c j : String) : Formula :=
  .and (.since (onC c j) (.and (stopAt c j) (onC c j)))
    (.until (onC c j) (entry j))

/-- s10/s11: `y` is a vehicle other than x owed the yield at `j`: within `j`, or on an approach
    carrier of `j` where, at x's entry, it had already been at rest while occupying that carrier
    continuously, and has kept occupying it since. -/
def owed (y j : String) : Formula :=
  .and (vehicle y)
    (.and (.not (.same vX (.var y)))
      (.or (occ y j)
        (approach y j "c2" "c2l"
          (.since (.and (occ "x" j) (occ y "c2"))
            (.and (.rises (occ "x" j))
              (.since (occ y "c2") (.and (halted y) (occ y "c2"))))))))

/-- s10/s11 in (B): `y` is a vehicle other than x owed the yield while x proceeds on `c` toward
    `j`: within `j`, or on an approach carrier of `j` where, at x's stop, it had already been at rest
    while occupying that carrier continuously, and has kept occupying it since. -/
def owedB (y c j : String) : Formula :=
  .and (vehicle y)
    (.and (.not (.same vX (.var y)))
      (.or (occ y j)
        (approach y j "c2" "c2l"
          (.since (.and (onC c j) (occ y "c2"))
            (.and (.and (stopAt c j) (onC c j))
              (.since (occ y "c2") (.and (halted y) (occ y "c2"))))))))

/-- Road user `u`'s full length. -/
def fullLength (u : String) : Term := .measure "kin_extent" [.var u, .lit "length"]

/-- s9 (b): the centres of x and `y` approach within the horizon, and the centre distance then is
    below the larger of p.yield_conflict_centre_distance and half the sum of the two full lengths. -/
def projected (y : String) : Formula :=
  let dist : Term := .quantity "prim_closest_approach_distance" [vX, .var y] [pYieldConflictHorizon]
  .and (.derived "prim_closest_approach_within" [vX, .var y] [pYieldConflictHorizon])
    (.or (.cmp dist .lt pYieldConflictCentreDistance)
         (.cmp (.add dist dist) .lt (.add (fullLength "x") (fullLength y))))

/-- s8/s9: x proceeds within `j` into contact with, or a projected conflict with the body of, `y`. -/
def conflict (y j : String) : Formula :=
  .and (occ "x" j)
    (.and (.not (halted "x"))
      (.or (.atom "rel_contact" [vX, .var y] []) (projected y)))

/-- s8/s9 in (B): x proceeds on its approach carrier `c`, out of `j`, into contact with, or a
    projected conflict with the body of, `y`. -/
def conflictB (y c j : String) : Formula :=
  .and (onC c j)
    (.and (.not (halted "x"))
      (.or (.atom "rel_contact" [vX, .var y] []) (projected y)))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := vehicle "x"

/-- Applicability: s2 (trigger): When a vehicle enters an intersection; s3 (trigger): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered,; s4 (trigger): but is inoperative at the time the vehicle enters the intersection,; s7 (condition): After making such a stop,; s10 (condition): to vehicles which have previously completed a stop; s11 (condition): or are within the intersection. -/
def applicability : Formula :=
  .and (.not (halted "x"))
    (.existsRegion (.lit "intersection") "j"
      (.or
        (.and (selected "j") (.existsUser "y" (owed "y" "j")))
        (approach "x" "j" "c" "cl"
          (.and (selB "c" "j") (.existsUser "y" (owedB "y" "c" "j"))))))

/-- Obligation: s8 (obligation): the driver shall proceed; s9 (standard): cautiously, yielding -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.and
      (.implies (selected "j")
        (.forallUser "y" (.implies (owed "y" "j") (.not (conflict "y" "j")))))
      (approachAll "x" "j" "c" "cl"
        (.implies (selB "c" "j")
          (.forallUser "y" (.implies (owedB "y" "c" "j") (.not (conflictB "y" "c" "j")))))))

def rule : Rule :=
  { id := "NRS_484B_250_4_o2"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "cautiously, yielding"
          concepts := ["kin.extent", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_centre_distance"]
          convention := "Proceeding cautiously, yielding, is not moving, after the stop on the approach or within the intersection, into a conflict with the body of a vehicle owed the yield. 'Yielding' is granting precedence: DEF-NRS-484A-210 'the right of one vehicle ... to proceed in a lawful manner in preference to another vehicle ... approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'. The danger of a crash is read on the two bodies, not on their centres alone, in two ways joined by 'or': (a) the crash itself: x, moving, is in contact with y's body (rel.contact), which granting precedence precludes whatever the bodies' size; (b) the danger before it: under constant velocities the two centres approach each other within the gap-acceptance horizon p.yield_conflict_horizon (prim.closest_approach_within) and their centre distance at that closest approach (prim.closest_approach_distance) is below the larger of p.yield_conflict_centre_distance and half the sum of the two bodies' full lengths (kin.extent, length), the centre distance below which two bodies of those lengths may touch. For two passenger cars the larger is p.yield_conflict_centre_distance, the design-vehicle length; for a longer body (a truck, a bus, a combination) the bound grows with its length, so a body that x would run into is a conflict however far its centre lies from x's path."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o2
