/-
  NRS_484B_223_1a — NRS-484B-223-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (trigger): If a highway has two or more clearly marked lanes for traffic traveling in one direction,
    s3 (subject): vehicles must:
    s4 (trigger): (a) Be driven
    s5 (standard): as nearly as practicable
    s6 (obligation): entirely within a single lane;
    s7 (boilerplate): and

  Elements (span → atoms, derived):
    s2: atoms ['st.highway', 'st.on_way', 'rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_marking', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms [], derived ['drv.motion.at_rest']
    s6: atoms ['rel.occupies', 'st.lane'], derived ['drv.position.lateral_intrusion']

  Literals the text states (each written through its Units constructor):
    s2: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s3: class of s is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s2: the traffic aggregate is read of s (the vehicle is the traffic the lanes carry); some lane l
        that s occupies (rel_occupies) lies on a highway (st_on_way to a `highway` region), the count
        of lanes in its direction (st_lane_adjacency count) is at least the literal two, and some
        lane n is its left or right neighbour (st_lane_adjacency) with a painted marking on that side
        (st_lane_marking ∈ broken, solid, double_solid, solid_broken, dotted).
    s4: not drv.motion.at_rest (p.halt_speed_tolerance).
    s6: the lane the reference point lies in is the selected lane l (selection repeated in the
        obligation) on which the lateral offset is zero: lateral_intrusion(s,l) twice is at least
        s's full width (intrusion = half width less |offset|, so this holds exactly where the offset
        is zero). A lane m beside l (left or right st_lane_adjacency) that s occupies, into which
        lateral_intrusion(s,m) exceeds the allowance.
    s5: allowance = p.lane_intrusion_tolerance + (width(s) − st_lane_width(l) where s is wider,
        zero otherwise); the reach must hold at every observation of the window p.lane_change_time
        behind (holdsFor), and no obstruction lies within p.pavement_obstruction_reach of s's body
        (st_region_geometry_distance) and no other road user at rest lies in s's path ahead
        (drv.interaction.in_path_ahead) within that reach (rel_surface_gap distance).
    Choice: "its lane's width" in the convention is read as the width of the lane holding the
        reference point (l), not of the lane intruded into.
    Narrowing (s5): an obstruction excuses the reach where it lies within the reach of the body,
        whether or not it overlaps s's lane: no claimed name relates two regions' geometry.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLaneChangeTime : Term := .param "p.lane_change_time"
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pPavementObstructionReach : Term := .param "p.pavement_obstruction_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- s2: the literal "two" (lanes in one direction). -/
def twoLanes : Term := .lit (Units.ratio 2 1) .count

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s4: the vehicle is driven — not at rest. -/
def driven : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- s2, "clearly marked": the side lane `l` shares with its neighbour `n` carries a painted marking. -/
def painted (l : String) (side : String) : Formula :=
  .or (.atom "st_lane_marking" [.var l, .lit side, .lit "broken"] [])
  (.or (.atom "st_lane_marking" [.var l, .lit side, .lit "solid"] [])
  (.or (.atom "st_lane_marking" [.var l, .lit side, .lit "double_solid"] [])
  (.or (.atom "st_lane_marking" [.var l, .lit side, .lit "solid_broken"] [])
       (.atom "st_lane_marking" [.var l, .lit side, .lit "dotted"] []))))

def markedNeighbour (l : String) : Formula :=
  .existsRegion (.lit "lane") "n"
    (.or (.and (.atom "st_lane_adjacency" [.var l, .lit "left", .var "n"] []) (painted l "left"))
         (.and (.atom "st_lane_adjacency" [.var l, .lit "right", .var "n"] []) (painted l "right")))

/-- s2: lane `l` the subject occupies lies on a highway, has at least two lanes in its direction,
    and shares a painted marking with a neighbour lane. -/
def laneSel (l : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var l] [])
  (.and (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var l, .var "h"] []))
  (.and (.cmp (.measure "st_lane_adjacency" [.var l, .lit "count"]) .ge twoLanes)
        (markedNeighbour l)))

