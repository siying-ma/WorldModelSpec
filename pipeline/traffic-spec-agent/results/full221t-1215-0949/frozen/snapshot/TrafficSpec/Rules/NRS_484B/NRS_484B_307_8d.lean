/-
  NRS_484B_307_8d — NRS-484B-307-8d

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p01 (boilerplate): 8.
    p02 (condition): Where the signal is a steady red signal alone
    p03 (boilerplate): (d)
    p04 (condition): After complying with the requirement to stop
    p05 (subject): a person driving a motorcycle, moped or trimobile or riding a bicycle, an electric bicycle or an electric scooter
    p06 (permission): may proceed straight through or turn right or left
    p07 (boilerplate): if: (1)
    p08 (condition): The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device
    p09 (condition): and the signal does not change because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter
    p10 (boilerplate): (2)
    p11 (condition): No other device at the place prohibits either or both such turns, if applicable
    p12 (boilerplate): and (3)
    p13 (condition): The person yields the right-of-way
    p14 (condition): to pedestrians
    p15 (condition): and other traffic proceeding as directed by the signal at the intersection

  Elements (span → atoms, derived):
    p02: atoms ['dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived []
    p04: atoms ['st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'prim.region_offset_along', 'st.lane_direction', 'kin.speed'], derived ['drv.motion.at_rest']
    p05: atoms ['ru.aggregate=DEF-NRS-484A-135::motorcycle', 'ru.aggregate=DEF-NRS-484A-125::moped', 'ru.trimobile', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    p06: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region', 'drv.motion.heading_change_since_entry']
    p08: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.intersection'], derived []
    p09: atoms ['dev.traffic_signal', 'dev.governs'], derived []
    p13: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    p14: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    p15: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.intersection'], derived []

  Literals the text states (each written through its Units constructor):
    p08: 2 count — two (the `n` of `Formula.count`, a count literal)

  How each span is written (a permission: every condition is in the applicability; the
  obligation is `tt`; the case `proceed_after_two_cycles` shows the entry itself):
    p05  the binder class: the five admitted aggregates and the class atom `ru_trimobile`, joined
         by `or`.
    p06  the act: s enters an intersection x (`drv_position_enters_region s x`, x ranged over the
         `intersection` kind). "straight through or turn right or left": while s stays in x from the
         entry (`until` over `rel_occupies s x`), the magnitude of its heading change since entry
         (`drv_motion_heading_change_since_entry`, step `p.heading_since_step_carla_scene_graph`)
         never reaches `p.u_turn_heading_min`; it stays below `p.turn_heading_min` (straight) or,
         where it reaches it (a turn), p11's assumption carries the turn.
    p02  the approach carrier c into x (`st_lane_enters c x`, c over `travel_region`, taken as the
         contract of `st.lane_enters` orders: a lane, or a carrier of another kind where no lane s
         occupies enters x) and a signal head h governing it (`dev_governs h c`) whose display is
         steady red alone: `circular_red` shown and no arrow of any colour or direction shown.
         "having occupied at the observation before an approach carrier c": from the halt to the
         entry every observation has s on c or in x, so the observation before the entry (s not yet
         in x) has s on c.
    p04  the halt: `Rest` = s at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`) on c, within
         `p.stop_point_tolerance` (`st_region_geometry_distance`) of the stop line marking c, or else
         of the crosswalk marking c, or else of x (the entrance end), and not past it along c
         (`prim_region_offset_along s · c ≥ 0`). The halt began under the steady red: a rise of
         `Rest` at which h shows steady red alone, h showing it at every observation from there to
         the entry (`since`).
    p08  `count` of the rises of "some head governing another carrier o of x (o ≠ c) shows
         circular_green" since the start of the latest run of `Rest`, more than the literal two.
    p09  h shows steady red alone at every observation from the halt's onset to the entry (the
         `since` of p04); the cause is not observed (the record's status reading).
    p11  `asm.no_turn_prohibiting_device`, read only where s turns (`or` with the straight reading).
    p13–p15  at no observation from the entry while s stays in x (`until`) is there a road user u
         with (a pedestrian: `ru_aggregate u DEF-NRS-484A-165::pedestrian`, centres approaching within
         `p.pedestrian_crossing_conflict_horizon` to below `p.pedestrian_crossing_conflict_clearance`)
         or (traffic other than s: `ru_aggregate u DEF-NRS-484A-285::traffic`, ¬ same u s, some carrier
         o into x governed by a head showing circular_green or a green arrow while u occupies o or x;
         centres approaching within `p.conflict_horizon` to below `p.conflict_clearance`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- p08: the literal "two" (unit count), the bound the count of completed cycles must exceed. -/
def twoCycles : Nat := 2

/-- Variables. -/
def vX : Arg := .var "x"   -- the intersection entered
def vC : Arg := .var "c"   -- the approach carrier into x
def vH : Arg := .var "h"   -- the signal head governing c

/-- Helpers. -/
def occ (u r : Arg) : Formula := .atom "rel_occupies" [u, r] []
def entersLane (r i : Arg) : Formula := .atom "st_lane_enters" [r, i] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []
def shows (d : Arg) (i : String) : Formula := .atom "dev_traffic_signal_shows" [d, .lit i] []
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)
def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def arrowColours : List String := ["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"]

/-- p02/p09: the head shows a steady red signal alone: circular_red and no lighted arrow. -/
def anyArrow (d : Arg) : Formula :=
  anyOf (arrowColours.flatMap fun k => arrowDirs.map fun a => shows d s!"{k}({a})")
def steadyRedAlone (d : Arg) : Formula := .and (shows d "circular_red") (.not (anyArrow d))

/-- p15: the head shows circular_green or a green arrow. -/
def greenOrArrow (d : Arg) : Formula :=
  anyOf (shows d "circular_green" :: arrowDirs.map fun a => shows d s!"green_arrow({a})")

/-- p02 (st.lane_enters contract): c is a lane, or a carrier of another kind where no lane s
    occupies enters x. -/
def carrierGuard : Formula :=
  .or (.atom "st_lane" [vC] [])
      (.not (.existsRegion (.lit "lane") "c2" (.and (occ vS (.var "c2")) (entersLane (.var "c2") vX))))

/-- p04: within the stop-point tolerance of region r and not past it along c. -/
def nearAndNotPast (r : Arg) : Formula :=
  .and (.cmp (.measure "st_region_geometry_distance" [vS, r]) .le pStopPointTolerance)
       (.cmp (.quantity "prim_region_offset_along" [vS, r, vC] []) .ge zeroMetres)

def markOfC (kind v : String) : Formula :=
  .existsRegion (.lit kind) v (.atom "st_entrance_of" [.var v, vC] [])
def atMarkOfC (kind v : String) : Formula :=
  .existsRegion (.lit kind) v (.and (.atom "st_entrance_of" [.var v, vC] []) (nearAndNotPast (.var v)))

/-- p04: the place the steady red requires: the stop line marking c, or else the crosswalk marking
    c, or else the entrance end (the edge of x). -/
def atRequiredPlace : Formula :=
  .or (atMarkOfC "stop_line" "l")
      (.and (.not (markOfC "stop_line" "l1"))
            (.or (atMarkOfC "crosswalk" "w")
                 (.and (.not (markOfC "crosswalk" "w1")) (nearAndNotPast vX))))

/-- p04: s at rest on c at the required place. -/
def restAtPlace : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
       (.and (occ vS vC) (.and carrierGuard atRequiredPlace))

/-- p08: a head governing another carrier entering x shows circular_green. -/
def otherApproachGreen : Formula :=
  .existsRegion (.lit "travel_region") "o"
    (.and (entersLane (.var "o") vX)
      (.and (.not (.same (.var "o") vC))
        (.existsDevice (.lit "traffic_signal") "g"
          (.and (governs (.var "g") (.var "o")) (shows (.var "g") "circular_green")))))

/-- p02/p04/p09: the halt began under the steady red alone, and from it to now the head showed it
    at every observation while s stayed on c or entered x. -/
def haltedUnderRed : Formula :=
  .since (.and (steadyRedAlone vH) (.or (occ vS vC) (occ vS vX)))
         (.and (steadyRedAlone vH) (.rises restAtPlace))

/-- p08: more rises of the other approaches' green than the literal two since s came to rest. -/
def cyclesWaited : Formula := .count otherApproachGreen restAtPlace .gt twoCycles

/-- p06: from the entry, while s stays in x, ψ at no observation. -/
def neverWhileInX (ψ : Formula) : Formula :=
  .not (.until (occ vS vX) (.and (occ vS vX) ψ))

def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- p06: no reversal. -/
def noReversal : Formula := neverWhileInX (.cmp (.abs headingChange) .ge pUTurnHeadingMin)

/-- p06/p11: straight through, or a turn that no other device prohibits (assumed). -/
def turnAllowed : Formula :=
  .or (neverWhileInX (.cmp (.abs headingChange) .ge pTurnHeadingMin))
      (.asm "asm.no_turn_prohibiting_device")

/-- p15: road user u is at x, or on a carrier into it (taken lane-first, as for c), under a green
    display. -/
def underGreen : Formula :=
  .existsRegion (.lit "travel_region") "o2"
    (.and (entersLane (.var "o2") vX)
      (.and (.existsDevice (.lit "traffic_signal") "g2"
              (.and (governs (.var "g2") (.var "o2")) (greenOrArrow (.var "g2"))))
            (.or (.and (occ (.var "u") (.var "o2"))
                       (.or (.atom "st_lane" [.var "o2"] [])
                            (.not (.existsRegion (.lit "lane") "l2"
                              (.and (occ (.var "u") (.var "l2")) (entersLane (.var "l2") vX))))))
                 (occ (.var "u") vX))))

def approaches (h c : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var "u"] [h])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [h]) .lt c)

/-- p13–p15: a road user s must yield to, in conflict with s. -/
def conflict : Formula :=
  .existsUser "u"
    (.or (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-165::pedestrian"] [])
               (approaches pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
         (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
               (.and (.not (.same (.var "u") vS))
                     (.and underGreen (approaches pConflictHorizon pConflictClearance)))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-135::motorcycle, ru.aggregate=DEF-NRS-484A-125::moped, ru.trimobile, ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  anyOf
    [ .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-135::motorcycle"] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-125::moped"] []
    , .atom "ru_trimobile" [vS] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-017::electric_bicycle"] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-018::electric_scooter"] [] ]

/-- Applicability: the entry of s into x against the steady red alone on its approach c, with every
    condition of the permission (p02, p04, p08, p09, p11, p13–p15) and the movement p06 permits. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.derived "drv_position_enters_region" [vS, vX] [])
      (.and (.existsRegion (.lit "travel_region") "c"
              (.and (entersLane vC vX)
                (.existsDevice (.lit "traffic_signal") "h"
                  (.and (governs vH vC) (.and haltedUnderRed cyclesWaited)))))
        (.and turnAllowed (.and noReversal (neverWhileInX conflict)))))

/-- Obligation: a permission's is `tt`. -/
def obligation : Formula := .tt

/-- The act the case permits: s enters an intersection, its heading change staying below the
    reversal bound while in it. -/
def shownEntry : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.derived "drv_position_enters_region" [vS, vX] []) noReversal)

def rule : Rule :=
  { id := "NRS_484B_307_8d"
    laws := ["NRS-484B-307-8d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "proceed_after_two_cycles", kind := .permits, shown := shownEntry, when := .tt } ]
    permission := true
    assumptions := ["asm.no_turn_prohibiting_device"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8d
