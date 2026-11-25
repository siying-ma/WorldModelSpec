/-
  NRS_484B_253_o1 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (subject): The driver of a vehicle
    c2 (condition): within an intersection
    c3 (condition): intending to turn to the left
    c4 (obligation): shall yield
    c5 (standard): the right-of-way
    c6 (condition): to any vehicle approaching from the opposite direction
    c7 (condition): which is within the intersection
    c8 (standard): or so close thereto as to constitute an immediate hazard,
    k1 (sibling): but such driver, having so yielded
    k2 (sibling): and having given a signal
    k3 (sibling): when and as required,
    k4 (sibling): may make such left turn
    k5 (sibling): and the drivers of all other vehicles
    k6 (sibling): approaching the intersection from the opposite direction
    k7 (sibling): shall yield
    k8 (sibling): the right-of-way
    k9 (sibling): to the vehicle making the left turn.

  Elements (span → atoms, derived):
    c1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c2: atoms ['rel.occupies', 'st.intersection'], derived []
    c4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    c6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.lane_direction', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    c7: atoms ['rel.occupies', 'st.intersection'], derived []

  How each is written:
    c1: the binder class `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    c2, c3: an intersection I (`existsRegion intersection`) that ego occupies (`rel_occupies`) and at
      which int.left_turn of ego is declared true at the judged observation (`intent`).
    c4 (where the duty is judged): ego proceeds into its turn at I — it enters I
      (`drv_position_enters_region`) not at rest, or, occupying I, it leaves rest
      (`rises (not drv_motion_at_rest)`: not at rest now, at rest at the observation before).
      The duty: ego at rest (`drv_motion_at_rest`) or not in conflict (c5) with each vehicle owed
      precedence.
    c6: v, another road user (`not (same v ego)`) of the vehicle aggregate, approaches from the
      opposite direction: there is a carrier Lv (a region of kind lane or roadway) with
      `st_lane_enters Lv I`, which v occupies now or occupied at the observation before its latest
      entry into I, and a carrier Le with `st_lane_enters Le I` that ego occupied at the
      observation before its latest entry into I, the scalar product of their `st_lane_direction`
      (x·x + y·y of the normalised directions) below minus p.opposite_direction_tolerance.
      "Occupied at the observation before its latest entry" is
        since (not E) (E and since E (occ L and not E))      with E = drv_position_enters_region x I:
      the latest observation at which E held, and at it the inner since reads back exactly one
      observation (at the observation before an entry the road user is not in I, so E is false
      there and the inner since returns `occ L` of that observation).
    c7: v occupies I (`rel_occupies v I`).
    c8: or v occupies Lv and is an immediate hazard: c5's criterion between ego and v.
    c5: conflict = `prim_closest_approach_within ego v [p.right_of_way_horizon]` and
      `prim_closest_approach_distance ego v [p.right_of_way_horizon] < p.right_of_way_clearance`.
  The obligation repeats the whole selection of I (occupancy, intention, proceeding) and of v
  (class, owed precedence) as antecedents, quantified for every I and every v (rule 3c).
  A carrier is a region of kind lane or of kind roadway: the two quantifiers are written by
  `existsCarrier`, so the body appears once per kind.
  No choice beyond the record: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pOppositeDirectionTolerance : Term := .param "p.opposite_direction_tolerance"
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pRightOfWayHorizon : Term := .param "p.right_of_way_horizon"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def atRest (x : String) : Formula := .derived "drv_motion_at_rest" [.var x] [pSpeedResolution]
def entersRegion (x r : String) : Formula := .derived "drv_position_enters_region" [.var x, .var r] []
def entersTopo (l i : String) : Formula := .atom "st_lane_enters" [.var l, .var i] []
def isVehicle (x : String) : Formula := .atom "ru_aggregate" [.var x, .lit vehicleAggregate] []

/-- A carrier: a region of kind lane or of kind roadway. -/
def existsCarrier (l : String) (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") l φ) (.existsRegion (.lit "roadway") l φ)

/-- x occupied carrier l at the observation before its latest entry into region i. -/
def occupiedBeforeEntry (x l i : String) : Formula :=
  .since (.not (entersRegion x i))
    (.and (entersRegion x i)
      (.since (entersRegion x i) (.and (occ x l) (.not (entersRegion x i)))))

/-- c6: the carrier x approaches i through — one it occupies, or occupied before its latest entry. -/
def approachesThrough (x l i : String) : Formula :=
  .or (occ x l) (occupiedBeforeEntry x l i)

def dirComp (l c : String) : Term := .measure "st_lane_direction" [.var l, .lit c]

/-- The scalar product of the two carriers' designated directions below minus the tolerance. -/
def opposed (l1 l2 : String) : Formula :=
  .cmp (.add (.mul (dirComp l1 "x") (dirComp l2 "x")) (.mul (dirComp l1 "y") (dirComp l2 "y")))
    .lt (.neg pOppositeDirectionTolerance)

/-- c5 / c8: the time-to-collision conflict criterion between ego and v. -/
def conflict (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, .var v] [pRightOfWayHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var v] [pRightOfWayHorizon])
      .lt pRightOfWayClearance)

/-- c6, c7, c8: v approaches I from the direction opposite to the carrier ego entered I from, and
    is within I or, on its approach carrier, an immediate hazard. -/
def owed (v i : String) : Formula :=
  existsCarrier "Lv"
    (.and (entersTopo "Lv" i)
      (.and (approachesThrough v "Lv" i)
        (.and (existsCarrier "Le"
                (.and (entersTopo "Le" i)
                  (.and (occupiedBeforeEntry "ego" "Le" i) (opposed "Le" "Lv"))))
          (.or (occ v i) (.and (occ v "Lv") (conflict v))))))

/-- The vehicle v other than ego owed precedence at I. -/
def owedVehicle (v i : String) : Formula :=
  .and (.not (.same (.var v) vEgo)) (.and (isVehicle v) (owed v i))

/-- c4: ego proceeds into its turn at I — enters I moving, or leaves rest within I. -/
def proceeds (i : String) : Formula :=
  .or (.and (entersRegion "ego" i) (.not (atRest "ego")))
    (.and (occ "ego" i) (.rises (.not (atRest "ego"))))

/-- c2, c3, c4: the intersection selected — occupied, the left turn declared at it, proceeding. -/
def selected (i : String) : Formula :=
  .and (occ "ego" i) (.and (.intent "int.left_turn" vEgo (.var i)) (proceeds i))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := isVehicle "ego"

/-- Applicability: c2 (condition): within an intersection; c3 (condition): intending to turn to the left; c6 (condition): to any vehicle approaching from the opposite direction; c7 (condition): which is within the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "I"
    (.and (selected "I") (.existsUser "v" (owedVehicle "v" "I")))

/-- Obligation: c4 (obligation): shall yield; c5 (standard): the right-of-way; c8 (standard): or so close thereto as to constitute an immediate hazard, -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "I"
    (.implies (selected "I")
      (.forallUser "v"
        (.implies (owedVehicle "v" "I")
          (.or (atRest "ego") (.not (conflict "v"))))))

def rule : Rule :=
  { id := "NRS_484B_253_o1"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence where the two approach \"under such circumstances of direction, speed and proximity as to give rise to the danger of a crash\" (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "Time-to-collision conflict criterion of the traffic conflict technique: conflict where, under constant velocities, the centres of the subject and the other reach their closest approach within the horizon (prim.closest_approach_within) at a centre distance below the clearance (prim.closest_approach_distance); direction, speed and proximity enter through the velocities and positions read."
          surrogate := false }
      , { standard := "so close thereto as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "The same time-to-collision conflict criterion: an approaching vehicle not yet within the intersection is an immediate hazard where, under constant velocities, its centre and the subject's reach their closest approach within the horizon at a centre distance below the clearance; its speed and distance enter through the primitives, so the bound moves with them."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_253_o1