/-- Applicability: s2 (trigger): If a highway has two or more clearly marked lanes for traffic traveling in one direction,; s4 (trigger): (a) Be driven -/
def applicability : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
  (.and driven
        (.existsRegion (.lit "lane") "l" (laneSel "l")))

def widthS : Term := .measure "kin_extent" [vS, .lit "width"]
def intrusion (r : String) : Term := .quantity "drv_position_lateral_intrusion" [vS, .var r] []

/-- The lane `l` holds the subject's reference point: the lateral offset of `l` is zero, so the
    intrusion reads half the full width. -/
def refPointIn (l : String) : Formula :=
  .cmp (.add (intrusion l) (intrusion l)) .ge widthS

/-- s5: the allowance — the tolerance plus the excess of the subject's width over its lane's. -/
def allowance (l : String) : Term :=
  .add pLaneIntrusionTolerance
    (.cond (.cmp widthS .gt (.measure "st_lane_width" [.var l]))
      (.sub widthS (.measure "st_lane_width" [.var l])) zeroMetres)

/-- s6: the body reaches into a lane beside the lane its reference point lies in beyond the allowance. -/
def straddles : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (laneSel "l")
    (.and (refPointIn "l")
      (.existsRegion (.lit "lane") "m"
        (.and (.or (.atom "st_lane_adjacency" [.var "l", .lit "left", .var "m"] [])
                   (.atom "st_lane_adjacency" [.var "l", .lit "right", .var "m"] []))
        (.and (.atom "rel_occupies" [vS, .var "m"] [])
              (.cmp (intrusion "m") .gt (allowance "l")))))))

/-- s5: an obstruction within the reach of the body. -/
def obstructionNear : Formula :=
  .existsRegion (.lit "obstruction") "o"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "o"]) .le pPavementObstructionReach)

/-- s5: a road user at rest in the subject's path ahead within the reach. -/
def haltedAhead : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
    (.and (.derived "drv_motion_at_rest" [.var "u"] [pHaltSpeedTolerance])
    (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pPavementObstructionReach))))

/-- Obligation: s5 (standard): as nearly as practicable; s6 (obligation): entirely within a single lane; -/
def obligation : Formula :=
  .not (.and (.holdsFor .time pLaneChangeTime "s" straddles)
       (.and (.not obstructionNear) (.not haltedAhead)))

def rule : Rule :=
  { id := "NRS_484B_223_1a"
    laws := ["NRS-484B-223-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as nearly as practicable"
          concepts := ["drv.interaction.in_path_ahead", "drv.motion.at_rest", "drv.position.lateral_intrusion", "kin.extent", "rel.surface_gap", "st.lane_width", "st.obstruction", "st.region_geometry"]
          params := ["p.lane_intrusion_tolerance", "p.lane_change_time", "p.pavement_obstruction_reach"]
          convention := "lane keeping: a vehicle is as nearly as practicable within its lane where its body reaches into a neighbouring lane by no more than p.lane_intrusion_tolerance plus the amount by which its own width (kin.extent) exceeds its lane's width (st.lane_width), so the allowance grows with how much wider than the lane the vehicle is; a reach beyond that allowance is not practicable keeping only where it lasts no longer than p.lane_change_time (the straddle of a lane change, which subsection 1(b) governs), or where an obstruction overlapping the vehicle's lane (st.obstruction) lies within p.pavement_obstruction_reach of its body (st.region_geometry), or a road user at rest lies in its path ahead within that reach (drv.interaction.in_path_ahead, drv.motion.at_rest, rel.surface_gap), so that leaving the lane is needed to pass it"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "s5"
          why := "an obstruction makes leaving the lane practicable-excused where it lies within p.pavement_obstruction_reach of the vehicle's body; whether it overlaps the vehicle's own lane is not read, as no claimed name relates the geometry of two regions"
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_1a
