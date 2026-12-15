/-
  NRS_484B_307_4a_o1 — NRS-484B-307-4a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 4.
    S2 (condition): Where the signal is a green turn arrow alone
    S3 (boilerplate): (a)
    S4 (subject): Vehicular traffic
    S5 (condition): facing the signal
    S6 (obligation): may proceed only in the direction indicated by the arrow signal
    S7 (condition): so long as the arrow is illuminated
    S8 (sibling): but the traffic
    S9 (sibling): must yield the right-of-way
    S10 (sibling): to pedestrians
    S11 (sibling): lawfully within the adjacent crosswalk
    S12 (sibling): and to other traffic
    S13 (sibling): lawfully using the intersection

  Elements (span → atoms, derived):
    S2: atoms ['dev.traffic_signal'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.travel_region'], derived ['drv.position.enters_region']
    S6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    S7: atoms ['dev.traffic_signal'], derived []

  How each span is written:
    S4: `s` carries both admitted aggregates (`ru_aggregate` with each aggregate id).
    S2/S7: `green_arrow(d)` with d ∈ {left, right, u_turn} shown by a head g (a device quantified
        over kind `traffic_signal`) and none of the other indications the enumeration spells
        ("alone"), read at s's entry observation into x.
    S5: at that entry observation (`drv.position.enters_region` s x), s occupies an approach carrier
        c of x governed by g: a region of kind `lane` it occupies that enters x (`st_lane_enters`)
        and g governs (`dev_governs`), or a region of kind `travel_region` it occupies that enters x
        and g governs while s occupies no lane that enters x (the contract's guard on carriers of
        other kinds).
    S6: s leaves x at the judged observation (`drv.position.leaves_region` s x), its footprint
        having overlapped x (`rel_occupies`, x of kind `intersection`) at every observation after
        its latest entry: `since` with, after the entry, "occupies x and does not enter it again"
        (so the entry read is the latest one), or the leaving itself at the judged observation.
        The obligation re-selects x, g and d with the whole selection and compares the heading
        change since entry (`drv.motion.heading_change_since_entry` s x, step the reviewed
        acquisition parameter) with ≥ p.turn_heading_min (left), ≤ −p.turn_heading_min (right),
        ≥ p.u_turn_heading_min (u_turn), each under its own direction.
  No choice beyond the record's own narrowing was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_4a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vG : Arg := .var "g"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Every indication a traffic signal head can display, as the enumeration spells it. -/
def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def allIndications : List String :=
  ["circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"]
  ++ (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun k =>
        arrowDirs.map fun d => k ++ "(" ++ d ++ ")")

def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vG, .lit i] []

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- S2/S7: g displays green_arrow(d) and no other state. -/
def arrowAlone (d : String) : Formula :=
  let i := "green_arrow(" ++ d ++ ")"
  .and (shows i) (.not (anyOf ((allIndications.filter (· != i)).map shows)))

def occ (r : Arg) : Formula := .atom "rel_occupies" [vS, r] []
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- S5: s occupies an approach carrier c of x governed by g: lanes first; a carrier of another
    travel-region kind only where s occupies no lane that enters x. -/
def carrier (governed : Bool) : Formula :=
  let base : Formula := .and (occ vC) (.atom "st_lane_enters" [vC, vX] [])
  if governed then .and base (.atom "dev_governs" [vG, vC] []) else base
def approach : Formula :=
  .or (.existsRegion (.lit "lane") "c" (carrier true))
      (.and (.existsRegion (.lit "travel_region") "c" (carrier true))
            (.not (.existsRegion (.lit "lane") "c" (carrier false))))

/-- The selection for x, g and d: s leaves x here, overlapped x at every observation since its
    latest entry, and at that entry faced g through an approach carrier while g showed
    green_arrow(d) alone. -/
def selection (d : String) : Formula :=
  .and leavesX
    (.since (.or (.and (occ vX) (.not entersX)) leavesX)
            (.and entersX (.and approach (arrowAlone d))))

def turnDirs : List String := ["left", "right", "u_turn"]

/-- Applicability: S2 (condition): Where the signal is a green turn arrow alone; S5 (condition): facing the signal; S7 (condition): so long as the arrow is illuminated -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsDevice (.lit "traffic_signal") "g" (anyOf (turnDirs.map selection)))

/-- The heading change of s since its latest entry into x. -/
def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- Obligation: S6 (obligation): may proceed only in the direction indicated by the arrow signal -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallDevice (.lit "traffic_signal") "g"
      (.and (.implies (selection "left") (.cmp headingChange .ge pTurnHeadingMin))
        (.and (.implies (selection "right") (.cmp headingChange .le (.neg pTurnHeadingMin)))
              (.implies (selection "u_turn") (.cmp headingChange .ge pUTurnHeadingMin)))))

def rule : Rule :=
  { id := "NRS_484B_307_4a_o1"
    laws := ["NRS-484B-307-4a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_4a_o1
