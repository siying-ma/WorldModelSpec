/-
  NRS_484B_307_8d — NRS-484B-307-8d

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    m1 (trigger): 8. Where the signal is a steady red signal alone:
    m2 (condition): (d) After complying with the requirement to stop,
    m3 (subject): a person driving a motorcycle, moped or trimobile or riding a bicycle, an electric bicycle or an electric scooter
    m4 (permission): may proceed straight through or turn right or left
    m5 (boilerplate): if:
    m6 (condition): (1) The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device
    m7 (condition): and the signal does not change
    m8 (condition): because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter;
    m9 (condition): (2) No other device at the place prohibits either or both such turns, if applicable;
    m10 (boilerplate): and
    m11 (condition): (3) The person yields the right-of-way
    m12 (condition): to pedestrians
    m13 (condition): and other traffic
    m14 (condition): proceeding as directed by the signal at the intersection.

  How each span is written.
    m3: the class of `s` is the disjunction of the five admitted aggregates (`ru_aggregate` with the
        aggregate id) and the class atom `ru_trimobile`.
    m1/m2/m6/m7 (applicability, `selection c x`): some travel region c whose entrance end is the
        intersection x (`st_lane_enters`); the subject on c, or on x continuously since it was on c
        (`since (occupies s x) (occupies s c)`: "overlapping x having last entered it from such a
        carrier"); some traffic signal head h governing c (`dev_governs`) has displayed circular_red
        and no other state (`redAlone`) at every observation since an observation at which the
        subject was halted at the stopping place of its approach through c into x
        (`drv_position_halted_short_of_entrance_mark`) under that red alone (m2, m7); and the
        rising edges of "some head governing a carrier that enters x and lies on a highway on which
        c does not lie displays a green indication (circular_green or a green arrow)" since the
        start of the latest run of that halt under red number at least the literal two (m6, `count`).
    m4 (the case's `shown`): within the same selection, the subject is not at rest
        (`drv_motion_at_rest`) and its footprint enters x (`drv_position_enters_region`).
    m9 (the case's `when`): it is not the case that the subject, staying in x from now, leaves x
        (`drv_position_leaves_region`) with a heading change since entry
        (`drv_motion_heading_change_since_entry`, step the run's reviewed step parameter) of at least
        p.turn_heading_min to the left (right) while a regulatory sign of code no_left_turn
        (no_right_turn) whose conditions hold for the subject (`prim_conditions_hold`) governs c or x.
        "If applicable" confines it to a turn actually made: a straight passage meets no prohibition.
    m11–m14 (the case's `when`): every other road user o that is a pedestrian or other traffic and
        proceeds as directed by the signal at x (moving; on a carrier entering x, or in x since it was
        on one, governed by a head showing a green indication; or on a crosswalk marking the entrance
        of a carrier entering x whose crossing a pedestrian head directs showing walk, or
        dont_walk_flashing with countdown, or a traffic head directs showing circular_green), and
        whose centre approaches the subject's within the horizon to below the clearance (pedestrian:
        the pedestrian-crossing parameters; otherwise the conflict parameters), finds the subject at
        rest or decelerating at least p.conflict_response_deceleration.
    m8: residue (the record's).
  The rule is a permission: obligation `tt`, one `permits` case.

  Literals the text states (each written through its Units constructor):
    m6: 2 count — two (a `count` operator's natural-number bound, `twoCycles`)

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- m6: "two" complete cycles — the text's literal, in unit count. -/
def twoCycles : Nat := 2

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------
def occupies (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def entersIntersection (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (r w : String) : Formula := .atom "st_on_way" [.var r, .var w] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def governsCrossing (d r : String) : Formula := .atom "dev_governs_crossing" [.var d, .var r] []
def shows (d : String) (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def arrows (colour : String) : List String := arrowDirs.map fun d => s!"{colour}({d})"

/-- Every state of a signal head other than circular_red. -/
def statesOtherThanRed : List String :=
  ["circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"]
    ++ arrows "green_arrow" ++ arrows "yellow_arrow" ++ arrows "red_arrow" ++ arrows "flashing_yellow_arrow"

/-- m1/m7: head `h` displays circular_red and no other state. -/
def redAlone (h : String) : Formula :=
  .and (shows h "circular_red") (.not (anyOf (statesOtherThanRed.map (shows h))))

/-- A green indication: circular_green or a green arrow. -/
def greenOn (h : String) : Formula :=
  anyOf ((["circular_green"] ++ arrows "green_arrow").map (shows h))

def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [.var u] [pHaltSpeedTolerance]

/-- m2/m6: the subject at rest at the stopping place of its approach through `c` into `x`. -/
def halted (c x : String) : Formula :=
  .derived "drv_position_halted_short_of_entrance_mark" [vS, .var c, .var x]
    [pHaltSpeedTolerance, pStopPointTolerance]

/-- m6: some head governing a carrier that enters `x` and lies on a highway on which `c` does not
    lie displays a green indication. Its rising edges are the cycles counted. -/
def crossGreen (c x : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "g"
    (.existsRegion (.lit "travel_region") "k"
      (allOf
        [ governs "g" "k"
        , entersIntersection "k" x
        , .existsRegion (.lit "highway") "w" (.and (onWay "k" "w") (.not (onWay c "w")))
        , greenOn "g" ]))

/-- m1/m2/m6/m7: the whole selection of the approach `c` and the intersection `x`. -/
def selection (c x : String) : Formula :=
  allOf
    [ entersIntersection c x
    , .since (occupies "s" x) (occupies "s" c)
    , .existsDevice (.lit "traffic_signal") "h"
        (allOf
          [ governs "h" c
          , .since (redAlone "h") (.and (halted c x) (redAlone "h"))
          , .count (crossGreen c x) (.and (halted c x) (redAlone "h")) .ge twoCycles ]) ]

-- ---------------------------------------------------------------------------------------------
-- m9: no device prohibits the turn made
-- ---------------------------------------------------------------------------------------------
def signProhibits (code c x : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (allOf
      [ .or (governs "d" c) (governs "d" x)
      , .atom "dev_regulatory_sign_code" [.var "d", .lit code] []
      , .derived "prim_conditions_hold" [.var "d", vS] [] ])

def headingSinceEntry (x : String) : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, .var x] [pHeadingSinceStepCarlaSceneGraph]

def prohibitedTurnOnLeaving (c x : String) : Formula :=
  .and (.derived "drv_position_leaves_region" [vS, .var x] [])
    (.or (.and (.cmp (headingSinceEntry x) .ge pTurnHeadingMin) (signProhibits "no_left_turn" c x))
         (.and (.cmp (headingSinceEntry x) .le (.neg pTurnHeadingMin)) (signProhibits "no_right_turn" c x)))

def noProhibitedTurn (c x : String) : Formula :=
  .not (.until (occupies "s" x) (prohibitedTurnOnLeaving c x))

-- ---------------------------------------------------------------------------------------------
-- m11–m14: yielding to pedestrians and other traffic proceeding as directed by the signal at x
-- ---------------------------------------------------------------------------------------------
def onGreenApproach (o x : String) : Formula :=
  .existsRegion (.lit "travel_region") "a"
    (allOf
      [ entersIntersection "a" x
      , .since (occupies o x) (occupies o "a")
      , .existsDevice (.lit "traffic_signal") "q" (.and (governs "q" "a") (greenOn "q")) ])

def onDirectedCrosswalk (o x : String) : Formula :=
  .existsRegion (.lit "crosswalk") "cw"
    (allOf
      [ occupies o "cw"
      , .existsRegion (.lit "travel_region") "e"
          (.and (.atom "st_entrance_of" [.var "cw", .var "e"] []) (entersIntersection "e" x))
      , .or
          (.existsDevice (.lit "pedestrian_signal") "p"
            (.and (governsCrossing "p" "cw")
              (.or (.atom "dev_pedestrian_signal_state" [.var "p", .lit "walk"] [])
                   (.and (.atom "dev_pedestrian_signal_state" [.var "p", .lit "dont_walk_flashing"] [])
                         (.atom "dev_pedestrian_signal_countdown" [.var "p"] [])))))
          (.existsDevice (.lit "traffic_signal") "r"
            (.and (governsCrossing "r" "cw") (shows "r" "circular_green"))) ])

def proceedingAsDirected (o x : String) : Formula :=
  .and (.not (atRest o)) (.or (onGreenApproach o x) (onDirectedCrosswalk o x))

def isPedestrian (o : String) : Formula := .atom "ru_aggregate" [.var o, .lit "DEF-NRS-484A-165::pedestrian"] []
def isTraffic (o : String) : Formula := .atom "ru_aggregate" [.var o, .lit "DEF-NRS-484A-285::traffic"] []

def approachesBelow (o : String) (horizon clearance : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var o] [horizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var o] [horizon]) .lt clearance)

def conflict (o : String) : Formula :=
  .or (.and (isPedestrian o) (approachesBelow o pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
      (allOf [.not (isPedestrian o), isTraffic o, approachesBelow o pConflictHorizon pConflictClearance])

def grantsPrecedence : Formula :=
  .or (atRest "s") (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

def yields (x : String) : Formula :=
  .forallUser "o"
    (.implies (allOf [.not (.same (.var "o") vS), proceedingAsDirected "o" x, conflict "o"]) grantsPrecedence)

-- ---------------------------------------------------------------------------------------------
-- The rule
-- ---------------------------------------------------------------------------------------------

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-135::motorcycle, ru.aggregate=DEF-NRS-484A-125::moped, ru.trimobile, ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  anyOf
    [ .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-135::motorcycle"] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-125::moped"] []
    , .atom "ru_trimobile" [vS] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-017::electric_bicycle"] []
    , .atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-018::electric_scooter"] [] ]

/-- Applicability: m1, m2, m6, m7 — the selection of the approach c and the intersection x. -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "c" (.existsRegion (.lit "intersection") "x" (selection "c" "x"))

/-- Obligation: a permission requires nothing. -/
def obligation : Formula := .tt

/-- m4 under m9 and m11–m14: the situation in which the act is permitted. -/
def caseWhen : Formula :=
  .existsRegion (.lit "travel_region") "c" (.existsRegion (.lit "intersection") "x"
    (allOf [selection "c" "x", noProhibitedTurn "c" "x", yields "x"]))

/-- m4: the subject moves from its stopping place and its footprint enters x. -/
def caseShown : Formula :=
  .existsRegion (.lit "travel_region") "c" (.existsRegion (.lit "intersection") "x"
    (allOf [selection "c" "x", .not (atRest "s"), .derived "drv_position_enters_region" [vS, .var "x"] []]))

def rule : Rule :=
  { id := "NRS_484B_307_8d"
    laws := ["NRS-484B-307-8d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "proceed_on_unchanging_red", kind := .permits, shown := caseShown, when := caseWhen } ]
    permission := true
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The cause of the signal's indication (a malfunction, a detector failing to detect the road user) is not observable; per the ontology a span naming it 'is read through the outcome it explains, the indication the device holds over the time the words state, and adds no condition beyond that outcome', which m7 carries. The duty is the same whatever the cause."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8d
