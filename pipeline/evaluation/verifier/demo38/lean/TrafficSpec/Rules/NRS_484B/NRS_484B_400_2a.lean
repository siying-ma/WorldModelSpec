/-
  NRS_484B_400_2a — NRS-484B-400-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    i1 (subject): If the driver of a vehicle
    i2 (trigger): intends to turn
    i3 (trigger): at an intersection
    i4 (boilerplate): and:
    i5 (condition): Both intersecting highways are two-directional:
    i6 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof.

  Elements (span → atoms, derived):
    i1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    i3: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    i5: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway', 'st.intersection'], derived []
    i6: atoms ['st.lane', 'st.lane_adjacency', 'rel.occupies', 'st.lane_enters'], derived []

  How each span is written:
    i1  `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    i3  an intersection I (quantifier of kind `intersection`) that ego enters
        (`drv_position_enters_region ego I`) at the judged observation.
    i2  `int.left_turn` of ego at I, read at the observation before the entry. The language has no
        "previous observation" operator; at an entry observation (ego occupies I now and did not at
        the observation before) `rises (occupies ego I ∨ ¬ψ)` is exactly ψ at the observation
        before: now the disjunction holds through the occupancy, and before it fails iff ψ held
        there (the occupancy being false then). `atPrev` below writes this; it is only ever
        conjoined with, or guarded by, the entry.
    i5  every highway h I lies on (`st_on_way I h`) has no median or divider and no one-way roadway
        lying on it (`st_on_way m h`, `st_on_way w h`).
    i6  at the observation before the entry (`atPrev`): every lane c entering I (`st_lane_enters c I`)
        that ego occupies is the leftmost lane of its direction — it has no same-direction neighbour
        on its left (`st_lane_adjacency c "left" c'` false for every lane c'; Core decides this
        false for every c' exactly where the lane's ordinal is 1, true where a left neighbour is
        recorded, unknown otherwise). The duty is defined only where ego occupies some lane entering
        I and no roadway carrier entering I (a carrier that is no lane): elsewhere (ego on no lane)
        it is unknown, as the record's obligation states, while a non-leftmost lane still violates.
        The selection of I (entry, declared intention, two-directional highways) is written again in
        the obligation, which quantifies over every intersection so selected.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2a

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

def zeroMetres : Term := .lit Q.zero .metre

def vI : Arg := .var "I"

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Ego occupies the intersection `I`. -/
def inI : Formula := .atom "rel_occupies" [vEgo, vI] []

/-- ψ at the observation before an entry of ego into `I`: at an observation where ego occupies `I`
    and did not at the one before, `rises (inI ∨ ¬ψ)` is ψ at the one before. -/
def atPrev (ψ : Formula) : Formula := .rises (.or inI (.not ψ))

/-- i3: ego enters the intersection `I`. -/
def entersI : Formula := .derived "drv_position_enters_region" [vEgo, vI] []

/-- i2: ego declared, at the observation before the entry, to intend a left turn at `I`. -/
def intendsLeftI : Formula := atPrev (.intent "int.left_turn" vEgo vI)

/-- i5: every highway `I` lies on is two-directional: no median or divider, no one-way roadway lies on it. -/
def twoDirectional : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [vI, .var "h"] [])
      (.and
        (.not (.existsRegion (.lit "median_or_divider") "m" (.atom "st_on_way" [.var "m", .var "h"] [])))
        (.not (.existsRegion (.lit "one_way_roadway") "w" (.atom "st_on_way" [.var "w", .var "h"] [])))))

/-- The record's whole selection of the intersection `I`. -/
def selectsI : Formula := .and entersI (.and intendsLeftI twoDirectional)

/-- Carrier `c` enters `I` and ego occupies it. -/
def approachVia (c : String) : Formula :=
  .and (.atom "st_lane_enters" [.var c, vI] []) (.atom "rel_occupies" [vEgo, .var c] [])

/-- Lane `c` is the leftmost lane of its direction: no lane is its left neighbour. -/
def leftmost (c : String) : Formula :=
  .forallRegion (.lit "lane") "c2" (.not (.atom "st_lane_adjacency" [.var c, .lit "left", .var "c2"] []))

/-- i6 at one observation: every lane entering `I` that ego occupies is leftmost; defined where ego
    occupies a lane entering `I` and no roadway carrier entering it. -/
def approachDuty : Formula :=
  .and
    (.forallRegion (.lit "lane") "c" (.implies (approachVia "c") (leftmost "c")))
    (.definedWhen
      (.and (.existsRegion (.lit "lane") "c" (approachVia "c"))
            (.not (.existsRegion (.lit "roadway") "rw" (approachVia "rw"))))
      .tt)

/-- Applicability: i2 (trigger): intends to turn; i3 (trigger): at an intersection; i5 (condition): Both intersecting highways are two-directional: -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "I" selectsI

/-- Obligation: i6 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "I" (.implies selectsI (atPrev approachDuty))

def rule : Rule :=
  { id := "NRS_484B_400_2a"
    laws := ["NRS-484B-400-2a"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_400_2a
