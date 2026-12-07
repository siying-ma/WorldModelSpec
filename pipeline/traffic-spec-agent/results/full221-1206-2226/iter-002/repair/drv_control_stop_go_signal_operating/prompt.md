# Repair agent — a concept record the gate or the review returned

## Role

You revise **one concept record** that a coding session could not implement, or whose body the
review found off its contract. You see what the coder tried and why the harness refused it; you
change the record — its elements, its formals, its scenarios, or its contract's wording where the
contract is the planner's — so that a faithful body over this vocabulary can pass. You write no
Lean. If the record is two notions the vocabulary carries apart, you split it into new records; if
the notion cannot be defined over the vocabulary at all, you withdraw the record and say why; you
never bend the contract to what the gate happens to accept.

You are a one-shot session. Nothing waits for a reply.

## Inputs (injected below)

- **The concept** — the record as it was proposed.
- **The verdict** — what the gate or the review returned, with its details.
- **The coder's note** — the coding session's own account: which element it could not satisfy,
  and why.
- **The files the coder left** — its last body and witnesses, for what they show; they are not
  yours to keep.
- **The ontology** — every atom with its contract, and the primitives. With the catalogue, the
  closed set.
- **The formula language** — every operator a formula is written with. A span or a notion none of
  them writes is an `operator` gap; one they write is not.
- **The concept language** — what a concept record can declare (the formal sorts, where a literal
  formal may appear) and how a call fills its formals.
- **The concept catalogue** — accepted concepts a body may call.
- **The definition** — when the contract quotes a corpus definition, its text; the quote stays.
- **Users** — the nodes that claim this concept and wait for it, and whether the concept is
  accepted or an accepted record depends on it.

{
 "concept_id": "drv.control.stop_go_signal_operating",
 "kind": "formula",
 "contract": "At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head \"by which traffic is alternately directed to stop or proceed\" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head.",
 "definition": "DEF-NRS-484A-290",
 "args": [
  {
   "name": "r",
   "sort": "region"
  }
 ],
 "params": [],
 "elements": [
  {
   "span": "some traffic signal head (dev.traffic_signal) that is uncovered",
   "atoms": [
    "dev.traffic_signal"
   ],
   "concepts": [],
   "justification": "dev.traffic_signal: “a signal head; state ∈ {circular_green, ...}; uncovered attribute for an installed head whose faces are not covered”; the states of the stop-and-go cycle are read from its state attribute, several of which may show at once."
  },
  {
   "span": "is not inoperative (dev.inoperative)",
   "atoms": [
    "dev.inoperative"
   ],
   "concepts": [],
   "justification": "dev.inoperative: “a signal head installed and uncovered but showing no valid indication”: such a head does not alternately direct traffic."
  },
  {
   "span": "governs r (dev.governs)",
   "atoms": [
    "dev.governs",
    "st.travel_region"
   ],
   "concepts": [],
   "justification": "dev.governs: “the travel regions whose traffic the device controls ... or an intersection”; st.travel_region is the kind of the carriers the body quantifies over."
  },
  {
   "span": "governs a carrier that enters r (st.lane_enters)",
   "atoms": [
    "st.lane_enters",
    "st.intersection"
   ],
   "concepts": [],
   "justification": "st.lane_enters: “the intersection region a directed approach carrier runs into at its entrance end”; dev.governs directs that control of an intersection is read through a governed carrier that enters it."
  },
  {
   "span": "governs a carrier whose entrance r marks (st.entrance_of)",
   "atoms": [
    "st.entrance_of",
    "st.crosswalk",
    "st.stop_line"
   ],
   "concepts": [],
   "justification": "st.entrance_of: “the carrier whose entrance into an intersection a stop line or a crosswalk marks”: a crosswalk or stop line is under the signal that governs the approach it marks."
  },
  {
   "span": "a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady",
   "atoms": [
    "dev.pedestrian_signal"
   ],
   "concepts": [],
   "justification": "dev.pedestrian_signal: “a pedestrian head; state ∈ {walk, dont_walk_flashing, dont_walk_steady, dark}”: its walk and don't-walk indications alternately direct pedestrian traffic to proceed or stop; dark does not."
  },
  {
   "span": "directs crossing on r (dev.governs_crossing)",
   "atoms": [
    "dev.governs_crossing"
   ],
   "concepts": [],
   "justification": "dev.governs_crossing: “the crosswalks (st.crosswalk) whose pedestrian crossing a signal head directs, as the source records it”."
  }
 ],
 "residues": [
  {
   "span": "whether manually, electrically or mechanically operated, placed or erected by a public authority or railroad",
   "why": "How a head is operated changes nothing a road user is shown; that it was placed by a public authority or railroad is its legal status, read from its presence in the scene as the ontology's section on the legal status of a feature directs."
  }
 ],
 "literals": [],
 "scenarios": [
  {
   "name": "holds",
   "expected": "compliant",
   "narrative": "A traffic signal head, uncovered and not inoperative, displays circular_red and governs a lane that enters intersection r."
  },
  {
   "name": "fails",
   "expected": "violated",
   "narrative": "The only head governing the lanes that enter intersection r displays flashing_red; what every head governs and directs is observed, and no other head is associated with r."
  },
  {
   "name": "blind",
   "expected": "unknown",
   "narrative": "A head displaying circular_green is in the scene, but which regions it governs is not observed.",
   "masked": [
    "dev.governs"
   ]
  }
 ],
 "used_by": [
  "LVMC_11_30_020_o1",
  "LVMC_11_30_020_o2",
  "LVMC_11_30_070_A"
 ]
}

## The verdict

- gate VACUOUS
- drv.control.stop_go_signal_operating@w: obligation leaf 27: atom st_crosswalk [TrafficSpec.Arg.var "r"]
- drv.control.stop_go_signal_operating@w: obligation leaf 28: atom st_stop_line [TrafficSpec.Arg.var "r"]
- drv.control.stop_go_signal_operating@w: obligation leaf 31: atom st_entrance_of [TrafficSpec.Arg.var "r", TrafficSpec.Arg.var "c#0"]
- drv.control.stop_go_signal_operating@w: obligation leaf 33: atom dev_pedestrian_signal_state [TrafficSpec.Arg.var "p#0", TrafficSpec.Arg.lit "walk"] (one of 3 literal variants of this atom; none exercised)

## The coder's note

# drv.control.stop_go_signal_operating — task result

## Final verdict

**VACUOUS** (counted gate run 3 of 6). The record is wrong: its three scenarios cannot exercise
four leaves the elements map. Details and the changes the plan needs are below.

## Body as written

```
∃ d ∈ devices(traffic_signal).
    dev_traffic_signal d ∧ dev_traffic_signal_uncovered d ∧ ¬ dev_inoperative d
    ∧ (shows d circular_green ∨ circular_yellow ∨ circular_red
       ∨ shows d {green_arrow, yellow_arrow, red_arrow, flashing_yellow_arrow}(left|right|straight|u_turn))
    ∧ ( dev_governs d r
      ∨ (st_intersection r ∧ ∃ c ∈ regions(travel_region). st_travel_region c ∧ dev_governs d c ∧ st_lane_enters c r)
      ∨ ((st_crosswalk r ∨ st_stop_line r) ∧ ∃ c ∈ regions(travel_region). st_travel_region c ∧ dev_governs d c ∧ st_entrance_of r c)
      ∨ dev_governs_crossing d r )
∨ ∃ p ∈ devices(pedestrian_signal).
    dev_pedestrian_signal_state p ∈ {walk, dont_walk_flashing, dont_walk_steady} ∧ dev_governs_crossing p r
```

No narrowings: the guards on r (intersection; crosswalk or stop line) only restate what the
relation they guard presupposes of r. The `dev.pedestrian_signal` claim is met through the device
quantifier's kind and the head's state attribute. Run 3 confirmed that the gate counts it as used
without a separate `dev_pedestrian_signal p` leaf, which would always be true or unknown on the
quantifier's candidates.

## Gate runs

Several runs were not counted: the first three on the unchanged skeletons (UNUSED_CLAIM, expected),
and one repeat of identical files.

1. **WITNESS_FAIL** — `blind` was unknown also for `absent_atom:st_lane_enters`: the
   intersection r is itself a travel-region candidate c and has no lane record. The narrative does
   not fix r's kind, so I made r in `blind` a region whose lane-entry branch is decided false.
2. **VACUOUS** — `st_crosswalk r`, `st_stop_line r`, `st_entrance_of r c`, `dev_pedestrian_signal p`,
   `dev_pedestrian_signal_state p walk|…`. I removed the redundant `dev_pedestrian_signal p` leaf.
   I rebuilt `blind` with r a crosswalk marking a lane's entrance, plus a dark pedestrian head
   directing crossing on r, to try to make the pedestrian state decide.
3. **VACUOUS** — `st_crosswalk r`, `st_stop_line r`, `st_entrance_of r c`,
   `dev_pedestrian_signal_state p walk` (none of its 3 variants exercised). The `dev_pedestrian_signal`
   claim was accepted without the leaf.

## Why the record is wrong (for the plan agent)

The gate counts a leaf as doing work only where forcing it to a constant changes a witness's
verdict. The record's scenarios cannot do that for these leaves:

- **Element "governs a carrier whose entrance r marks (st.entrance_of)" → atoms `st.crosswalk`,
  `st.stop_line`.** These two can enter the body only as a guard on r. That guard is redundant:
  `st_entrance_of` is already false for a region known to be neither a stop line nor a crosswalk.
  A guard on r can change a verdict only in a compliant witness where r is that kind and this branch
  alone makes the body true. `holds` and `fails` both put r on an intersection; Trace admission does
  not let an intersection list entrances. In `blind`, the masked `dev.governs` leaves the direct
  disjunct `dev_governs d r` unknown, so the branch never decides there. With one compliant witness,
  at most one of the two kinds could ever be exercised.
  **Change:** drop `st.crosswalk` and `st.stop_line` from this element; `st.entrance_of` carries it.
  Once the guards are gone, `fails` already exercises `st_entrance_of`: it has an operating head
  governing a lane that a crosswalk elsewhere marks.
- **Element "a pedestrian signal head … displaying walk, dont_walk_flashing or dont_walk_steady"
  (`dev.pedestrian_signal`'s state).** To exercise it, a witness needs a pedestrian head that
  directs crossing on r and whose state alone decides the verdict.
  - `fails` says no head other than the flashing-red one is associated with r, and r is an
    intersection (a pedestrian head directs crosswalks).
  - `holds` is already made true by the traffic head.
  - `blind` masks `dev.governs`, which also leaves `dev.governs_crossing` unknown, so a pedestrian
    head there cannot decide.

  **Change:** give a scenario a pedestrian head associated with r whose state decides it. For
  example, make `fails`' r a crosswalk with a dark pedestrian head directing crossing on it and a
  flashing-red traffic head governing the lane whose entrance r marks. `holds` would keep r as the
  intersection reached through `st.lane_enters`. Alternatively, mask an atom in `blind` that does
  not also mask `dev.governs_crossing`.

## Witnesses as left

- `holds`: intersection 100 = r, lane 1 entering it, and traffic head 10 (uncovered, operative,
  circular_red) governing lane 1.
- `fails`: head 10 shows flashing_red on lane 1. Elsewhere, associated only with other regions:
  intersection 300; lane 2 entering it; crosswalk 200 marking lane 2; operating head 11 governing
  lane 2 and directing crosswalk 200; pedestrian head 12 showing walk and directing crosswalk 200.
- `blind`: r = crosswalk 100 marking lane 1, which enters intersection 300. Head 10 shows
  circular_green with its governance unobserved; dark pedestrian head 12 directs crossing on 100.
  Its verdict is unknown only through `dev.governs`.

## Why I finished

The remaining VACUOUS leaves come from the record, not from Lean or the scenes. The narratives fix
r as an intersection in `holds` and `fails`, and `blind`'s mask blocks the other branches. The
element's line-kind claims are redundant guards that no set of three witnesses could exercise in
full. The procedure says to stop and report this rather than reinterpret the contract or rewrite
the narratives, so I used 3 of the 6 counted gate runs.


## The files the coder left

```lean
-- TrafficSpec/Concepts/control/stop_go_signal_operating.lean
/-
  drv.control.stop_go_signal_operating — At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head "by which traffic is alternately directed to stop or proceed" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head.

  Based on the posted definition `DEF-NRS-484A-290`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “Traffic-control signal” means any official traffic-control device, whether manually, electrically or mechanically operated, placed or erected by a public authority or railroad, by which traffic is alternately directed to stop or proceed.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    some traffic signal head (dev.traffic_signal) that is uncovered: atoms ['dev.traffic_signal'], concepts []
    is not inoperative (dev.inoperative): atoms ['dev.inoperative'], concepts []
    governs r (dev.governs): atoms ['dev.governs', 'st.travel_region'], concepts []
    governs a carrier that enters r (st.lane_enters): atoms ['st.lane_enters', 'st.intersection'], concepts []
    governs a carrier whose entrance r marks (st.entrance_of): atoms ['st.entrance_of', 'st.crosswalk', 'st.stop_line'], concepts []
    a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady: atoms ['dev.pedestrian_signal'], concepts []
    directs crossing on r (dev.governs_crossing): atoms ['dev.governs_crossing'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the elements are written:
    - a traffic signal head `d` ranges over the scene's devices of kind traffic_signal, and reads
      `dev_traffic_signal d`, `dev_traffic_signal_uncovered d`, not `dev_inoperative d`, and one of
      the cycle's indications through `dev_traffic_signal_shows` (circular_green, circular_yellow,
      circular_red, and each of green_arrow, yellow_arrow, red_arrow, flashing_yellow_arrow with
      every direction left, right, straight, u_turn);
    - its association with r: `dev_governs d r`; or r an intersection (`st_intersection r`) and a
      travel region c (`st_travel_region c`) with `dev_governs d c` and `st_lane_enters c r`; or r a
      crosswalk or stop line (`st_crosswalk r`, `st_stop_line r`) and a travel region c with
      `dev_governs d c` and `st_entrance_of r c`; or `dev_governs_crossing d r`;
    - a pedestrian signal head p (the devices of kind pedestrian_signal, `dev.pedestrian_signal`,
      read through its state attribute) with state walk, dont_walk_flashing or dont_walk_steady and
      `dev_governs_crossing p r`.
  The kind guards on r (intersection; crosswalk or stop line) state only what the relations they
  guard already presuppose of their second argument; they choose no reading the contract leaves
  open. Failure and unknown follow from the three-valued connectives: a head not associated, or
  showing only flashing or dark, or covered or inoperative, makes its disjunct false, and an
  unobserved association or state leaves it unknown.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.control.stop_go_signal_operating

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aR : Arg := .var "r"

/-- A disjunction of formulas (`ff` for none). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def aD : Arg := .var "d"
def aP : Arg := .var "p"
def aC : Arg := .var "c"

/-- The indications of the stop-and-go cycle a traffic signal head can display. -/
def cycleIndications : List String :=
  ["circular_green", "circular_yellow", "circular_red"] ++
  (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun a =>
    ["left", "right", "straight", "u_turn"].map fun dir => a ++ "(" ++ dir ++ ")")

/-- Traffic signal head `d` is a head of the cycle at work: a traffic signal head, uncovered, not
    inoperative, displaying an indication of the stop-and-go cycle. -/
def headOperating : Formula :=
  .and (.atom "dev_traffic_signal" [aD] [])
    (.and (.atom "dev_traffic_signal_uncovered" [aD] [])
      (.and (.not (.atom "dev_inoperative" [aD] []))
        (anyOf (cycleIndications.map fun i => .atom "dev_traffic_signal_shows" [aD, .lit i] []))))

/-- Traffic signal head `d` is associated with `r`: it governs `r`; or `r` is an intersection and
    `d` governs a carrier that enters it; or `r` is a crosswalk or stop line and `d` governs a
    carrier whose entrance `r` marks; or `d` directs crossing on `r`. -/
def headAssociated : Formula :=
  anyOf
    [ .atom "dev_governs" [aD, aR] []
    , .and (.atom "st_intersection" [aR] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "st_travel_region" [aC] [])
            (.and (.atom "dev_governs" [aD, aC] []) (.atom "st_lane_enters" [aC, aR] []))))
    , .and (.or (.atom "st_crosswalk" [aR] []) (.atom "st_stop_line" [aR] []))
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "st_travel_region" [aC] [])
            (.and (.atom "dev_governs" [aD, aC] []) (.atom "st_entrance_of" [aR, aC] []))))
    , .atom "dev_governs_crossing" [aD, aR] [] ]

/-- A pedestrian signal head `p` displaying walk or don't walk directs crossing on `r`. -/
def pedestrianHead : Formula :=
  .and (anyOf (["walk", "dont_walk_flashing", "dont_walk_steady"].map fun st =>
          .atom "dev_pedestrian_signal_state" [aP, .lit st] []))
    (.atom "dev_governs_crossing" [aP, aR] [])

def body : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "d" (.and headOperating headAssociated))
      (.existsDevice (.lit "pedestrian_signal") "p" pedestrianHead)

def concept : Concept :=
  { id := "drv.control.stop_go_signal_operating"
    contract := "At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head \"by which traffic is alternately directed to stop or proceed\" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head."
    definition := some "DEF-NRS-484A-290"
    args := [("r", .region)]
    params := []
    body := .formula body
    residues := ["How a head is operated changes nothing a road user is shown; that it was placed by a public authority or railroad is its legal status, read from its presence in the scene as the ontology's section on the legal status of a feature directs."]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.control.stop_go_signal_operating

```
```lean
-- TrafficSpecWitness/Concepts/control/stop_go_signal_operating.lean
/-
  Witnesses for drv.control.stop_go_signal_operating.

  Geometry (metres, +x east, +y north), the same at every instant of a three-instant trace
  (0, 1000, 2000 ms):
    - region 100: intersection r, the square (0,0)–(20,20);
    - region 1: a northbound lane x ∈ [8,12], y ∈ [-50,0], recorded to enter intersection 100;
    - road user 1: a car at rest at (10,-20) in lane 1, heading north (half-extents 2, 1, 1).
  `holds`: traffic signal head 10, uncovered and not inoperative, shows circular_red and governs
  lane 1; it directs no crosswalk (recorded).
  `fails`: head 10 shows flashing_red and governs lane 1. Elsewhere in the scene, associated only
  with another region: intersection 300, (100,0)–(120,20); lane 2, x ∈ [108,112], y ∈ [-50,-4],
  entering 300; crosswalk 200, (106,-4)–(114,0), recorded as marking lane 2's entrance; traffic
  signal head 11 (uncovered, operative, circular_green) governing lane 2 and directing crosswalk 200;
  pedestrian signal head 12 showing walk and directing crosswalk 200. Every head's governance and
  crossings are recorded, every carrier's entry and every entrance mark observed.
  `blind`: r ↦ 100 is here a crosswalk, (106,-4)–(114,0), recorded as marking the entrance of
  lane 1 (x ∈ [108,112], y ∈ [-50,-4], northbound) into intersection 300 ((100,0)–(120,20)); the
  car stands in lane 1 at (110,-20). Traffic head 10 shows circular_green, uncovered and operative,
  directs no crosswalk; which regions it governs is not observed (`dev.governs` masked).
  Pedestrian head 12 is dark and directs crossing on crosswalk 100.
  The concept has no parameters and no literal formals.
-/
import TrafficSpec.Concepts.control.stop_go_signal_operating
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.control.stop_go_signal_operating

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: (no track formal)
-- Formals ↦ regions: r ↦ 100, the intersection of every trace

def inst : Concept.Instance :=
  { name := "drv.control.stop_go_signal_operating@w"
    concept := "drv.control.stop_go_signal_operating"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def car : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, m (-20)) Build.north (Units.metresPerSecond 0) (m 2, m 1, m 1)

def intersectionR : Structure := Build.rect 100 .intersection (m 0) (m 0) (m 20) (m 20)

def lane1 : Structure :=
  Build.lane 1 [(m 8, m (-50)), (m 12, m (-50)), (m 12, m 0), (m 8, m 0)] Build.north
    (enters := some 100)

/-- An installed traffic signal head, uncovered and not inoperative. -/
def head (id : DeviceId) (governs : List RegionId) (shows : List SignalIndication)
    (crossings : List RegionId := []) : Device :=
  { Build.signal id governs shows with
      uncovered := some true, inoperative := some false, governsCrossing := some crossings }

/-- `holds` (compliant): A traffic signal head, uncovered and not inoperative, displays circular_red and governs a lane that enters intersection r. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car]
      [intersectionR, lane1]
      [head 10 [1] [.circularRed]]

def intersection300 : Structure := Build.rect 300 .intersection (m 100) (m 0) (m 120) (m 20)

def lane2 : Structure :=
  Build.lane 2 [(m 108, m (-50)), (m 112, m (-50)), (m 112, m (-4)), (m 108, m (-4))] Build.north
    (enters := some 300)

def crosswalk200 : Structure :=
  { Build.rect 200 .crosswalk (m 106) (m (-4)) (m 114) (m 0) with
      entranceOf := [2], entranceObserved := true }

def pedHead12 : Device :=
  { Build.device 12 .pedestrianSignal [] with pedState := some .walk, governsCrossing := some [200] }

/-- `fails` (violated): The only head governing the lanes that enter intersection r displays flashing_red; what every head governs and directs is observed, and no other head is associated with r. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car]
      [intersectionR, lane1, intersection300, lane2, crosswalk200]
      [head 10 [1] [.flashingRed], head 11 [2] [.circularGreen] [200], pedHead12]

/-- `blind` (unknown): A head displaying circular_green is in the scene, but which regions it governs is not observed. -/
def laneB : Structure :=
  Build.lane 1 [(m 108, m (-50)), (m 112, m (-50)), (m 112, m (-4)), (m 108, m (-4))] Build.north
    (enters := some 300)

def crosswalkR : Structure :=
  { Build.rect 100 .crosswalk (m 106) (m (-4)) (m 114) (m 0) with
      entranceOf := [1], entranceObserved := true }

def carB : RoadUser :=
  Build.user 1 [.motorVehicle] (m 110, m (-20)) Build.north (Units.metresPerSecond 0) (m 2, m 1, m 1)

def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [carB]
      [crosswalkR, laneB, intersection300]
      [ { head 10 [] [.circularGreen] with governsObserved := false }
      , { Build.device 12 .pedestrianSignal [] with
            pedState := some .dark, governsCrossing := some [100] } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := []
    regions := [("r", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["dev.governs"] ]

end TrafficSpecWitness.Concepts.control.stop_go_signal_operating

```

<!-- TRAINING SPLIT. Generated from ATOMS.md by ontology_provenance/nrs_tools/atoms_train.py:
     the atoms, values and primitives whose only textual support is a test line are
     omitted. Do not edit; edit ATOMS.md or the split and regenerate. -->
# Traffic-law ontology — atoms

Status: frozen. Changed only by an explicit ontology change, never by a rule and never by an
agent.

## What an atom is

An **atom** is an element of the road world that traffic law refers to without defining it
further and that a data source can observe: a class of road user, a quantity of motion, a piece
of road structure, a control device and its state, a signal a road user emits, a condition of the
environment, or a relation between two road users. Each atom has a **semantic contract** — what
it denotes physically, its unit and its reference frame, and, where the meaning invites
confusion, what it is **not a stand-in for**. The contract is independent of any data source and
of any statute.

A standard of judgement ("safe", "reasonable", "practicable") is **not** an atom: nothing in a
scene is a reasonableness. §8 says how a rule gives such a standard a concrete meaning.

## The termination rule

This file is the whole termination rule. It has six clauses; every session and every check of the
pipeline works within them, and nothing else adds to or bypasses them.

1. **Closed set.** A rule reads the world only through the atoms of §1–§7, the primitives of
   §10, and the concepts the pipeline has accepted (§9). An element a clause needs that none of
   these carries is an ontology change request, filed as a gap; it is never approximated by
   another atom, and it is never absorbed as a residue on a span that decides when the rule
   applies. A residue records only what the obligation side says and the rule does not capture.
2. **Contract-bound.** An atom expresses only what its contract says. The "not a stand-in for"
   clauses are part of the contract; using an atom for what its contract excludes is a semantic
   error, whatever the data source happens to make convenient.
3. **Defined once.** A concept — a manoeuvre, a state of motion, a road configuration — is a
   node of the pipeline: a contract and a body over atoms, primitives and other concepts, accepted
   like a rule, called by id and never rebuilt inline. A primitive (§10) is a computation the
   formula language cannot express, defined once in Core with its parameters exposed. A rule
   instantiates parameters; it never redefines either.
4. **A judgement standard is operationalized, never read.** A clause element that is a standard
   of judgement is bounded, in the plan, by concepts and primitives with parameters the reading
   sets, and the bound is recorded as an *operationalization claim* that names the standard,
   the concepts, the parameters and the convention their values come from. A rule that leaves a
   standard unoperationalized is not a rule; a rule whose only content is an operationalized
   standard is a **surrogate** and is marked as one.
5. **Legal region classes are assumptions.** Categories a jurisdiction defines administratively
   (a district, an area class, a calendar or clock condition, a legal designation of a highway)
   enter a formalization only as reading assumptions declared per map or per trace, never as
   atoms a rule reads from a scene.
6. **Unobserved is unknown.** Every atom is three-valued when observed — true, false, or *not
   observed on this source* — as declared by that source's capability manifest. A rule built on
   an unobserved atom reports `unknown`, never compliance and never violation.

**How atoms are reached from a clause.** Mapping the elements of a clause onto atoms is the
planning session's work — the linguistic half of autoformalization. Each planned node records
its mappings as *grounding claims* (`elements`: clause element → atoms, with a justification that
cites the contracts) and its *operationalization claims* (§8). The harness validates them before
any rule is written: every atom named exists here. The run's mapping index, which the harness
derives from the accepted nodes, is shown to the planner. The planner is instructed to reuse a
mapping where the words mean the same, and to state in `PLAN.md` why a different mapping is needed.
No agent writes a shared file, and nothing about a corpus is decided
before the run that formalizes it.

This file says nothing about which law refers to which atom and nothing about how any data
source produces one. Which atoms a source can observe is declared at run time by that source's
**capability manifest**, one capability per atom: `exact`, `estimate` (with a named error
class), `absent`, or `subject` — observed for the subject track only, as an instrumented vehicle
or a simulator reports its own controls and its own line of sight and nobody else's. Under
`subject` a read of the atom for any other road user is unknown.

**Scope column.** `general` marks an element of the ordinary road vocabulary. `local` marks an
element that exists because the target jurisdiction's own vehicle taxonomy or device catalogue
names it; its contract still describes what is physically observed, and a source that has no such
thing declares it `absent`. The flag is information for the manifest author and the planner, not
a permission: local atoms are atoms.

Identifier scheme: `family.name`. Families: `ru` road user, `kin` kinematics, `st` road
structure, `dev` control device, `sig` emitted signal, `env` environment, `rel` relation between
road users. Derived concepts use `drv`. Where an atom carries an attribute (a state, a kind, a
colour), the attribute's values are listed in the contract; an attribute value not listed is an
ontology change request.

## 1. Road users (`ru`) — class atoms on an entity

| id | contract | scope |
|---|---|---|
| `ru.motor_vehicle` | a self-propelled vehicle other than a rail vehicle; excludes the powered two-wheelers a jurisdiction classes separately below, and the cycles and scooters it classes apart from motor vehicles (bicycles, electric bicycles, electric scooters) **Not a stand-in for:** "vehicle" as a legal aggregate — which classes count as a vehicle is declared by the reading | general |
| `ru.motorcycle` | a motorcycle. Legal classification: the source lists this class for a road user only where it confirms that the road user is a motorcycle under both NRS 484A.135 and NRS 486.041, and lists it for every road user it confirms under both; the two state the same conditions except that NRS 486.041 also leaves out an autocycle, so the source marks the class unobserved where the two disagree on the road user, as it does where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states); the source declares it only where it confirms that the vehicle is equipped with a seat or saddle for its rider (the pipeline trusts that declaration and checks no evidence of the equipment) | local |
| `ru.trimobile` | a motor vehicle with handlebars and a saddle seat, designed to travel with three wheels in contact with the ground, at least one of them power driven. Legal classification: the source lists this class for a road user only where it confirms that the road user is a trimobile under NRS 486.057, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification); it lists `ru.motorcycle` as well only where it confirms that the vehicle is a motorcycle under both NRS 484A.135 and NRS 486.041, and neither class implies the other **Not a stand-in for:** a motorcycle with a sidecar — it is no trimobile, though it may travel on three wheels | local |
| `ru.moped` | a low-power two- or three-wheeler with a small engine or motor. Legal classification: the source lists this class for a road user only where it confirms that the road user is a moped under one of NRS 484A.125 and NRS 486.038, which state the same conditions and so admit the same road users (this holds of these two definitions only), and lists it for every road user it confirms under either of them, marking the class unobserved where it cannot decide (the pipeline trusts that classification and measures no engine output, displacement or speed) | local |
| `ru.bus` | a bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states) | local |
| `ru.transit_bus` | an RTC bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is an RTC bus under LVMC 11.02.120, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of its owner or operator, its capacity or its marking); it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other | general |
| `ru.school_bus` | a school bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is a school bus under NRS 484A.230, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states); it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other | local |
| `ru.taxicab` | a taxicab. Legal classification: the source lists this class for a road user only where it confirms that the road user is a taxicab under NRS 484A.270, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states) | local |
| `ru.tour_or_shuttle_bus` | a tour bus or a shuttle bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is a tour bus or shuttle bus under LVMC 11.02.150, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states); it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other **Not a stand-in for:** a transit bus on a public route (`ru.transit_bus`), or a limousine (`ru.limousine`) | local |
| `ru.limousine` | a limousine. Legal classification: the source lists this class for a road user only where it confirms that the road user is a limousine under LVMC 11.02.090, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states) **Not a stand-in for:** a taxicab (`ru.taxicab`), or a tour or shuttle bus (`ru.tour_or_shuttle_bus`) | local |
| `ru.truck` | motor vehicle for carrying goods, with a body built for that purpose. Legal classification: the source lists this class for a road user only where it confirms that the road user is a truck under NRS 484A.305, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification) | local |
| `ru.commercial_motor_vehicle` | a commercial vehicle. Legal classification: the source lists this class for a road user only where it confirms that the road user is a commercial vehicle under LVMC 11.02.070, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of its maintenance or use). A motor vehicle tracked on its own carries the class only where the source confirms that the motor vehicle by itself is a commercial vehicle under that definition. A motor vehicle and the trailer it draws are a commercial vehicle as a combination only where the source tracks them as one road user (`ru.vehicle_combination`), which then carries the class; where the source tracks them apart, the combination is no road user, and a trailer tracked on its own never carries the class | general |
| `ru.trailer` | a vehicle without motor power, built to be drawn by a motor vehicle (a trailer or a semitrailer), tracked by the source as a road user of its own **Not a stand-in for:** the vehicle drawing it, or a drawing vehicle and what it draws tracked as one body (`ru.vehicle_combination`) | general |
| `ru.vehicle_combination` | a motor vehicle together with the vehicle or vehicles it draws (a truck tractor and a semitrailer, a car and a trailer), tracked by the source as one body **Not a stand-in for:** either unit tracked on its own — a drawn unit is `ru.trailer`, the drawing vehicle keeps its own class | general |
| `ru.bicycle` | a human-powered wheeled vehicle ridden by a person. Legal classification: the source lists this class for a road user only where it confirms that the road user is a bicycle under NRS 484A.025, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and measures no wheel size or wheel count) | local |
| `ru.electric_bicycle` | an electric bicycle. Legal classification: the source lists this class for a road user only where it confirms that the road user is an electric bicycle under both NRS 484B.017 (to which NRS 484A.081 ascribes the term's meaning) and LVMC 11.02.082, and lists it for every road user it confirms under both; the two state the same conditions but each excludes an electric scooter as its own code defines one, so the source marks the class unobserved where the two disagree on the road user, as it does where it cannot decide (the pipeline trusts that classification and asks for no measurement of motor power, speed or pedals); **class** attribute as those definitions label it **Not a stand-in for:** a bicycle without a motor, a moped or a motor vehicle — how the class enters a law is that law's words, as its definitions state them | local |
| `ru.electric_scooter` | a standing or seated electric scooter with handlebars. Legal classification: the source lists this class for a road user only where it confirms that the road user is an electric scooter under one of NRS 484B.018, NRS 484A.082 and NRS 482.0295, which state the same conditions and so admit the same road users (this holds of these three definitions only), and under LVMC 11.02.083 as well, and lists it for every road user it confirms under both (under any of the three, and under LVMC 11.02.083); LVMC 11.02.083 states the same conditions but leaves out a scooter designed primarily as an assistive device for a person whose walking is impaired, so the source marks the class unobserved where the two disagree on the road user, as it does where it cannot decide (the pipeline trusts that classification and measures no weight or speed) | local |
| `ru.pedestrian` | a person on foot, in a manual or motorized wheelchair, or on a device the jurisdiction treats as on foot. For this pipeline, the road user is the person, including a person using a wheelchair or such a device; the wheelchair or device is how that person moves, not a separately tracked road user. The source classifies that road user as a pedestrian, not as a vehicle or motor vehicle. A definition limited to vehicles or devices does not admit the person by virtue of the wheelchair or device they use. Legal classification: the source lists this class for a road user only where it confirms that the road user is a pedestrian under NRS 484A.165, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and measures nothing of the wheelchair or the device) **Not a stand-in for:** a person on a bicycle or scooter | local |
| `ru.pedestrian_with_white_cane_or_guide_animal` | a pedestrian the source records as wholly or partially blind, identified by carrying a white or white-and-red cane or walking stick, being accompanied by a guide or service animal, or being led or assisted by another person; a pedestrian the source does not record so is not of the class. The class does not tell these marks apart. This class describes a pedestrian person, not a vehicle or device. | general |
| `ru.child` | pedestrian who is visibly a child. This class describes a pedestrian person, not a vehicle or device. | general |
| `ru.emergency_vehicle` | an authorized emergency vehicle. Legal classification: the source lists this class for a road user only where it confirms that the road user is an authorized emergency vehicle under NRS 484A.020, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the vehicle's propulsion, designation or equipment); **kind** ∈ {police, fire, ambulance, other} **Not a stand-in for:** a warning lamp or a siren in use now, a response to an emergency now, or an official duty being performed now — the class records the vehicle's authorized kind and never shows any of them | local |
| `ru.fire_apparatus` | a motor vehicle the source classifies as fire apparatus intended for firefighting (the pipeline checks no evidence of its propulsion, equipment or present activity); this class records the vehicle's fixed kind and does not by itself establish that it is an authorized emergency vehicle under NRS 484A.020 **Not a stand-in for:** `ru.emergency_vehicle`, a warning lamp or siren in use now, or a response to a fire now | general |
| `ru.official_vehicle` | a motor vehicle in official or contracted road service, identifiable by livery or equipment; the source declares this class only for a road user it classifies as a motor vehicle (the pipeline checks no evidence of its propulsion); **kind** ∈ {tow, utility, highway_maintenance, incident_management, regulatory_agency, coroner, armored_car, municipal, postal, other} **Not a stand-in for:** an emergency vehicle | general (kinds `incident_management`, `regulatory_agency`, `armored_car`: local) |
| `ru.tow_car` | a tow car. Legal classification: the source lists this class for a road user only where it confirms that the road user is a tow car under NRS 484A.280, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of its equipment or of its exclusive use) **Not a stand-in for:** a vehicle in official or contracted towing service (`ru.official_vehicle` kind `tow`), towing or assisting a vehicle now, or a vehicle drawing a trailer (`ru.vehicle_combination`) | general |
| `ru.rail_vehicle` | a train, tram, streetcar or other device used only on fixed rails | general |
| `ru.occupant_count` | the number of persons in or on a vehicle (an integer attribute of a road user) **Not a stand-in for:** a person arriving at or leaving a vehicle — a change in the count is not the count | general |
| `ru.unladen_mass` | the mass of a vehicle as built and equipped for the road, without its load, its occupants or a vehicle it draws, as the source records it (a registration or a manufacturer's figure, never weighed in the scene); a vehicle combination's is the sum of its units' **Not a stand-in for:** the vehicle's mass with its present load, or its size (`kin.extent`) — a large vehicle may be light and a small one heavy | general |
| `ru.disabled` | the vehicle cannot move under its own power (broken down, wrecked, without fuel or charge), as the source records it: a physical state at the observation, unknown where the source does not record it, never presumed **Not a stand-in for:** a halted vehicle, one showing hazard lamps (`sig.hazard`) or one whose engine is off (`kin.engine_running`) — none of them shows that the vehicle cannot move; or a vehicle used by a person with a disability, or a space designated for one (`st.parking_space` **designation**) | general |
| `ru.rider_posture` | how a rider sits and holds the machine: **on_seat**, **hands_on_controls** (count), **standing_on_deck**, **holding_another_vehicle**, **stunt** (a wheel off the ground, a person on the handlebars). The fields are independent of one another, and **hands_on_controls** is a count **Not a stand-in for:** a manoeuvre, or an arm signal, which is `sig.hand_signal` | general |
| `ru.subject` | the road user whose conduct a rule judges (the ego) | general |
| `ru.aggregate` | membership of a legal aggregate: the atom's literal argument is an aggregate id, `<definition id>::<term>` for the posted definition that applies, or `<law id>:<span>::<term>` for a definition the law itself makes, and the run's reading classifies every road-user class under that id by the definition's words as included, excluded (the definition leaves it out), covered (the definition admits its members only as members of named included classes, which a road user carries beside it, so its own label adds no membership evidence) or unresolved; true when the user carries an included class, unknown when no included class holds and the user carries an unresolved class or an included or unresolved class it might carry is unobserved, false otherwise: a covered or excluded class decides nothing **Not a stand-in for:** a named road-user class for which the applicable definitions and the run's representation decisions permit its own class atom — that class's own atom; an admitted aggregate stays an aggregate even when it contains only one class; a relational role such as who drives or controls a vehicle — never membership; nor a role defined by an observable manoeuvre, such as overtaking — that role is a derived concept | general |

Legal aggregate words ("vehicle", "traffic") are carried by `ru.aggregate` with the definition-scoped
id as its argument, never the word: which classes the posted definition counts under that id is
derived from its words and recorded in the reading, never expanded into a class list by a rule.
"Driver" is no aggregate: it names who controls a vehicle, a relational role read as the section on
what is not an atom states. Where words make a rule turn on an emergency vehicle's response to an emergency, it is read from a
declared fact; where they ask for its warning lamps or siren in use, from those signals in the trace;
the class shows neither.

## 2. Kinematics and control state (`kin`) — measurements on any road user, and the inputs to a vehicle's controls

| id | contract | unit / frame | scope |
|---|---|---|---|
| `kin.time` | instant of observation of a scene | ms, monotone within a trace | general |
| `kin.position` | position of the body's reference point | m, world frame (map or local) | general |
| `kin.heading` | direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown | unit vector, world frame | general |
| `kin.velocity` | velocity vector | m/s, world frame | general |
| `kin.speed` | magnitude of velocity | m/s | general |
| `kin.accel_longitudinal` | acceleration along heading, signed **Not a stand-in for:** speed | m/s² | general |
| `kin.yaw_rate` | rate of change of heading, positive when the heading turns to the left (counter-clockwise) **Not a stand-in for:** road curvature — a vehicle yaws on a straight road whenever it manoeuvres | deg/s | general |
| `kin.extent` | the body's size along its axes about the reference point: a trace writes the half-length, half-width and half-height; a formula reads the full length, width and height, twice each | m | general |
| `kin.steer_angle` | front-wheel steering angle **Not a stand-in for:** road geometry, a turn, a lane change or any other manoeuvre — a steering input is not a path and not a road | deg | general |
| `kin.path_length` | distance travelled along the body's path since the start of the trace, monotone | m | general |
| `kin.engine_running` | the vehicle's engine or motor is running, so that propulsion is available **Not a stand-in for:** motion or a halt — a vehicle stands with its engine running and rolls with it stopped | — | general |
| `kin.parking_brake` | the parking brake (hand brake) is set **Not a stand-in for:** the service brake (`kin.service_brake`) or the brake lamp (`sig.brake_lamp`) — a set parking brake lights no lamp and a pressed pedal sets no parking brake | — | general |
| `kin.gear` | the gear selected: negative for reverse, zero for neutral, positive for a forward gear **Not a stand-in for:** the direction of motion — a vehicle in a forward gear rolls backwards on a grade; backing is read from kinematics | gear number, signed | general |
| `kin.throttle` | the accelerator input, as the fraction of its full travel that is applied **Not a stand-in for:** acceleration (`kin.accel_longitudinal`) — the input is what the driver does, the acceleration is what the body does | ratio | general |
| `kin.service_brake` | the service brake (foot brake) input, as the fraction of its full travel that is applied **Not a stand-in for:** deceleration or the brake lamp — the lamp is what other road users see, the input is what the driver does | ratio | general |

The control-state atoms are observed on an instrumented vehicle — a simulator's own vehicle, a
vehicle with a data recorder.

## 3. Road structure (`st`) — map-level atoms and occupancy

A kind whose contract ends in **Refines:** names the kind it refines: every region of the refining kind is also a region of the kind it refines, and of every kind that one refines. A parent never implies a refining kind, and two kinds refining one parent never imply each other. Refinement is not lying on a way (`st.on_way`): a region that lies on another is not thereby of its kind. Where a source cannot tell a refining kind, only the regions it labels with a kind that refining kind refines are unknown members of it; a region of any other kind is known not to be one. A kind whose contract begins with **Abstract.** is the union of the kinds that refine it, and only a quantifier or a formula reads it: no region is labelled with it, no source declares it a kind it cannot tell, it refines no kind, and a region is of it exactly when it is of a kind that refines it (unknown where that is unknown for one of them and true for none). An abstract parent is no parent for what a source cannot tell: a kind whose parent is abstract is treated, where a source cannot tell it, as a kind that refines none.

| id | contract | scope |
|---|---|---|
| `st.highway` | the entire public way between its boundary lines, including sidewalks and shoulders **Not a stand-in for:** the roadway | general |
| `st.travel_region` | **Abstract.** the union of the kinds a device can govern (`dev.governs`): a lane and the kinds that refine it, a bicycle lane or path, a roadway and the kinds that refine it, a shoulder, or an intersection; a region is a travel region exactly when it is of one of them **Not a stand-in for:** the extent of a highway (`st.highway`, `st.on_way`) — a sidewalk, a crosswalk, a stop line or the way as a whole is no travel region; travel along or across a way, which the road user's motion and the region's direction state, never the kind of the region occupied; or which entry into an intersection a region is (`st.lane_enters`, `st.entrance_of`) | general |
| `st.roadway` | the part of a highway improved for vehicular traffic, excluding shoulder; separate roadways of a divided highway are separate **Not a stand-in for:** the sidewalk — 'not on the roadway' includes shoulder, verge and parking bays **Refines:** `st.travel_region` | general |
| `st.lane` | a longitudinal strip of roadway for one line of vehicles **Not a stand-in for:** a half of the roadway or a lateral position within a lane — lane membership is not an offset from the edge, and lane ordinal equals roadway half only on a two-lane road **Refines:** `st.travel_region` | general |
| `st.lane_direction` | direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown | general |
| `st.lane_adjacency` | left / right neighbouring lane of the same direction, lying side by side with it; lane ordinal within the carriageway and the count of lanes in that direction; ordinal 1 is the leftmost lane, looking along the lane's direction. A recorded neighbour decides the pair; where none is recorded on that side, the pair is false where either region is observed not to be a lane, or where the recorded successor list of either holds the other (a lane ahead or behind on the same line is no neighbour), false on the left of a lane of ordinal 1 and on the right of a lane whose ordinal is its count, and unknown otherwise. A move from a lane into another lane (a lane change) is a move into its left or right neighbour of the same direction, read through this relation; a lane ahead or behind on the same line (`st.lane_connectivity`), or one across a junction, is no such neighbour, and a move into it is no lane change. A lane change is made by a road user travelling along the lane (its heading along the lane's designated direction, within the rule's tolerance) and outside any intersection: a road user crossing the lanes of a way, or whose footprint lies on an intersection, is turning, crossing or passing through, and its move between the lanes or paths there is no lane change. A move out of a lane onto a region that is no lane (a shoulder, a bicycle lane), or across the centre into a lane of the opposite direction, is no lane change either: where a law's words reach such a move, the rule reads it through that region and the road user's position, as the words say **Not a stand-in for:** the marking between two lanes | general |
| `st.lane_connectivity` | which lane a lane leads into; false for a pair with an endpoint observed not to be a lane. For lane endpoints, a recorded successor list is complete: membership is true and non-membership is false, including an observed empty list; an unobserved list stays unknown. An absent region or an unobserved lane classification is not evidence that an endpoint is not a lane **Not a stand-in for:** lying side by side (`st.lane_adjacency`): two lanes of which neither leads into the other may lie one after the other along the same line, with a third between them, or across a junction, so that a road user moving straight ahead overlaps both | general |
| `st.lane_enters` | relation: the intersection region a directed approach carrier runs into at its entrance end — the carrier is an approach to that intersection. A carrier is a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path that the source records as a directed approach segment: the stretch one direction of travel uses to reach one junction, its entrance end at that junction. A bicycle lane or path stays its own kind, not a lane, and a mark or a device's governance on it does not pass to an adjacent lane, nor theirs to it.  Writing the relation on a roadway, one-way roadway, shoulder or bicycle lane or path asserts that it is such a segment: a whole two-way roadway or bicycle path, with an end at each junction, carries no record of the relation, and which junction it is an approach to stays unknown. A carrier enters one intersection at most. The source records for a carrier either the intersection it enters, and then it enters no other, or that it enters no intersection, and then the relation is false for every region; where it records neither, the relation is unknown. That a carrier enters no intersection is recorded only where the source observes it, never for a whole two-way roadway or bicycle path and never for a carrier whose entrance the source cannot tell. The relation is entry topology: it is decided where the source records it, whether or not the carrier's direction (`st.lane_direction`) is observed. It is the source's record, never inferred from distance, overlap or a road user's velocity, and a carrier never takes the entrance of a carrier it overlaps. **Which carrier a road user approaches through:** a road user's approach to an intersection is a carrier it occupies (`rel.occupies`) whose entrance end is that intersection, and the mark that governs that approach is one the source records as marking that carrier (`st.entrance_of`). The intersection is fixed by the event the rule reads (the intersection entered, or the one the words name), never by the road user's velocity or heading, by distance or by overlap. A road user occupying one such carrier approaches through it whatever its motion: forward, at rest, backing, or with its velocity or heading unobserved. Overlapping carriers that enter different intersections are told apart by the intersection, not by motion. Where it occupies several carriers entering the same intersection, the duty is owed through each of them: it is met where it is met through every one, violated where it is violated through any, and unknown otherwise (a mark's association unobserved on one carrier leaves that carrier unknown); a rule never picks the carrier that favours the road user. Travel against a carrier's direction does not change which intersection the carrier enters, and reaching a carrier's far (exit) end is no entry through it **Not a stand-in for:** the lane a lane leads into (`st.lane_connectivity`), the subject's presence in the intersection (`rel.occupies`), or the region a device governs (`dev.governs`) — a device governs a lane and the lane enters an intersection; which intersection a device controls is read through both, or directly where the device governs the intersection | general |
| `st.on_way` | relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`) | general |
| `st.entrance_of` | relation: the carrier whose entrance into an intersection a stop line or a crosswalk marks — exactly that carrier's entrance, the line or crossing a vehicle approaching through that carrier halts at or before, and not a line near the carrier or on its way. The carriers are those `st.lane_enters` admits: a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path recorded as a directed approach segment; the intersection is the one that carrier enters, so a rule reads both relations on the same carrier. One line may mark several carriers (several lanes, or lanes and a segment or a bicycle lane beside them), and a carrier may have a stop line and a crosswalk. Where the source observes a line's entrances its list is complete, and the line marks no carrier it does not list; where it does not, which carriers the line marks is unknown, never "no line for this carrier". The association is the source's record, never inferred from distance, overlap or a road user's velocity; a carrier never takes the line, nor the governance of a device (`dev.governs`), of a carrier it overlaps. No region other than a stop line or a crosswalk marks an entrance **Not a stand-in for:** distance to the line (`st.region_geometry`), or the way the line lies on (`st.on_way`) | general |
| `st.lane_marking` | per side of a lane: **type** ∈ {none, broken, solid, double_solid, solid_broken, dotted, curb}, **colour** ∈ {white, yellow, other} | general |
| `st.centre_line` | the marking, or the geometric centre, dividing the two directions of a two-way roadway | general |
| `st.road_edge` | curb or edge of the roadway; **paved** attribute for the surface beyond it | general |
| `st.shoulder` | the part of the highway beside the roadway not intended for vehicular traffic; **paved** attribute **Refines:** `st.travel_region` | general |
| `st.sidewalk` | area for pedestrians between roadway and property line **Not a stand-in for:** a crosswalk | general |
| `st.median_or_divider` | physical barrier or dividing section between roadways; **opening** attribute where a crossover exists | general |
| `st.one_way_roadway` | roadway on which traffic is restricted to one direction **Refines:** `st.roadway` | general |
| `st.intersection` | the region where two roadways meet, bounded by the prolongation of their edges; a junction where an alley meets another way (a street, road, highway or alley) is no intersection but a `st.driveway_or_alley_entrance` **Not a stand-in for:** a crosswalk or a stop line — a stop before the crossing is earlier than a stop before the intersection **Refines:** `st.travel_region` | general |
| `st.crosswalk` | marked crossing, or the unmarked prolongation of sidewalks at an intersection (`st.intersection`); **marked** attribute | general |
| `st.stop_line` | the transverse place where vehicles halt for a device, as the source records it; **marked_by** ∈ {pavement, sign}: a line marked on the pavement, or, where no line is marked, the stopping place a sign indicates | general |
| `st.driveway_or_alley_entrance` | the place where a driveway, a private road, an alley or another entrance to abutting property meets the highway; **kind** ∈ {driveway, private_road, alley, property}: a driveway serving one property, a private road serving several, an alley (`st.alley`), or an entrance into abutting property (a lot, a garage, a parking area) that is none of these; **private** attribute: the way or property the entrance leads into is private, false where it is public, as the source records it; where the source does not record it, whether it is private is unknown, never read from the kind **Not a stand-in for:** an intersection (`st.intersection`) — an entrance is no junction of two roadways; the alley itself (`st.alley`) — the entrance is where it meets the highway; or whether a kind is private — an alley or a private road may be either, and only the **private** attribute says | general |
| `st.alley` | a narrow way within a block serving the rear of properties | general |
| `st.curvature` | horizontal curvature of the roadway at a road user's position, one value per road user at each observation, as a magnitude (1/m, never negative): a bend to either hand has the same value. Where the road user's position, or the roadway it lies on, cannot be determined uniquely, the source gives no value and the curvature is unknown **Not a stand-in for:** the road user's own turning (`kin.yaw_rate`) — the curvature is the road's, whatever path the road user takes on it | general |
| `st.grade` | longitudinal slope of the roadway at a road user's position, along the road user's heading (`kin.heading`), one value per road user at each observation: the rise per unit of horizontal distance, positive where the road rises in the direction the road user faces, negative where it falls (ratio, unit 1). Where the road user's heading is not observed the grade is unknown; where its position, or the roadway it lies on, cannot be determined uniquely, the source gives no value and the grade is unknown **Not a stand-in for:** the place of a crest (`st.crest`) — the slope where a road user is says nothing of a crest ahead of it | general |
| `st.crest` | the place on a roadway's longitudinal profile where the slope changes from rising to falling in the direction of travel, carried as a region with a reference point and a boundary, so the ground distance from a road user to it is read through `st.region_geometry` **Not a stand-in for:** the slope where a road user is (`st.grade`), the view a crest restricts (`st.sight_distance`), or a horizontal bend (`st.curvature`) | general |
| `st.sight_distance` | the distance along the road within which a vehicle at a point and another vehicle on the road could see each other, from the eye of either driver to the body of the other vehicle at the height convention the source declares: both the view of approaching traffic from that point and its being seen by drivers approaching it, whether or not any road user is there **Not a stand-in for:** whether an actual road user saw, or could see, another at an observation (`rel.visible`), or the clarity of the air (`env.visibility`) | general |
| `st.sight_along_way` | the distance along a way — a highway, or a railway track (`st.railway_track`) — in each direction from the point of that way nearest a road user (on a railway track, from the level crossing of that track nearest the road user), within which another vehicle on that way, a rail vehicle on a track, could be seen from the road user's eye at the observation, at the height convention the source declares; the smaller of the two directions; m **Not a stand-in for:** the sight distance of the place the road user is at (`st.sight_distance`), whether an actual road user or train is seen (`rel.visible`), or the view of the crossing itself — a clear view along the track in both directions is this atom, the crossing's place is `st.region_geometry` | general |
| `st.railway_crossing` | level crossing of a railway with the roadway, and its nearest rail; **kind** ∈ {railroad, streetcar}: the kind of the track that crosses there (`st.railway_track` **kind**) | general |
| `st.railway_track` | the track of a railway or a street railway as a region: the outline of its outermost rails, along its length on, beside or across the highway; **kind** ∈ {railroad, streetcar} **Not a stand-in for:** a level crossing (`st.railway_crossing`) — the track runs on beyond the place where it crosses the roadway; or a rail vehicle on it (`ru.rail_vehicle`) — a track is there whether or not a train is | general |
| `st.controlled_access` | a highway with access only at designated points, and its entrance and exit lanes | general |
| `st.elevated_structure` | bridge, viaduct or tunnel carrying the roadway | general |
| `st.bicycle_lane_or_path` | lane or separate path reserved for bicycles and the devices a jurisdiction groups with them **Refines:** `st.travel_region` | general |
| `st.reserved_lane` | lane reserved for a class of vehicles; **class** ∈ {high_occupancy, bus, heavy_vehicle, other} **Refines:** `st.lane` | general (class `high_occupancy` with occupancy and hours conditions: local) |
| `st.centre_turn_lane` | a single centre lane used only for turning by traffic in both directions **Refines:** `st.lane` | local |
| `st.turn_lane` | a lane designated only for turning; **side** ∈ {left, right} **Refines:** `st.lane` | general |
| `st.ramp_lane` | an entrance or exit lane: a lane by which vehicles enter a roadway's through lanes or leave them (an acceleration or deceleration lane alongside the through lanes, or a lane of a ramp), as the source records it. The kind says only which lane is an entrance or exit lane, on any highway: it does not say that the lane lies on a controlled-access highway, which is read through that region (`st.controlled_access`). **Not a stand-in for:** a through lane, which is a lane of the roadway that is no entrance or exit lane; a turn lane (`st.turn_lane`): a lane designated only for turning at an intersection is a turn lane, not an exit lane, even where it begins as a deceleration lane; a lane that ends or leads into another (`st.lane_connectivity`), since a through lane also leads into a lane; or the controlled-access highway (`st.controlled_access`), since an entrance or exit lane may lie on any highway **Refines:** `st.lane` | general |
| `st.parking_space` | marked bay for standing or parking; **angle** attribute; **designation** ∈ {general, disabled, disabled_side_lift, access_aisle, municipal, charging}; **angle_marking** attribute: true where the source confirms that the space's markings are an official marking indicating the angle of parking, false where it confirms that they are not, unknown where it does not record it; **axis** attribute: the undirected direction of the space's long axis as its stall lines mark it, taken from those lines and never from a parked vehicle, a design default or a template; a direction and its opposite are the same axis and either may be written, and the reading is already undirected: of the two, the one whose second (y) component is positive, or, where that component is zero, whose first (x) component is positive; it is written at any length and read normalised as `st.lane_direction` is, a zero vector reading unknown **Not a stand-in for:** whether the markings are an official marking indicating the angle of parking — the space's outline or geometry, its **angle** and its **axis** never show it, only **angle_marking** does; the **axis** is read as the angle of parking the markings indicate only where **angle_marking** is true | general |
| `st.curb_zone` | a signed or marked length of curb; **kind** ∈ {passenger_loading, freight_loading, tour_bus_loading, restricted_parking, bus_stop, taxicab_stand, fire_lane, no_stopping, no_parking}; **colour** ∈ {red, yellow, white, blue, gray, none} where the curb itself is painted | general (curb colour code and kind `tour_bus_loading`: local) |
| `st.transit_stop` | a bus stop, bench, shelter or platform for public transport passengers | general |
| `st.safety_zone` | an area within the highway marked off for pedestrians only | general |
| `st.pedestrian_grade_separation` | a pedestrian tunnel or overpass at a point on the highway | general |
| `st.fire_hydrant` | a fire hydrant beside the roadway | general |
| `st.fire_station_entrance` | the driveway entrance of a fire station | general |
| `st.roundabout` | a rotary intersection: its central island, its circulatory roadway and its entry and exit approaches | general |
| `st.lane_width` | width of a lane at a point | general |
| `st.region_geometry` | the reference point and the boundary polygon of a structure region in the world frame, and the ground distance from a road user's body outline to it (zero when they overlap); where the outline is not recorded, every such distance is unknown **Not a stand-in for:** occupancy — a footprint inside a boundary is `rel.occupies`, which a source may observe without geometry | general |
| `st.obstruction` | a physical object on or beside the roadway that is not a road user; **kind** ∈ {debris, excavation, hose, barrier, stalled_vehicle_wreckage, sidewalk_fixture, mail_drop_box, sidewalk_elevator_or_chute, other}, a `sidewalk_elevator_or_chute` being a freight lift or chute opening in the sidewalk; **protected** attribute, for a hose: a cover or a bridge is laid over it so that a vehicle passes over the cover and not the hose, false where the hose lies bare, unknown where the source does not record it **Not a stand-in for:** a road user, or a temporary traffic control device (`dev.temporary_traffic_control`); nor is a hose's being protected read from its kind — only the **protected** attribute says | general |
| `st.impassable_section` | a section of a sidewalk, or of the ground beside a roadway where a pedestrian would walk, that a pedestrian cannot traverse on foot (missing, broken, closed or too narrow), as the source records it, as a region **Not a stand-in for:** an obstruction (`st.obstruction`) — no object need be there, and an object on a sidewalk does not by itself make the section impassable; or the absence of a sidewalk — a place with no sidewalk mapped is not thereby impassable | general |
| `rel.occupies` | a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure) | general |

## 4. Control devices (`dev`) — class, state, position, governance

| id | contract | scope |
|---|---|---|
| `dev.traffic_signal` | a signal head; **state** ∈ {circular_green, circular_yellow, circular_red, green_arrow(dir), yellow_arrow(dir), red_arrow(dir), flashing_yellow_arrow(dir), flashing_red, flashing_yellow, dark, unknown} with dir ∈ {left, right, straight, u_turn}; several states may be displayed at once; **uncovered** attribute for an installed head whose faces are not covered; **mounting** ∈ {roadside, overhead}: where the head is mounted relative to the roadway it serves — on a post or structure at the side of the roadway, or over the roadway — as the source records it, unknown where the source does not record it | general (state `flashing_yellow_arrow`: local) |
| `dev.pedestrian_signal` | a pedestrian head; **state** ∈ {walk, dont_walk_flashing, dont_walk_steady, dark}; **countdown** attribute when a timer is displayed | general (countdown semantics: local) |
| `dev.lane_control_signal` | an overhead per-lane signal; **state** ∈ {green_down_arrow, red_x, yellow_x, yellow_arrow(dir), dark} | local |
| `dev.speed_limit_beacon` | a pair or more of yellow lamps mounted with a speed sign, flashing alternately when the sign's limit is in effect; **flashing** attribute | local |
| `dev.crossing_warning_signal` | a signal device at a pedestrian or school crossing that warns of persons crossing; **active** attribute | general |
| `dev.stop_sign` | regulatory sign requiring a full halt | general |
| `dev.yield_sign` | regulatory sign requiring yielding without a mandatory halt | general |
| `dev.speed_limit_sign` | sign stating a maximum or minimum speed, with value and unit; **kind** ∈ {maximum, minimum, structure_maximum, zone} | general |
| `dev.regulatory_sign` | a point regulation by catalogue **code**, with the same structured **conditions** attribute as `dev.zone_sign`, read as that row says (unconditional when empty, unknown when absent), where the sign states hours, days, a duration or a class: no_left_turn, no_right_turn, no_u_turn, no_straight, one_way, keep_right, do_not_enter, wrong_way, no_stopping, no_standing, no_parking, angle_parking, right_turn_only, entrance, exit, closed_to_traffic, exempt_crossing, abandoned_crossing, shoulder_use_permitted, bicycles_prohibited, bicycle_ebike_escooter_prohibited, pedestrians_prohibited, nonmotorized_prohibited, motor_vehicles_prohibited, truck_route, no_trucks, lamps_on, parking_permitted; **legend_angle** attribute, on an `angle_parking` sign: the angle of parking its legend states, in degrees, or `none` where the source confirms that the legend states no angle; where the source does not record it, which angle the legend states is unknown, never `none` **Not a stand-in for:** a manoeuvre or a road feature — a prohibition sign is a condition, a warning sign is not the hazard it warns of, and a sign is not a signal; a `lamps_on` sign directs the lamps of the vehicles in the regions it governs to be lit, and is not the lamps being lit (`sig.headlamp`); a `parking_permitted` sign permits parking in the regions it governs, under its conditions, and is not the absence of a prohibition — where no such sign governs, nothing is permitted by it; a `bicycle_ebike_escooter_prohibited` sign prohibits riding a bicycle, an electric bicycle or an electric scooter (`ru.bicycle`, `ru.electric_bicycle`, `ru.electric_scooter`), exactly these three classes and no other, and a `bicycles_prohibited` sign concerns bicycles alone | general (`shoulder_use_permitted`, `exempt_crossing`, `truck_route`: local) |
| `dev.zone_sign` | a sign that begins or ends a signed zone along the road; **kind** ∈ {school, school_crossing, pedestrian_safety, temporary_traffic_control, no_passing, high_occupancy_lane, heavy_vehicle_lane, speed_zone, narrow_highway, hazardous_place, parking_restricted, trail}; **end** attribute; **conditions** attribute: a structured reading of the sign's legend — a list of time windows (a set of weekdays or a calendar class such as school days, a start and an end time of day), a minimum occupancy, a duration limit, a vehicle class, or a "when children present" flag; a legend read with no restriction is the empty set (unconditional), a legend not read is absent (every condition unknown); a formula reads the duration limit, of this sign's or a regulatory sign's conditions, as the measure `dev_zone_sign_duration_limit` (s), unknown where the legend is not read or states no duration **Not a stand-in for:** whether the condition holds now — that is `prim.conditions_hold` | general (kinds `school_crossing`, `pedestrian_safety`, `high_occupancy_lane`: local) |
| `dev.railway_signal_or_gate` | the devices at a level crossing; **lights** ∈ {flashing, dark}; **gate** ∈ {up, lowering, down, raising, none}; **bell** attribute | general |
| `dev.temporary_traffic_control` | cones, barricades, temporary signs and flashers marking works, a closure or an obstruction | general |
| `dev.human_direction` | a person directing traffic and the direction given; **role** ∈ {police_officer, flagger, school_crossing_guard, railroad_flagger, fire_official}, a `fire_official` being the fire department official in command at the scene of a fire; **indication** ∈ {stop, proceed, slow, turn(dir)} **Not a stand-in for:** a permission or a consent the role may give — what was directed is the **indication**, and a role is never read as another (a fire official is no police officer) | general |
| `dev.governs` | relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required | general |
| `dev.governs_sidewalk` | relation: the sidewalk regions (`st.sidewalk`) a regulatory sign (`dev.regulatory_sign`) whose code is a riding prohibition (`bicycles_prohibited`, `bicycle_ebike_escooter_prohibited`) governs, as the source records it for that sign; recorded only for such a sign and only of a sidewalk. Where the source records the sidewalks a sign governs, its record is complete and the sign governs no sidewalk it leaves out; where it does not record them, whether the sign governs a sidewalk is unknown. Never inferred from the sign's position, from distance, or from the travel regions the sign governs (`dev.governs`) **Not a stand-in for:** `dev.governs` — a sign's control of the traffic of travel regions; or nearness — a sidewalk beside a sign is not thereby governed by it | general |
| `dev.governs_parking_space` | relation: the parking spaces (`st.parking_space`) an `angle_parking` regulatory sign (`dev.regulatory_sign`) governs, as the source records it for that sign; recorded only for such a sign and only of a parking space. Where the source records the parking spaces a sign governs, its record is complete and the sign governs no space it leaves out; where it does not record them, whether the sign governs a space is unknown. Never inferred from the sign's position, from distance, or from the travel regions the sign governs (`dev.governs`) **Not a stand-in for:** `dev.governs` — a sign's control of the traffic of travel regions; or nearness — a space beside a sign is not thereby governed by it | general |
| `dev.governs_crossing` | relation: the crosswalks (`st.crosswalk`) whose pedestrian crossing a signal head directs, as the source records it for that head; recorded only for a pedestrian signal head (`dev.pedestrian_signal`) or a traffic signal head (`dev.traffic_signal`), and for a traffic signal head only where the source's record states that this head's indications direct pedestrians on that crosswalk. Where the source records the crosswalks a head directs, its record is complete and the head directs no crosswalk it leaves out; where it does not record them, whether the head directs a crosswalk is unknown. Never inferred from the head's position, the direction it faces, distance, the travel regions it governs (`dev.governs`), the absence of a pedestrian signal head at the crosswalk, or the crosswalk's marking **Not a stand-in for:** `dev.governs`, which is a device's control of the traffic of travel regions; whether a crossing along the crosswalk is provided for, which a declared fact states; what a head's indication obliges a pedestrian to do, which a rule states; or nearness: a head beside a crosswalk does not thereby direct it | general |
| `dev.position` | location of the device head / sign face **Not a stand-in for:** a stop line or a crossing — the distance to a signal head is a different quantity from the distance to the line or region | general |
| `dev.inoperative` | a signal head installed and uncovered but showing no valid indication | general |

## 5. Signals emitted by road users (`sig`)

| id | contract | scope |
|---|---|---|
| `sig.turn_indicator` | the turn indicator **state** ∈ {off, left, right, both}: neither indicator lit, the left or the right one, or both lit together, as hazard lamps (`sig.hazard`) light them **Not a stand-in for:** the turn or lane change itself — the indicator is the signal that precedes a manoeuvre, judged separately from it | general |
| `sig.brake_lamp` | brake lamps lit **Not a stand-in for:** a halt or a deceleration — a lamp is an actuation; the motion state is `kin.velocity` / `kin.accel_longitudinal` | general |
| `sig.hazard` | both indicators flashing together | general |
| `sig.headlamp` | headlamp **state** ∈ {off, low_beam, high_beam} | general |
| `sig.position_lamp` | position, parking, cowl or tail lamps lit (the lamps a vehicle shows without its headlamps) | general |
| `sig.compression_brake` | an engine compression brake sounding (audible) | general |
| `sig.warning_lamp` | a warning lamp lit; **colour** ∈ {red, blue, amber, white}, **mode** ∈ {flashing, rotating, steady}, **facing** ∈ {front, rear, side}; a formula names a colour, a colour and a mode, or a colour, a mode and a facing, and holds where one lit lamp shows every value named **Not a stand-in for:** an audible warning | general (steady blue rear lamps and amber-lamp roles: local) |
| `sig.siren` | a siren, whistle or bell sounding (audible; a warning lamp is not the sound — the two are separable and a road user may show one without the other) | general |
| `sig.horn` | an ordinary horn or a rail vehicle's horn or bell sounding (audible; no visible state stands in for it) **Not a stand-in for:** a siren | general |
| `sig.hand_signal` | a driver's or rider's arm signal; **meaning** ∈ {no_signal, left, right, stop_or_slow, re_enter}: no arm signal given, or the meaning of the one given | general |
| `sig.door_open` | a door open; **side** ∈ {traffic, curb} | general |

## 6. Environment (`env`)

| id | contract | scope |
|---|---|---|
| `env.darkness` | insufficient natural light; the boundary relative to sunset and sunrise is a reading parameter | general |
| `env.precipitation` | rain or snow falling | general |
| `env.wet_road` | road surface wet, standing water | general |
| `env.ice_or_snow` | road surface icy or snow-covered | general |
| `env.visibility` | visibility distance (fog, dust, smoke) | general |
| `env.civil_time` | the local calendar time of the observation: date, weekday, time of day (from the recording's metadata, not from the scene) **Not a stand-in for:** `kin.time`, which orders observations within a trace and carries no date | general |

Weather and surface conditions are what a speed or care standard is judged against; every one of
them is observable and is kept whether or not a single clause names it. Civil time is what a
posted hours-of-effect condition is judged against; where no calendar time is recorded, every
specification that reads it reports unknown.

## 7. Relations between road users (`rel`)

| id | contract | scope |
|---|---|---|
| `rel.centre_distance` | Euclidean ground-plane distance between reference points **Not a stand-in for:** a clearance between bodies or an order of arrival — centre-to-centre overstates a clearance by about the two half-extents, and proximity says nothing about who reached a boundary first | general |
| `rel.surface_gap` | distance between the nearest points of two bodies, each body's footprint read with its own heading and extent: zero when they touch or overlap, never negative; its longitudinal and lateral components are the lengths of the vector between those nearest points along and across the subject's heading, and a read without a component is the distance; a supplied gap with a negative component reads unknown, never as its magnitude, as zero or as contact | general |
| `rel.ahead_behind_in_lane` | a is ahead of / behind b in the same lane, along the lane direction | general |
| `rel.longitudinal_overlap` | the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies | general |
| `rel.oncoming` | headings opposed and closing: the cosine of the angle between the headings is below the negative of its tolerance, which is the cosine of the largest angle off exactly opposed allowed, a ratio between -1 and 1 **Not a stand-in for:** the direction a road user approaches from — that is read through the carrier it approaches through, any carrier `st.lane_enters` admits (a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path recorded as a directed approach segment), whose entrance end is the intersection, and through that carrier's direction (`st.lane_direction`) at the same instant; where that evidence is unobserved, the direction is unknown, never a reason a duty does not arise. A turn can make the current headings cease to satisfy this relation while the vehicle's approach direction remains unchanged. | general |
| `rel.same_direction` | headings aligned: the cosine of the angle between the headings is above its tolerance, which is the cosine of the largest angle allowed, a ratio between -1 and 1 | general |
| `rel.bearing` | direction of b from a in a's frame (for "on the right of", "immediately to the rear") | general |
| `rel.contact` | the bodies of two road users, or a road user and a structure, touch or overlap (a collision); a formula reads two road users as `rel_contact`, and a road user and a structure whose outline is an object, an obstruction (`st.obstruction`) or a fire hydrant (`st.fire_hydrant`), as `rel_contact_structure`, which holds where the road user's body (its position, heading and extent) touches or overlaps the region's outline (`st.region_geometry`) and is unknown where either is not observed or the region is not decidedly of those kinds, never read from a reference point **Not a stand-in for:** a near miss; bodies that do not touch or overlap are not in contact; a footprint inside a region as the source records it is occupancy (`rel.occupies`). | general |
| `rel.visible` | b is visible from a: an unobstructed line of sight from a's reference point to b's body, as the source tests it (a ray cast, an occlusion test, an annotator's judgement) **Not a stand-in for:** a distance, the sight distance of a place (`st.sight_distance`) — what could be seen from or at a place, whether or not any road user is there, is that atom, the clarity of the air (`env.visibility`), or a lamp being lit — a visible vehicle may show no lamp and a lit lamp may be hidden | general |

Computed from kinematics; listed because traffic language names them directly and a source may
supply them measured rather than derived. `rel.visible` is the exception: it depends on what
stands between two bodies, which no kinematics carry, so only a source supplies it and it is
never computed.

## 8. Judgement standards — not atoms; how a rule gives them a concrete meaning

Traffic law states many duties as standards: a manoeuvre made "with safety", a speed that is
"reasonable", a distance that is "practicable", a vehicle "so close as to be a hazard", a stop
"when necessary". No scene contains a reasonableness. A specification that bottoms out in such a
word detects nothing, so a standard is never an atom and never a leaf of a rule.

**Operationalization.** The plan bounds every standard in a clause by concepts and primitives
with parameters the reading sets, and records an *operationalization claim*: the standard's
words, the concepts, the parameters, and the engineering convention their values come from (a
headway convention, a gap-acceptance convention, a stopping-distance model, a sight-distance
model). The
harness rejects a node that maps a standard to nothing. The claim bounds the standard; it never
replaces an observable the clause states outright. The claim records the specification's
operationalization; it does not determine a recording's label. Labels involving judgement calls are
confirmed independently under operator-reviewed, frozen parameters before they drive repair.

**Two kinds of rule follow.** Where the standard qualifies an otherwise concrete duty (a yield
that is owed when the other vehicle is "so close as to be a hazard"), the operationalization is a
bound on one element and the rule is the law's own rule. Where the standard *is* the duty ("due
care", "careless", "reasonable speed"), any operationalization is a policy choice, not a reading
of the text: such a rule is marked **surrogate**, its verdicts are evidence and not a legal
conclusion, and it is evaluated separately.

**One kind of standard has only a surrogate.** A standard about the driver's state of mind —
care, attention, intent, knowledge — is not observable (§9): any operationalization of it is a
surrogate, whatever concepts bound it. A declared intention (§9) is not of this kind: it is a fact
the trace supplies, not an operationalization of a standard.

## 9. Not atoms

**Legal region classes** — categories a jurisdiction defines administratively and that are not
visible on the road: a district defined by its buildings, an urban or rural area, a city or town
limit, a mountain or canyon highway, premises to which the public has access, the designation of a
highway as a priority road, whether school is in session and its hours, the hours a signed
restriction is in effect when the sign only refers to them. These enter a formalization only as
**reading assumptions** declared per map or per trace, never as atoms a rule reads from a scene.
Where the same category is *also* marked on the road by a sign (`dev.zone_sign`), the sign is the
atom and the category is not.

**Declared intentions** — where the words state that the road user a rule judges (its subject)
intends, or is preparing, to turn, the span is carried by a declared intention of that road user at
the region the words name: a fact the trace supplies, under an `int.*` id the plan declares with its
meaning, never an act in a window ahead nor a signal (a signal "of intention" is the signal,
`sig.turn_indicator`). A declared intention is read of the subject only: a driving system knows its
own plan and never another road user's. Where the words state that another road user intends, or is
preparing, to turn, that intention is not observable, and the span is read through what that road
user shows of it, as the section on purpose, perception and imminent movement says. The act
the words also name ("is making …") is read by its manoeuvre concept, and the two are joined as the
words join them. What an id covers (an intention to turn, a preparation for a turn) is its
meaning; when it begins and ends is the source's declaration. A declared intention states, at each
scene, the source's declaration current at that scene for one road user at one target region:
- it is **true** where the source's current plan for that road user includes, at that target, what
  the id means;
- it is **false** where the source's current plan decides that what the id means does not hold at
  that target: another manoeuvre, passing through, a manoeuvre cancelled, or one the plan has
  completed;
- an **id is left out** of the record's values wherever the source's plan does not decide its
  meaning, even when other ids of the same pair are listed: what a plan does not mention is
  unknown, never false;
- the **pair is absent** where the source has no current plan for that road user at that target,
  or does not know it.

The value follows the source's plan, never the road user's motion: a manoeuvre that is blocked,
delayed or under way stays true while the plan still holds it. A source never writes false for a
road user whose plan it does not know. A change of declaration takes effect from the scene that
carries it, and a rule reads a declaration only at the observation it judges or before it, so a
later change never alters an earlier verdict or erases an obligation already triggered.

**Declared facts** — where the words make a trigger, subject, condition or exception turn on a
fact that no atom observes, no road-user class decides and a scene source can confirm, the span is
carried by a declared fact: a fact the trace supplies under a `fact.*` id the plan declares with its
meaning, its kind, its subjects, and the record on which a source declares it true and the one on
which it declares it false. One mechanism serves two families, kept apart by kind and subjects. A **temporary fact about
road users** is bound to one road user, an ordered pair of road users (in the order the meaning
names them) or a road user and a region, over the time the source declares it; its kind is a role
or a duty the road user is performing at the time (`duty`), a permit, licence or privilege it holds
(`permit`), an assignment the source holds for it (`assignment`), its membership of an organized
group of road users travelling together (`membership`), a consent one road user has given another
(`consent`), or an emergency its conduct answers to (`emergency`). A **map record's fact about a
region** (`map_record`) is bound to one region alone and is what the source's map records state of
it, such as the named segment of a way it lies on: the same at every scene that declares it,
declared false only for a region the records place outside, a region a boundary of the records
crosses split there or left undeclared, and never derived from a sign. A declared fact is never a
physical state of a road user or its equipment (an atom carries it), a road user's class or legal
identity (a class or an aggregate), a legal region class or a time (an assumption), an intention (a
declared intention) or conduct or a feature an atom observes. A declared fact states, at each scene, the source's declaration for those subjects:
it is **true** where the source holds what `true_when` states; it is **false** only where the source
holds a record that excludes the fact, as `false_when` states, never because no record states it; it
is **absent** everywhere else, and the rule is unknown wherever the fact can change its verdict and
decided wherever it cannot. A declared fact is carried only where the words name one, never added as
a condition they do not state. Where the words make a duty or a privilege turn on a road user's class
and what it displays (its warning lamps, its siren), the rule reads the class and the displayed
signal and declares no fact; where they make an exception or a condition turn on the road user's own
duty, task, permit or emergency, the declared fact carries those words and nothing the road user
displays stands for it: a lit lamp is never read as a duty performed or an emergency.

**Purpose, perception and imminent movement** — why a vehicle is stopped (loading, waiting for a
pedestrian, receiving passengers), what a driver perceived, knew or ascertained, a movement it is
about to make, what another road user intends. These are not observable, and a rule is a check of
conduct on a trace, so a span that turns on one is read through the conduct or the outcome it
governs: an imminent movement ("about to …") by the movement it leads to, another road user's
intention to turn by the signal it gives of the turn (`sig.turn_indicator`, `sig.hand_signal`) or
the turn under way, as the words join them, a duty to perceive, ascertain or make sure by the outcome the check is there to secure
(the movement made with the clearances the reading sets), a purpose by the conduct it explains.
Who or what controls a vehicle — a person at the controls, an automated driving system, no one —
is not observable either: "drives", "operates" and "the driver" are read through the vehicle's
controlled motion, a vehicle moving on the road is taken to be driven, and the duty binds that
vehicle's conduct whoever or whatever controls it. Where the words offer observable evidence themselves, the rule reads that evidence (what was in an
actual road user's line of sight is `rel.visible`; what could be seen from or at a place is
`st.sight_distance`). Each such reading is disclosed on its span as a narrowing of kind
`observable_reading` with its category (`intention`, `perception`, `status`, `purpose`, `agency`): it is a
reading of the words, not an approximation by a neighbouring atom, and never an assumption or a
gap. A state of mind that shows in no conduct is outside what a trace can check, and a rule never
assumes one. The condition of a road user (disabled, unable to be moved), a role or duty a person
holds, an emergency, and what the law requires of a road user are none of these kinds: they are
never an `observable_reading`, as they are never an assumption; a role or duty and an emergency are
carried by a declared fact. A reading that would exempt the
subject from a duty is never carried by a signal the subject itself chooses to emit (its hazard or
warning lamps, a hand signal, a turn indicator, its horn): such a signal shows what the subject
displays, not the state or purpose the exemption turns on. A road user's class, as the source
declares it, may evidence the identity its contract names, with the fixed conditions of
qualification its contract carries and, of equipment, only what its contract explicitly includes. A
class never shows that a lamp is in use now, that the road user is responding to an emergency or
performing an official duty now, or that an equipment requirement listed apart and not carried by
its contract is met; operation and conduct (being operated in a manner the law provides) are dynamic
and are never presumed from a class. Whether a lamp is in use is observed in the trace; that the
road user is responding to an emergency or performing an official duty is carried by a declared fact
where the words make the rule turn on it; and an equipment requirement follows the paragraph on
equipment under the identity of a road user: where it also qualifies an observable act, the act is
checked under an approved abstraction and reported as partial coverage, or the qualification stays
unresolved. The control state of
a vehicle — engine running, parking brake set, gear, throttle, service brake — is not of this
kind: it is observed on an instrumented vehicle and carried by the control-state atoms of §2,
under the `subject` capability where only the subject's vehicle is instrumented.

**Legal status of a feature on the road** — that a sign, a signal, a marking, an opening or a
crossing is official, posted or designated by an authority. The feature's presence on the road is
the observable evidence of that status: a rule reads the feature and presumes the status (an
`observable_reading` of category `status`). A category that no feature on the road displays is a
legal region class (above).

**Why a device shows what it shows** — the cause of a device's indication (a malfunction, a
detector that failed to detect a road user, a preemption) is not observable: a span naming it is
read through the outcome it explains, the indication the device holds over the time the words
state, and adds no condition beyond that outcome.

**The sign a speed limit beacon belongs to** — a speed limit beacon (`dev.speed_limit_beacon`) is
mounted with one speed limit sign, and while it flashes that sign's limit is in effect; the source
records the travel regions a beacon governs (`dev.governs`), never the sign it is mounted with. Where
a rule reads whether a speed limit sign's limit is in effect, it reads the beacons that govern a
travel region as belonging to the speed limit sign that governs that region when that sign is the
only speed limit sign governing it, whatever the sign's kind; that sign's limit is then in effect
there only while those beacons flash. Where a beacon governs a travel region that two or more speed
limit signs govern, the association is not decided, and whether each of their limits is in effect
there is unknown; it is never decided by a sign's kind, its value, its position or its distance. A
speed limit sign of a travel region no beacon governs is read without one. A rule that uses this
reading discloses it in its reading. This reading never relaxes the action, the place, its time or
the road users the duty concerns.

**Identity of a road user and the legal kind it carries** — what kind of road user a vehicle is in
law, where a posted definition defines the kind by the vehicle's design or capacity, its service,
its designation, its use or its status. This is an approved reading with a trust boundary. The
road-user classes are the scene source's declaration: the source decides which classes a road user
carries, on evidence of its own (markings or livery it reads, the vehicle's configuration, an
identity the scenario's author assigns), lists every class it so decides, and marks unobserved a
class it cannot decide for a road user. The pipeline neither infers a class from appearance nor
verifies the source's evidence, and checks no owner, seat count, payment or trip fact. The reading:
- **Inclusion.** A class carries a legal kind only where its contract states a legal
  classification: that the source lists the class for a road user only where it confirms that the
  road user is of that kind under a definition the contract cites. Such a class carries each cited
  definition in full, as the source's declaration: every condition of that definition that makes a
  road user of the kind (its design and capacity, its use, its service, its status) holds of a
  member of the class. It carries automatically only the definitions its contract cites. A
  definition it does not cite is never carried over because its term is the same or alike: whether
  the class falls under it is decided from that definition's own words and the meaning of the
  class's contract, a judgment about the class and the definition, never a new check of a road
  user's appearance or of the source's evidence. A condition of equipment holds of a member only
  where the class's contract explicitly includes that equipment; an equipment requirement listed
  apart and not carried by the contract is never met by the class. A condition of what the road user
  is doing in the scene is not identity: operation and conduct (being operated in a manner the law
  provides, a lamp in use, an emergency answered or an official duty performed now) are dynamic, are
  never presumed from a class, and the rule carries them (context is not membership). The legal
  classification and its citation, quoted, are the proof; a class's name, or a resemblance of its
  name or of what its contract describes to the defined term, never is.
- **Coverage.** A legal classification proves membership in one direction only: a member of the
  class is of the kind. That a road user without the class is not of the kind follows only where the
  contract also states that the source lists the class for every road user it confirms is of that
  kind under the cited definition, and marks the class unobserved for a road user it cannot decide.
  Only then does that definition admit the members of other classes only as members of the classes
  that carry it (`covered`); without that statement the absence of the class proves nothing, and the
  other classes are decided by the words and their own contracts. Where the source does not observe
  a class of the aggregate (included or unresolved) for a road user, its membership stays unknown.
- A class whose legal classification is of a narrower kind (the kind qualified by a service, a use
  or a designation) carries the narrower kind only, never the broader one: it is of the broader kind
  only where the definition's words reach it on what its own contract carries, or where the source
  also lists, for the same road user, a class whose legal classification is of the broader kind. A
  contract may state that the source lists a second class only where it confirms that one as well;
  no class implies another.
- For every other class, and for every definition a legal classification does not cite, the reading
  supplies nothing: a physical property the words state (a capacity, a weight, a wheel count, a
  speed, a propulsion), a condition that the road user be equipped or operated in a certain manner,
  and a condition of conduct are decided by the words and what the class's contract describes (the
  meaning of the class, not a check of a road user), and a class whose contract does not explicitly
  carry them stays unresolved. The reading never separates the kinds one class's contract joins.
- The risk of a wrong class stays with the source: a road user it misclassifies (a vehicle used for
  hire that it lists only as an ordinary car, a vehicle it lists as of a kind that is not) can make
  a rule miss a violation or exempt a road user wrongly. Core does not prove a class from the
  definitions; it evaluates the classes the source declares.

The pipeline does not independently assess whether equipment meets statutory specifications. A
source-declared class carries identity-defining equipment conditions only where its contract says
so; an unobserved class remains unknown. An observable act, such as using a lamp, is evaluated from
the trace. Where an equipment specification also qualifies that act, omitting the specification
requires an approved scope abstraction and an explicit partial-coverage report. Without that
approval, the qualification remains unresolved; it is never silently treated as satisfied.

**A clearly marked marking** — the words "clearly marked" said of a stop line, of lanes, or of an
area of works on the road. The marking's presence as the scene records it is the evidence, and its
clarity or wear is not modelled (an `observable_reading` of category `status`): a stop line the
scene represents as marked on the pavement (`st.stop_line` **marked_by** pavement); lanes whose
dividing marking the scene records as a painted line
(`st.lane_marking` of type broken, solid, double_solid, solid_broken or dotted on the side the lanes
share) — a `curb` is no painted marking, `none` is no marking, and a marking the scene does not
observe is not shown to be marked (unknown); an area of works marked by a device or a sign placed
for it that the scene records as governing the travel region being judged
(`dev.temporary_traffic_control` or a sign, through `dev.governs`) — a device elsewhere in the
scene, or one whose governed regions are not observed, is no evidence that the region is marked
(unknown where the association is unobserved). The geometry of a lane or of a work area on the map,
with no such recorded marking or device, is not a marking and does not satisfy the words. This
reading never relaxes which stopping point governs, the action and its timing, or the road users to
yield to.

**Marks of a blind pedestrian** — the marks a law names to identify a wholly or partially blind
pedestrian (a white or white-and-red cane or walking stick, a guide or service animal, being led or
assisted by another person) are read together through
`ru.pedestrian_with_white_cane_or_guide_animal`, whichever of them the words name: these road users
are protected alike, and a law that names fewer of the marks is read with all of them. Words that
such a pedestrian is on foot are read through the class, which describes a pedestrian person.

**A state of the road surface marked by a barrier or a warning** — where words condition a duty on a
state of the road surface (pavement newly laid or repaired) together with a barrier or a warning
placed for it, the state is read through that barrier or warning: a rule reads the barrier or the
warning the scene represents (`dev.temporary_traffic_control`, or a sign) and the region it closes or
marks, and presumes the state there (an `observable_reading` of category `status`). The state is
never assumed without it: not from the look of the surface, from works nearby or from a device placed
for something else. This reading never relaxes which place governs, the act, or the road users the
duty concerns.

**The posture of a hand signal** — which arm gives the signal, on which side of the vehicle, and in
which direction it is extended. A hand signal is read by its meaning (`sig.hand_signal`); the arm,
the side and the direction of the extension are not modelled. Words that prescribe or permit a
posture for a meaning are carried as that meaning: the signal given is read as the meaning the
words assign to its posture. This reading never relaxes whether a signal is given, which meaning it
has, or when it is given relative to the manoeuvre it announces.

**Lawfulness of another road user's conduct** ("pedestrians lawfully within the crosswalk", "a
person lawfully riding") — a reference to another rule's verdict, expressed by rule composition in
Core, not by an atom.

**The exceptions a defined act carries** — where a rule uses a word the corpus defines for coming
to rest or remaining at rest (to stop, to stand, to park, and the like), the exceptions that
definition states are carried with the word, whole. An exception for a halt made to avoid conflict
with other traffic is read through the conflict between the subject and the other road users: the
concepts that relate the subject's path at that halt to another road user's, whichever lane that
road user is in, never only a queue ahead in the subject's own lane and never the halt's duration
alone. Words that except a halt made in compliance with law, or with the directions of an officer
or a device, are carried by rule composition over the rule set; where that composition needs a
rule outside the corpus, the words stay a scope item for the operator, and the composition is never
reported complete. This reading relaxes no check of
the action, the place, its time or the road users it concerns.

**An act due at a place before an event: the approach** — where words require an act (a halt, a
yield) at a named place (a stop line, a crosswalk, the edge of an intersection) before an event the
words name (an entry into an intersection, the passing of a mark), and state no occurrence, timing
or exception of their own, the act is owed on the approach that leads to that event. The approach is
identified by the map and the event's target, never by the road user's motion: a road user's
approach to an intersection is a carrier it occupies whose entrance end is that intersection
(`st.lane_enters`), and a mark governs that approach where it is recorded as marking that carrier
(`st.entrance_of`); where the road user occupies several carriers entering that intersection, the
duty is owed through each of them, as `st.lane_enters` states. Below, the mark is the named place,
and where the place is the edge of the
intersection it is that carrier's entrance end. The approach starts at the last observation before
the event at which the road user, on a carrier the mark is recorded as marking, is outside the
mark's stopping zone upstream: off the mark, short of it, and farther from it than the stop-point
tolerance; where several marks of the place's kind mark that carrier, outside the zone of each and
short of each. The side of the mark is read along that carrier's designated
direction (`st.lane_direction`, by the sign of `prim.region_offset_along`), never along the road
user's heading; every distance to the mark, the tolerance and the zone's bound included, is the
distance between the road user's body and the mark (`st.region_geometry`). The stop-point tolerance is
one parameter the reading sets: the bound within which the act counts at the place is the bound
beyond which the road user is outside the zone, and a halt that lies within measurement noise of
that bound may be read on either side of it, the expected limit of this approximation. Where the
words place the act before the road user enters a region, a halt at which its footprint already
overlaps that region (`rel.occupies`) is not at the place, and the stop-point tolerance applies
outside that region only. A search for
the act runs back from the event and ends only at that approach start or at the previous occurrence
of the same event for the same road user and the same place; nothing else ends it: not another
intersection or mark, not the start of the recording, not a first observation, not a distance
travelled. Each occurrence of the event owes its own act: an act done before the previous
occurrence of the same event for the same road user and place discharged that occurrence, not the
new one; an entry and the passing of a mark are different events, each with its own occurrences. Only an observed exit from the stopping zone upstream begins a new approach, so a road
user that leaves the zone upstream and comes back owes the act again; crossing the mark, moving on
toward the event, a change of carrier or a lateral move within the same entry, a reverse that stays
within the zone, and speed noise begin no new approach, and none of them loses an act already done for the event still
to come.
Where the search finds the act, the duty is met; where it reaches either end without the act, the
duty is violated; only where it reaches neither end without finding the act is the duty unknown.
Whether the event occurred at an observation is read from that observation and the one before it: it
is unknown, never absent, where the one before does not show the road user's place relative to the
mark through its carrier, because there is no earlier observation of the road user (its recording
begins at that observation), it is on no mapped carrier, or it is on a carrier whose association
with the mark is not observed; where the one before shows it on a carrier the mark is observed not
to mark, or already within the region the event enters, it is not that mark's event. Which mark
governs is read through the same carrier: where a mark's association with that carrier is not
observed, whether the mark governs is unknown; where the mark's entrances are observed, so that its
list is complete, and exclude that carrier, the mark does not govern that approach, the duty's place
is read from the other places the words list, in their order, and the duty is not unknown on that
ground. Missing evidence makes the duty unknown only where the verdict depends on it: a recorded act at a place known
to govern, a duty that does not arise, and an association the source excludes are decided
whatever the missing fact would be; where the verdict does turn on a missing direction, association
or observation, the duty is unknown, never decided from a distance alone or from the absence of a
record. Words that state their own occurrence, timing or exception govern instead, written with
their own window. This reading fixes the time of a duty, a distinction of the driving task: it is a
modelling convention the operator adopts for the whole corpus, not an abstraction of an incidental
word, and it relaxes no check of which place governs, the act, or the road users it concerns.

**A distance read along a carrier** — where a rule reads a distance along the way (`prim.region_offset_along`, `prim.region_gap_along`), or reads which side of a place the road user is on (`prim.region_offset_along`), the axis is the designated direction of a carrier (`st.lane_direction`), never the road user's heading or velocity. `prim.region_gap_along` uses heading only to place the body outline; `prim.region_offset_along` uses the reference point. A carrier has one direction, and a bend is written as carriers that are segments, each with its own direction, so on a bend the measure is taken along the direction of the segment the rule reads, not along the arc. The rule's reading states how it chooses that carrier from the place it judges and, where the road user occupies several such carriers, how its duty is decided across them. Where no such carrier has a direction, the measure is unknown, never read along the heading instead. A bound across the direction, such as how far to the side the place may lie, is the rule's own, written with its own atoms; where the rule cannot determine it, the duty is unknown.

**Adjacent intersections along a way** — where words place a road user between two adjacent
intersections, a rule reads adjacency through existing atoms: the road user occupies a directed
carrier and no intersection (`rel.occupies`); two intersections lie on that carrier's way
(`st.on_way`), one ahead of the road user and one behind it along the carrier
(`prim.region_offset_along`, compared with zero), and no intersection of that way has an offset
between theirs. The offsets order intersections on the carrier's straight axis, not along the path
of a curved way. A rule uses this reading where that axis preserves the intersections' order along
the way, and discloses this assumption in its reading.

**Concepts** (`drv`) — manoeuvres, states of motion, road configurations and relations between
road users over time (a stop, a turn, a pass, a following gap, a laned roadway) are not atoms.
They are concept nodes the pipeline defines over atoms, primitives and other concepts, each with a
contract of its own, accepted like a rule and called by id (`drv.<family>.<name>`); a rule never
rebuilds one inline.

**Dataset fields** — any edge label, trigger region, render distance, band label or node name of
a particular scene-graph format. These are how a source grounds an atom; they belong in the
adapter and its manifest, never in a rule.

**Approved abstractions with partial coverage** — the kinds of words the operator has approved a
rule to omit across the corpus and has designated as a limitation to be signalled downstream with
each verdict; each is under an id. A rule that omits words under one declares it on the span whose
words it omits, as a narrowing of kind `abstraction` naming the id, and names the id in its
`abstractions`. Such a rule is partial coverage: each verdict it gives, and each verdict of a rule
that reads it, is reported as a verdict on the conduct the rule checks under that abstraction, never
as full compliance with the law. A scope reading the operator has approved within the task scope
without that designation — the readings above of a clearly marked marking, of a state of the road
surface through its barrier or warning, and of the posture of a hand signal — is not an entry here:
it is written once in this section and disclosed as the rule's reading, and the rule's verdicts
under it are complete within the approved task scope, which is not a verification of every qualifier
the words state. No abstraction or scope reading relaxes a check of the act, the place, its time or
the road users the duty concerns; words of a kind neither listed here nor read in this section are
carried, or stay a gap or unresolved.

| id | scope |
|---|---|
| `equipment_specification_of_observed_use` | where a statutory equipment specification qualifies an observed act of using that equipment, the rule checks the act (e.g. that a lamp is in use) and omits whether the equipment meets the specification. It never omits the subject's identity, the timing, the place, or the driving conduct required; an unobserved class stays unknown. A rule that uses it is partial coverage. |

## 10. Primitives (`prim`) — computations the formula language cannot express

A primitive is a geometric computation over atoms with no legal word in it, defined once in Core
with its parameters exposed. A concept or a rule calls it by id; the set is closed, and a need
for another is a gap for the operator, never a definition written during a run.

`heading_since` (`Term.headingSince`) is a construct of the formula language, not an atom an
adapter supplies and not a primitive: the signed heading change of a road user since a formula
last became true, integrated from `kin.yaw_rate` with a step bound. It recognises no manoeuvre;
the formula that marks the onset does. `prim.heading_change`, over a fixed window behind each
observation, is not a stand-in for it.

| id | contract | parameters | result unit | parameter units |
|---|---|---|---|---|
| `prim.heading_change` | the signed heading change (degrees, left positive) of a road user over the window behind the observation, integrated from `kin.yaw_rate`, the window cut at the first observation (no rotation before the trace is assumed); unknown where the window is sampled too sparsely or a yaw rate is missing | the window length (time) | deg | s |
| `prim.closest_approach_within` | under constant velocities, the centres of two road users approach each other at some time between the observation and the horizon **Not a stand-in for:** contact between bodies, the clearance between bodies, or the danger of a crash — it is computed from the centres under constant velocities, and alone establishes none of them | the horizon (time) | boolean | s |
| `prim.closest_approach_time` | the time from the observation at which the two centres are closest, under constant velocities; undefined when they do not approach within the horizon **Not a stand-in for:** contact between bodies, the clearance between bodies, or the danger of a crash — it is computed from the centres under constant velocities, and alone establishes none of them | the horizon (time) | s | s |
| `prim.closest_approach_distance` | the centre distance at that closest approach; undefined when they do not approach within the horizon **Not a stand-in for:** contact between bodies, the clearance between bodies, or the danger of a crash — it is computed from the centres under constant velocities, and alone establishes none of them | the horizon (time) | m | s |
| `prim.conditions_hold` | the structured conditions of a device (`dev.zone_sign`, `dev.regulatory_sign`) hold at the observation for a road user: `env.civil_time` falls in one of its time windows on one of its days (a calendar class is an assumption), and any occupancy or class condition is met | — | boolean | — |
| `prim.region_lateral_offset` | the signed lateral offset (m, left positive) of a structure region from a road user: the component, perpendicular to the road user's heading, of the vector from its reference point to the point of the region's boundary nearest that reference point; zero where the reference point lies inside the region; where several boundary points are equally nearest, their common component, and undefined where their components differ; unknown where the position, the heading or the boundary is absent | — | m | — |
| `prim.region_offset_along` | the signed distance (m) from a road user's reference point (`kin.position`) to a structure region (`st.region_geometry`), measured along a carrier's designated direction (`st.lane_direction`) on the straight line through the reference point parallel to that direction. The region is a closed set: a vertex the line only touches and an edge it runs along are points of it the line meets. Zero where the reference point lies in the region or on its boundary; where every point of the region on that line lies ahead, the distance to the nearest of them (positive); where every one lies behind, minus the distance to the nearest (negative); where the line does not meet the region, the value comes from the region's projection on the direction, the interval [lo, hi] of the signed distances of its points along it: lo where lo > 0 (all of the region ahead), hi where hi < 0 (all behind) — a projection gap, not a distance along the line, so the value may jump where the line starts or stops meeting the region, while its sign gives the side in both cases; undefined where the line meets the region both ahead and behind (the reference point lies in an opening of the region), where it misses the region and [lo, hi] spans or touches zero, and where the boundary is not a simple polygon (empty, fewer than three vertices, zero area, or crossing or touching itself); unknown where the position, the direction (a zero vector included) or the boundary is absent; independent of the boundary's start vertex and orientation. The direction is read normalised as `st.lane_direction` is, with Core's micrometre-rounded square root, and the distance is counted in lengths of that normalised vector (between 1 and 1 + 2·10⁻⁶ m), so it carries that rounding. It is a geometric quantity only: it does not establish that the road user is on the carrier, that the region marks the carrier's entrance, that the whole body has crossed the region, or that a crossing happened between observations; a caller states those with its own relations, footprint occupancy and temporal formulas; a distance to the region is read from `st.region_geometry`, never from this value | — | m | — |
| `prim.region_gap_along` | the gap (m) between a road user's body and a structure region along a carrier's designated direction (`st.lane_direction`): the distance between the interval that the road user's body outline covers on that direction and the interval that the region's boundary (`st.region_geometry`) covers on it; zero where the two intervals share a point, so that a body abreast of the region reads zero however far across the direction the region lies; positive otherwise, whether the region lies ahead or behind; never negative, and it gives no side. The axis is the carrier's direction alone, never the road user's heading or velocity: the body outline is the footprint placed by the road user's position, heading and extent (`kin.position`, `kin.heading`, `kin.extent`), and its heading serves only to place that outline, so a body standing at an angle to the carrier changes the interval the body covers, not the direction measured along. The carrier is an argument; the value does not establish that the road user is on the carrier, and which carrier a rule reads is stated by the rule. Unknown where the position, the heading (a zero vector included) or the extent is absent, where the carrier has no direction (a zero vector included), and where the region has no recorded boundary or an empty one: a region given only by its reference point reads unknown, never measured from that point. Any non-empty boundary is measured by its vertices, simple or not; the value does not depend on the direction's sense or scale, or on the boundary's start vertex or orientation. The direction is read normalised as `st.lane_direction` is, and the gap is counted in lengths of that normalised vector, so it carries that rounding. It carries no bound across the direction and no distance threshold: how far to the side the region may lie, and how large a gap counts, are the calling rule's, written with its own atoms and parameters **Not a stand-in for:** the ground distance between the body and the region (`st.region_geometry`), which also counts the separation across the direction; the separation across the road user's heading (`prim.region_lateral_offset`); the signed distance from the reference point along the carrier (`prim.region_offset_along`); occupancy (`rel.occupies`); or the overlap of two road users' bodies (`rel.longitudinal_overlap`) | — | m | — |

## 11. Units of the measured atoms

The unit of the value a formula reads from a measured atom, by the name a formula uses
(`Term.measure`); a vector atom's components share its unit. `1` marks a count, a ratio, a
direction or an ordinal, which carry no unit; `1/m` is a reciprocal length; `kg` is a mass. A primitive's units are
the last two columns of §10. These units type a comparison: two sides of a comparison, of a sum
or of the branches of a selection have the same unit.

| id | measure | unit |
|---|---|---|
| `kin.time` | `kin_time` | s |
| `kin.position` | `kin_position` | m |
| `kin.heading` | `kin_heading` | 1 |
| `kin.velocity` | `kin_velocity` | m/s |
| `kin.speed` | `kin_speed` | m/s |
| `kin.accel_longitudinal` | `kin_accel_longitudinal` | m/s² |
| `kin.yaw_rate` | `kin_yaw_rate` | deg/s |
| `kin.extent` | `kin_extent` | m |
| `kin.steer_angle` | `kin_steer_angle` | deg |
| `kin.path_length` | `kin_path_length` | m |
| `kin.gear` | `kin_gear` | 1 |
| `kin.throttle` | `kin_throttle` | 1 |
| `kin.service_brake` | `kin_service_brake` | 1 |
| `ru.occupant_count` | `ru_occupant_count` | 1 |
| `ru.unladen_mass` | `ru_unladen_mass` | kg |
| `ru.rider_posture` | `ru_rider_posture_hands_on_controls` | 1 |
| `ru.electric_bicycle` | `ru_electric_bicycle_class` | 1 |
| `st.lane_direction` | `st_lane_direction` | 1 |
| `st.lane_adjacency` | `st_lane_adjacency` | 1 |
| `st.lane_adjacency` | `st_lane_adjacency_ordinal` | 1 |
| `st.lane_adjacency` | `st_lane_adjacency_count` | 1 |
| `st.lane_width` | `st_lane_width` | m |
| `st.curvature` | `st_curvature` | 1/m |
| `st.grade` | `st_grade` | 1 |
| `st.sight_distance` | `st_sight_distance` | m |
| `st.sight_along_way` | `st_sight_along_way` | m |
| `st.parking_space` | `st_parking_space_angle` | deg |
| `st.parking_space` | `st_parking_space_axis` | 1 |
| `st.region_geometry` | `st_region_geometry` | m |
| `st.region_geometry` | `st_region_geometry_distance` | m |
| `dev.position` | `dev_position` | m |
| `dev.speed_limit_sign` | `dev_speed_limit_sign_value` | m/s |
| `dev.regulatory_sign` | `dev_regulatory_sign_legend_angle` | deg |
| `dev.zone_sign` | `dev_zone_sign_duration_limit` | s |
| `env.visibility` | `env_visibility` | m |
| `env.civil_time` | `env_civil_time` | 1 |
| `rel.centre_distance` | `rel_centre_distance` | m |
| `rel.surface_gap` | `rel_surface_gap` | m |
| `rel.longitudinal_overlap` | `rel_longitudinal_overlap` | m |
| `rel.bearing` | `rel_bearing` | m |


### Formula language (`library/TrafficSpec/Core/Language/Formula.lean`; `Measure` from `Foundations/Time.lean`)
```lean
inductive Arg
  | var (name : String)      -- a bound variable
  | lit (value : String)     -- an enumeration value, spelled as in the ontology
  | nat (n : Nat)

inductive CmpOp
  | lt | le | eq | ge | gt

inductive Measure
  | time | path

inductive Conduct
  /-- The road user at rest. -/
  | halt

inductive Purpose
  /-- The rule states an instruction a traffic-control device governing the road user gives it. -/
  | deviceInstruction
  /-- The rule constrains where, when or how long a road user may stand or be parked. -/
  | standingOrParking

inductive RuleScope
  /-- Every rule. -/
  | every
  /-- The rules whose subject binder's class names the aggregate id. -/
  | subjectClass (aggregate : String)
  /-- The rules whose subject binder's class names the aggregate id, each read with that class not
      required of the road user: their duties bind a road user of another class. -/
  | asClass (aggregate : String)
  /-- The rules that declare the purpose. -/
  | purpose (p : Purpose)
  /-- The rules whose subject binder's class names the aggregate id and that declare the purpose,
      each read with that class not required of the road user. -/
  | asClassPurpose (aggregate : String) (p : Purpose)

mutual
  /-- A quantity. -/
  inductive Term
    | lit (q : Q) (unit : PUnit')                            -- written through a Units constructor
    | param (name : ParamName)                               -- a reading parameter
    | measure (atom : String) (args : List Arg)              -- a measured atom (Option Q or Option Nat)
    | quantity (concept : String) (args : List Arg) (params : List Term)   -- a Q-valued derived concept
    | distanceWhile (subject : String) (φ : Formula)         -- path length over which φ has held continuously
    | sinceRise (φ : Formula)                                -- time elapsed since φ last became true (since the first observation where φ holds from it)
    | headingSince (subject : String) (maxStep : Term) (ψ : Formula)   -- the heading change of subject since ψ last became true
    | aggregate (op : AggOp) (var : String) (φ : Formula) (t : Term)   -- op of t over the road users var of the scene satisfying φ
    | add (a b : Term)
    | sub (a b : Term)
    | mul (a b : Term)
    | div (a b : Term)
    | neg (a : Term)
    | abs (a : Term)
    | cond (φ : Formula) (a b : Term)                        -- a where φ holds, b where it does not
  /-- A three-valued statement about the trace at an instant. -/
  inductive Formula
    | tt
    | ff
    | atom (name : String) (args : List Arg) (params : List Term)   -- a Boolean atom; params for tolerances
    | cmp (lhs : Term) (op : CmpOp) (rhs : Term)
    | asm (id : AsmId)
    | intent (id : IntId) (who target : Arg)                 -- the declaration current here: road user `who` intends `id` at region `target`
    | fact (id : FactId) (subjects : List Arg)               -- the source's declaration here of `id` for its subjects: road users in order, a region
    | same (a b : Arg)                                        -- the two variables denote the same entity
    | not (φ : Formula)
    | and (φ ψ : Formula)
    | or (φ ψ : Formula)
    | implies (φ ψ : Formula)
    | always (φ : Formula)                                    -- from now to the end of the trace
    | eventually (φ : Formula)                                -- φ here or at some later observation, to the end of the trace
    | until (φ ψ : Formula)                                   -- strong until, future
    | since (φ ψ : Formula)                                   -- past mirror of until
    | holdsFor (m : Measure) (d : Term) (subject : String) (φ : Formula)   -- φ at every observation in the window behind
    | within (m : Measure) (d : Term) (subject : String) (φ : Formula)     -- φ at some observation in the window ahead
    | onceWithin (m : Measure) (d : Term) (subject : String) (φ : Formula) -- φ at some observation in the window behind
    | untilWithin (m : Measure) (d : Term) (subject : String) (φ ψ : Formula)   -- ψ at some observation in the window ahead, φ at every one before it
    | atLast (m : Measure) (d : Term) (subject : String) (ψ φ : Formula)   -- φ at the last observation in the window behind at which ψ held
    | count (edge : Formula) (sinceφ : Formula) (op : CmpOp) (n : Nat)   -- rising edges of `edge` since `sinceφ` became true (start of its latest run, the first observation where that run reaches it); `n` is a literal in unit count
    | durationWithin (w : Term) (step : Term) (φ : Formula) (op : CmpOp) (bound : Term)
    | rises (φ : Formula)                                     -- φ here and not at the previous observation
    | definedWhen (pre φ : Formula)                           -- φ where `pre` holds; unknown (undefined) where it does not
    | derived (concept : String) (args : List Arg) (params : List Term)   -- a Boolean derived concept
    | rule (id : String) (map : List (String × String))       -- another rule complied with (not engaged counts as complied)
    | ruleApplies (id : String) (map : List (String × String)) -- another rule engaged (its binders' classes and applicability hold)
    | requiredBy (conduct : Conduct) (who : String)
    | lawful (scope : RuleScope) (who : String)
    | ruleCase (id : String) (name : String) (map : List (String × String))
    | existsUser (var : String) (φ : Formula)                 -- some road user present in the scene
    | forallUser (var : String) (φ : Formula)
    | existsRegion (kind : Arg) (var : String) (φ : Formula)
    | forallRegion (kind : Arg) (var : String) (φ : Formula)
    | existsDevice (kind : Arg) (var : String) (φ : Formula)
    | forallDevice (kind : Arg) (var : String) (φ : Formula)
end
```
Notes. `Arg.var` names a binder or a quantifier variable; `Arg.lit` an enumeration spelling or an
attribute selector (`"x"`, `"y"`, `"width"`, `"length"`, `"lateral"`, `"longitudinal"`, a side);
`Arg.nat` a count. Quantifiers `existsRegion k v φ`/`forallRegion` range over the scene's structures of
kind `k` (an `Arg.lit` spelling, or a concept's literal formal) or of a kind that refines `k`, and the
structures that may be of it where the source cannot tell; `existsDevice`/`forallDevice` over its
devices of a kind, `existsUser`/`forallUser` over its road users, the bound ones included (`same a b`
excludes the subject); the variable is an `Arg.var` inside `φ`. `rises φ` is φ here and not at the
previous observation; `definedWhen pre φ` is undefined (unknown) where `pre` fails; `Term.sinceRise φ`
the seconds since φ last became true; `Term.headingSince x step ψ` the heading change of `x` since ψ last
became true (zero at the onset, unaffected by ψ turning false; `step` is a time parameter bounding the
integration interval, not a window and not a look-back length); `Term.aggregate op v φ t` the min/max/median/count of `t` over the
road users `v` satisfying φ. `Term.cond φ a b` is `a` where φ holds and `b` where it does not; a
comparison over it is decided wherever both selections decide it alike, so a condition that selects
among bounds is written with it. `holdsFor m d s φ`: φ held at every observation in
the window of length `d` (a `Term`, usually `.param`) behind, measured in time or path of subject `s`:
`m = .time` is the last `d` seconds, `m = .path` the last `d` of distance the subject travelled, so a
window the words state as a distance travelled is a `.path` window;
`within` looks ahead; `atLast m d s ψ φ`: φ at the last observation in the window behind at which ψ held
(false where ψ held at no observation of the window). Every window is restricted to the recording: `holdsFor` is false
until its length has elapsed since the first observation (for `m = .path`, until the subject has travelled `d`);
`onceWithin m d s φ`: φ at some observation of the window behind, the window cut at the first observation (false
where φ was not observed there). A witness of a rule that looks back names `window`.
`rule id map` / `ruleApplies id map`: `map` pairs
the composed rule's binder names with this rule's variables. `requiredBy k who` and `lawful scope who` name no
rule: they read the rules of the library (the cases they declare, their verdicts) for the road user `who`.
`ruleCase id name map` reads the case `name` rule `id` declares, mapped like `ruleApplies`: a composition.

### What a formula may not say (`Language/RuleEval.lean`, `Language/Formula.lean`, `Language/Concept.lean`)
The static checks a rule and a concept are held to before any trace, and what Core states a formula may not do with the constructors it restricts:
- `Rule.check`: Every defect a rule has before any trace; empty for a rule the evaluator will never report `malformed` or `unboundVariable` on: an empty id; no binder, or one unnamed or named twice; an assumption, intention or fact read but not declared, or an intention or fact id ill-formed; a fact whose subjects are not one or two distinct bound road users or regions, at most one a region; an operationalization bounded by nothing, or by a name that is no atom, primitive or concept; a name no table knows; an atom, measure, primitive or concept given the wrong number of arguments; an unbound variable, or one of the wrong sort where a track, region or device is read (such a position takes a variable, never a spelling or a number; a literal position takes no variable); a spelling no enumeration decodes; a quantifier kind that is not a spelling; a parameter of an atom or a call, or a window's length, that is not a constant term (a literal, a reading parameter, or arithmetic over them); a heading change's or a sampled duration's step bound that is not a literal or a reading parameter, or a literal one not strictly positive; a sampled duration compared by anything but `gt`, or whose bound is not a constant term; a declared intention read ahead of the judged observation; a declared intention read of a road user other than the subject (the first binder, where no quantifier hides it), in an `intent` leaf, through a composed rule that reads one with its subject mapped elsewhere, or by a rule-set operator naming another road user over a library a rule of which reads one; the distance travelled since the trace began read inside a search into the past; a composed rule not in the set, or a map that names a variable not bound to a track, misses one of its binders or names one it does not have; an id beginning with `#`; a rule-set operator whose road user is not a bound track; a case that reads a rule-set operator or a case, is unnamed, ill-named or named twice; a case requiring a conduct declared by a rule that uses a rule-set operator (it would be in no set); a permission whose obligation is not `tt`, that permits nothing or requires something; a class that reads a rule-set operator or a case; a case read of a rule that declares no such case; a purpose declared twice. `regions` names variables the caller binds to regions: the region formals of a concept's instance, which alone may then have no binder.
- `Concept.check`: Every defect a concept has before any trace: an empty id; a formal or a parameter named twice; a parameter named as a reading's, or a body parameter that is no formal parameter; a literal formal that admits no value; a composed rule, a rule-set operator, a declared intention or a declared fact in the body (a concept reads none of them); a referenced concept unknown, or a reference cycle; and, on every admissible instantiation of its literal formals with its calls expanded, every defect `Rule.check` finds in a formula and a call whose arguments do not fit the callee's formals.
- `Term.headingSince`: The signed heading change (degrees, left positive) of `subject`, integrated from its yaw rate, since ψ last became true: from the latest observation at which ψ rose definitely (false at the observation before, true there), or from the first observation where ψ has been true from it (no onset asserted there), counted from zero at that observation. ψ turning false does not end it, nor does a stop; only the next definite rise of ψ starts it again. Unknown where an unknown value of ψ could hide the start, where ψ has held at no observation so far (`undefined`), where an interval between consecutive observations from the one before the start onwards is longer than `maxStep`, or where a yaw rate since the start is missing. `maxStep` is a literal or a reading parameter, a time, strictly positive: the sampling standard of the integration, not a window and not a bound on how far back the onset may lie.
- `Term.div`: `a / b`, unknown wherever `b` is zero. Its divisor reads no measured atom: a measurement can be zero (a straight way's curvature, a halted road user's speed), so a bound on a ratio is written as a bound on a product (a ratio below a bound is the dividend below the bound times the divisor).
- `Formula.durationWithin`: The time φ held in the window of length `w` behind the judged observation, as the trace's samples show it, compared by `op` with `bound`. Observation `k` stands for the interval since the observation before it (the first observation for nothing): that interval counts as held where φ is true at `k` and the interval is at most `step`, as not held where φ is false at `k` and the interval is at most `step`, and as either where φ is unknown at `k` or the interval is longer than `step`; the part of the window before the first observation counts as not held. True where every such reading satisfies the comparison, false where none does, unknown otherwise (`samplingGap`, φ's reasons). `w`, `step` and `bound` are times; `step` is a literal or a reading parameter, strictly positive: the longest interval taken as one sample, not evidence that no observation is missing. Every verdict that reads it, directly or through another rule, is marked `sampled_duration`.
- `Formula.requiredBy`: Some rule of the library requires `conduct` of road user `who` here: a case of that rule requiring that conduct holds (its binders' classes, its applicability and the case's situation), with `who` its subject and its other binders any other road users of the scene, pairwise distinct. The library is the run's rules that are no surrogate and use no `requiredBy` or `lawful`, themselves or through a rule they compose. False where no such case holds; unknown where the library declares no case requiring `conduct`, where the run declares the set incomplete, or where a case that could hold is unknown.
- `Formula.lawful`: Road user `who` complies here with every rule of `scope` engaged for it: each rule's verdict here, with `who` its subject and its other binders any other road users of the scene, pairwise distinct, is compliant or not applicable. The scope is drawn from the run's rules that are no surrogate and no permission, those that read `lawful` themselves included: their verdicts are the least fixed point, so a verdict that depends on itself stays unknown. Never true where that is not known: unknown where the scope holds no rule, where the run declares the scope incomplete, or where such a verdict is unknown.
- `Formula.ruleCase`: The case `name` that rule `id` declares holds (its binders' classes, its applicability and the case's situation), its binders mapped as for `ruleApplies`: the specific situation a rule provides for, read where another rule's words except it.
- `ArgSort.literal`: A literal formal is read only where a spelling is expected: the kind of a quantifier, or a literal argument of an atom or a primitive. No operator compares it with a spelling (`same` compares two bound variables), so a body decides alike for every value except through such a reading; notions that differ only by the value are separate concepts.


### Concepts (`Language/Concept.lean`): the `Concept` a concept file declares, the `Instance` its witnesses build
```lean
inductive ArgSort
  | track
  | region
  | literal (values : List String)
  | nat

structure ConceptParam where
  name : ParamName
  unit : PUnit'

inductive ConceptBody
  | formula (φ : Formula)
  | quantity (t : Term)

structure Concept where
  id : String                          -- drv.<family>.<name>
  contract : String
  definition : Option String := none   -- the corpus definition the contract quotes, when it has one
  args : List (String × ArgSort)
  params : List ConceptParam
  body : ConceptBody
  residues : List String := []
  narrowings : List Narrowing := []
  supersedes : Option String := none

structure Instance where
  name : String
  concept : String                          -- the concept id
  literals : List (String × String) := []   -- literal formal ↦ spelling
  nats : List (String × Nat) := []
  params : List (String × Term) := []       -- formal parameter ↦ a constant term
  bounds : Option (Term × Term) := none     -- a quantity: the value lies in [lo, hi]
```
A rule calls a concept by its Lean name (the id with `.` → `_`): `.derived "drv_<family>_<name>" args params`
for a formula concept, `Term.quantity "drv_<family>_<name>" args params` for a quantity; `args` fill the
formals in order (a track formal takes a variable bound to a road user, a region formal a variable bound
to a region — the one the caller singles out, bound by its own region quantifier — a literal formal a
spelling among its values, a nat a count; each variable's innermost binding decides its sort, and the
gate checks every call against these sorts), `params` fill the formal parameters in order with constant
terms (`.param "p.…"` of the reading,
or a declared literal). Inside a concept's body every `.var` is a formal or bound in the body and every
`.param` is a formal parameter: a body never names a reading parameter. The call is expanded before
evaluation, so its atoms count as the caller's.

A caller states a condition on what a concept denotes only through what the concept exposes: the
road users and regions it passes as formals, and the parameters it fills. It cannot restrict a road
user, a region or a device that the body binds itself. Where the contract leaves a condition on such
a bound object to the caller (the class of the road users counted, the kind of a region the body
finds, the motion of the others), the concept exposes the object as a formal, or the quantifier or
count moves to the caller and the concept states the relation for one bound object. A concept whose
contract itself states the full range of its quantifier (every road user of the scene, whatever its
class; every region of a kind the body names) keeps its quantifier and any class condition the
contract states. A quantifier moved to the caller keeps its scope and its order relative to the
other quantifiers, the logical operators and the time operators the contract states: the concept
states the relation at one observation; what the contract puts around the quantifier ("at every
observation of the window, some road user") stays around the caller's quantifier, and what it puts
inside ("one road user, at every observation of the window") stays inside; the caller's bound
variable takes a name no other binder of the formula uses. A literal formal admits only the
spellings of Core's enumerations, never an aggregate id. When a member's class is left to the
calling law, that law states the class of an exposed track with its own admitted aggregate.


### Concept catalogue (accepted concepts; call by Lean name = id with `.` → `_`)
`callers in a current plan` counts the accepted nodes, this run's and its base run's, that call the concept directly and are current: not fenced, and listed in their law's current plan (a node of a law this run does not plan is its base run's current record). A fenced node, an accepted node its law's current plan no longer lists, and a node of a law being planned again or waiting for the operator are not counted.

| id | kind | contract | definition | args | params | reads | calls | callers in a current plan |
|---|---|---|---|---|---|---|---|---|
| `drv.interaction.abreast` | formula | Road user a rides abreast of road user b at the observation: the two are side by side in one rank, travelling the same way. Observed as: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero); their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned); and the gap between their bodies across a's heading (rel.surface_gap, lateral component, m) is at most lateral_gap, the largest spacing at which two bodies side by side still form one rank. It is a state at the observation: false where the projections share no length, where the headings are not aligned or where the lateral gap exceeds lateral_gap; unknown where the overlap, the alignment or the gap is unobserved. Not denoted: whether either road user moves or how fast, the lane or region either occupies, the class of either, or how many road users ride in the same rank. |  | a:track, b:track | heading_tolerance (ratio), lateral_gap (m) | rel.longitudinal_overlap, rel.same_direction, rel.surface_gap | no concept | 3 |
| `drv.interaction.in_path_ahead` | formula | Road user b lies in road user a's path ahead at the observation: b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component is at most half the sum of a's width and b's width (kin.extent, read as full widths). It is a state at the observation: false where b lies beside a, behind a, or farther to the side than that half sum; unknown where the bearing or either width is unobserved. Not denoted: how far ahead b lies or the gap between the bodies, whether either moves or in which direction, the lane or region either occupies, whether a's path bends, or whether the bodies touch. |  | a:track, b:track |  | kin.extent, rel.bearing | no concept | 48 |
| `drv.interaction.passes_alongside` | formula | Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way. |  | a:track, b:track | heading_tolerance (ratio), speed_tolerance (m/s) | kin.speed, rel.longitudinal_overlap, rel.same_direction | no concept | 11 |
| `drv.interaction.passes_from_behind` | formula | Road user a passes road user b from behind at the observation: a draws wholly ahead of b, measured along b's heading, having come up from wholly behind b. It is an event, true at the observation at which a lies wholly ahead of b along b's heading and did not at the observation before, where a lay wholly behind b at some earlier observation and was not wholly behind it at any observation since, and where the headings of a and b are aligned at the observation (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned). Wholly ahead: a lies in front of b in b's frame (rel.bearing of a from b, longitudinal component positive) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a, negative); wholly behind: the longitudinal component negative and no shared length. False at every other observation; unknown where the bearing, the overlap or the alignment, at the observation or at an observation the history depends on, is unobserved. Not denoted: on which side or in which lane a passes, how close it passes, whether b is moving or at rest, a road user moving the other way, or a road user never wholly behind b in the recording. **Review notes (not confirmed differences):** The body agrees with the contract on a two-observation pass with a large lateral offset: wholly behind followed by wholly ahead, with aligned headings.; The body correctly fails at the first observation when a is already wholly ahead and has never been wholly behind b in the recording. |  | a:track, b:track | heading_tolerance (ratio) | rel.bearing, rel.longitudinal_overlap, rel.same_direction | no concept | 5 |
| `drv.interaction.passes_oncoming` | formula | Road users a and b pass each other travelling opposite ways at the observation: their bodies are abreast, the projections of the two bodies on a's heading sharing a length (rel.longitudinal_overlap of a and b above zero), and their headings are opposed (rel.oncoming, with heading_tolerance the cosine of the largest angle off exactly opposed still counted as opposed). It is a state at the observation: false where the projections share no length or where the headings are not opposed; unknown where the overlap or the relation of the headings is unobserved. Not denoted: on which side of a the road user b lies, the lateral gap between them, whether either moves or how fast, the lane or region either occupies, or the class of either. |  | a:track, b:track | heading_tolerance (ratio) | rel.longitudinal_overlap, rel.oncoming | no concept | 1 |
| `drv.interaction.wholly_behind` | formula | Road user a lies wholly behind road user b at the observation, measured along b's heading: a is to the rear of b and no part of a's body is abreast of b's. Observed as: a lies to the rear of b in b's frame (rel.bearing of a from b, longitudinal component negative) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a negative). It is a state at the observation: false where a lies ahead of b or where the projections share a length; unknown where the bearing or the overlap is unobserved. Not denoted: how far behind a lies, on which side or in which lane, whether either moves or in which direction, or whether a later passes b. **Review notes (not confirmed differences):** Tested a road user with a large lateral offset whose longitudinal projection lies wholly behind the other user's projection. The body holds, agreeing with the contract; no lateral-alignment restriction was found. |  | a:track, b:track |  | rel.bearing, rel.longitudinal_overlap | no concept | 4 |
| `drv.lane.enters_neighbour_lane` | formula | Road user u moves from the lane origin into the lane target, the neighbouring lane of the same direction on the given side (left or right) of origin, at the observation: a lane change, read as the event at which u's body first reaches the neighbouring lane. It holds where u's footprint overlaps target here and did not overlap it at the previous observation (drv.position.enters_region), u's footprint overlaps origin here (rel.occupies), target is the side neighbour of origin (st.lane_adjacency), u's footprint overlaps no intersection of the scene (rel.occupies, st.intersection), and u travels along origin: its heading (kin.heading, read normalised) and origin's designated direction (st.lane_direction, read normalised) have a dot product of at least alignment_tolerance, the cosine of the largest angle between the heading and the lane's direction still counted as travelling along the lane. It is an event: true at the observation at which u's body reaches target only, false at the later observations at which u stays on target, and false where any of these conditions fails decidedly; unknown where one of them is unobserved and could change the answer. Not denoted: the onset of u's lateral motion before its body reaches target, whether u completes the move or returns to origin, a move into a lane of the opposite direction, onto a shoulder or a bicycle lane, or between lanes across a junction, the gaps to other road users, or the signal u shows. |  | u:track, origin:region, target:region, side:literal['left', 'right'] | alignment_tolerance (ratio) | kin.heading, rel.occupies, st.intersection, st.lane, st.lane_adjacency, st.lane_direction | `drv.position.enters_region` | 3 |
| `drv.motion.at_rest` | formula | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. | DEF-NRS-484A-255 | s:track | speed_tolerance (m/s) | kin.speed | no concept | 132 |
| `drv.motion.circulates_clockwise_about` | formula | Road user u travels clockwise about the reference point of region r at the observation, as seen from above in the world frame, in which counter-clockwise is the positive sense (as kin.yaw_rate counts it). It holds where the component of u's velocity (kin.velocity, m/s) perpendicular to the line from r's reference point (st.region_geometry) to u's reference point (kin.position), signed positive in the counter-clockwise sense about r's reference point, is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It is computed without a division: the cross product of the offset from r's reference point to u's reference point with u's velocity is negative, and its square exceeds the square of speed_tolerance times the squared length of that offset. It fails where that component is zero, positive, or within speed_tolerance of zero, so that motion straight toward or away from the reference point, a halt, and a reference point of u coinciding with r's all read false; it is unknown where u's position or velocity, or r's reference point, is unobserved. Not denoted: whether u is in r (its occupancy is the caller's), the radial part of u's motion, u's heading (the direction its body points), where in r its reference point lies, or for how long u has travelled so. |  | u:track, r:region | speed_tolerance (m/s) | kin.position, kin.velocity, st.region_geometry | no concept | 2 |
| `drv.motion.heading_change_since_entry` | quantity | The signed heading change (deg, left positive) of road user u since its footprint last entered region r: the change integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u entered r (drv.position.enters_region: its footprint overlaps r there and did not at the observation before), counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Leaving r, a halt or a reversal of motion does not end it; only the next entry of u into r starts it again. Undefined where u has entered r at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: whether u is in r now, the path it took, which way it left r, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds. **Review notes (not confirmed differences):** The body correctly returned 30 deg for an entry 1.5 seconds earlier with step = 1000 ms and observations every 500 ms; step did not act as a look-back window.; The body correctly returned -10 deg for a half-second of rightward yaw after entry, excluding the entry sample's earlier yaw.; The long pre-entry observation-gap case could not be evaluated because the harness required denser sampling across that gap. No divergence is claimed for it. |  | u:track, r:region | step (ms) | kin.time, kin.yaw_rate, rel.occupies | `drv.position.enters_region` | 9 |
| `drv.motion.heading_change_since_entry_into_kind` | quantity | The signed heading change (deg, left positive) of road user u since its footprint last came onto the regions of the kind given: integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u's footprint overlaps some region of that kind (rel.occupies) and overlapped none at the observation before, counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Moving from one region of the kind into an adjoining one while still overlapping one is no new entry, so a stay over several such regions is measured from its start. Leaving the regions of the kind, a halt or a reversal of motion does not end it; only the next entry onto regions of the kind, after overlapping none, starts it again. Where u overlaps such a region from its first observation, it is counted from that observation. Undefined where u has overlapped a region of the kind at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: which region of the kind u entered or occupies now, whether u is on one now, the path it took, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds. **Review notes (not confirmed differences):** The body agreed with the contract on the evaluated traces: zero at an initially occupied observation, continued accumulation across adjoining regions of the same kind, and continued accumulation after leaving.; Unknown occupancy immediately following known occupancy cannot itself hide a new entry. This case could not be evaluated: the harness classified its unknown result as incomplete occupancy observations.; When u first appears after the recording begins, already occupying the region, the contract specifies zero. The harness classified this test as incomplete occupancy observations, so no divergence was confirmed.; An overlong observation interval preceding a newly observed entry should not affect the zero value at entry. The harness rejected this test's unknown result as an insufficiently sampled look-back, so no divergence was confirmed. |  | u:track, kind:literal['centre_turn_lane', 'turn_lane', 'intersection'] | step (ms) | kin.time, kin.yaw_rate, rel.occupies | no concept | 3 |
| `drv.motion.moves_across_carrier` | formula | Road user u moves across the carrier c at the observation, at right angles to its axis: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the absolute value of the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is at most perpendicular_tolerance times its speed, perpendicular_tolerance being the cosine of the angle between the motion and the axis at or below which the motion counts as at right angles to it. False where u is at rest within speed_tolerance or its motion lies farther from the perpendicular; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), toward which side it moves, its heading (the direction its body points), or whether it reaches the far side. |  | u:track, c:region | speed_tolerance (m/s), perpendicular_tolerance (ratio) | kin.speed, kin.velocity, st.lane_direction | no concept | 1 |
| `drv.motion.moves_against_carrier` | formula | Road user u moves along the carrier c against c's designated direction at the observation: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is negative with an absolute value of at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the reversed direction still counted as against it. False where u is at rest within speed_tolerance, moves with the direction, or moves farther off the reversed direction; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether any road user travels on c, its heading (the direction its body points), or which side of a roadway c lies on. |  | u:track, c:region | speed_tolerance (m/s), alignment_tolerance (ratio) | kin.speed, kin.velocity, st.lane_direction | no concept | 8 |
| `drv.motion.moves_along_carrier` | formula | Road user u moves along the carrier c at the observation, in either sense: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and its direction of motion lies close to the axis of c's designated direction (st.lane_direction), read normalised: the absolute value of the component of its velocity (kin.velocity) along that direction is at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the axis still counted as along it. False where u is at rest within speed_tolerance or moves farther off the axis; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether it moves with or against c's direction, its heading (the direction its body points), or how far it has moved. |  | u:track, c:region | speed_tolerance (m/s), alignment_tolerance (ratio) | kin.speed, kin.velocity, st.lane_direction | no concept | 6 |
| `drv.motion.reversing` | formula | Road user u moves backwards at the observation: its motion points against the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, positive or within speed_tolerance of zero (a halt, forward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved backwards, where u is, or u's motion relative to a lane's direction. |  | u:track | speed_tolerance (m/s) | kin.heading, kin.velocity | no concept | 2 |
| `drv.motion.standing` | formula | The vehicle is standing at the observation, read as "the halting of a vehicle, whether occupied or not, otherwise than for the purpose of and while actually engaged in receiving or discharging passengers": the road user is at rest (drv.motion.at_rest, with speed_tolerance standing only for the source's speed resolution) and none of its doors is open (sig.door_open, on the traffic side or the curb side), an open door being the observable conduct of receiving or discharging passengers. It holds where the road user is at rest and no door is open; it fails where the road user is moving, or at rest with a door open; it is unknown where its speed is unobserved, or where it is at rest and the state of a door is unobserved. Not denoted: how long the halt has lasted, where the road user is, whether it is occupied, whether its engine runs or its parking brake is set, or why a door is open. | DEF-NRS-484A-250 | s:track | speed_tolerance (m/s) | kin.speed, sig.door_open | `drv.motion.at_rest` | 49 |
| `drv.motion.turns_to_opposite_direction` | formula | Road user u has turned so as to proceed in the opposite direction: "the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not", observed on its heading. It holds at the observation where the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) has a magnitude of at least reversal_heading_min and at most a full turn of 360 degrees less reversal_heading_min, reversal_heading_min being the heading change at or beyond which a turn counts as reversing the direction of travel; a change beyond that band is a loop that leaves u heading as before, and does not denote the concept. A turn made in several movements, with halts or backing between them, is counted alike, since the change integrates every movement within the window. The turn is recognized at the observation at which the heading change over the window first enters the band; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the change over the window stays in the band, and ends when the window no longer holds the turn; conduct before the window is not read. False where the magnitude lies below reversal_heading_min or beyond the band; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: where the turn is made (on a highway, in a lane, at an intersection), whether u moves on after it, its speed, the lanes or regions it uses, the class of u, or a reversal of motion without a change of heading (backing). | DEF-NRS-484B-077 | u:track | window (s), reversal_heading_min (deg) | kin.yaw_rate | no concept | 2 |
| `drv.position.enters_region` | formula | The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion. |  | s:track, r:region |  | rel.occupies | no concept | 31 |
| `drv.position.halted_short_of_entrance_mark` | formula | Road user u is at rest at the stopping place of its approach through the carrier c into the intersection x, at the observation. Its approach: u's footprint overlaps c and does not overlap x (rel.occupies), and c is a carrier whose entrance end is x (st.lane_enters). Its stopping place: a stop line (st.stop_line) or a crosswalk (st.crosswalk) that the source records as marking the entrance of c (st.entrance_of); or, where the source records that no stop line and no crosswalk marks the entrance of c (the entrance lists of the scene's stop lines and crosswalks observed), the edge of x itself. At the place: the place lies at or ahead of u's reference point along the designated direction of c (prim.region_offset_along of the place, at least zero), u's footprint overlaps neither a crosswalk taken as the place nor x (a stop line may be overlapped), and the ground distance between u's body and the place (st.region_geometry) is at most stop_point_tolerance, the bound within which a halt counts as made at the place. At rest: u's speed is within speed_tolerance, a magnitude standing only for the source's speed resolution (drv.motion.at_rest). It holds where u is at rest at one such place; it fails where u moves faster than speed_tolerance, where u's footprint is off c or on x, where c does not enter x, or where every such place lies behind u, is a crosswalk u's footprint overlaps, or lies farther from u's body than stop_point_tolerance; it is unknown where u's speed, an occupancy, the entry of c, a mark's association with c, the direction of c or a distance is unobserved and could change the answer. Not denoted: how long u has been at rest or when it halted, which device governs c, why u halted, u's heading, or whether u reached the place by moving forward. |  | u:track, c:region, x:region | speed_tolerance (m/s), stop_point_tolerance (m) | kin.position, kin.speed, rel.occupies, st.crosswalk, st.entrance_of, st.intersection, st.lane_direction, st.lane_enters, st.region_geometry, st.stop_line, st.travel_region | `drv.motion.at_rest` | 33 |
| `drv.position.lateral_intrusion` | quantity | The distance (m) by which road user u's body reaches across the boundary of region r lying beside it, measured across u's heading: half of u's full width (kin.extent, width) less the magnitude of the lateral offset of r from u's reference point (prim.region_lateral_offset). Positive where the side of u's body, taken as the line parallel to u's heading at half its width from its reference point, lies past r's boundary point nearest the reference point; zero or negative where it stops short, the magnitude of a negative value being the lateral clearance between that side and r. Where u's reference point lies inside r the offset is zero and the value is half u's width. Undefined where the lateral offset is undefined; unknown where u's position, heading or width, or r's boundary, is unobserved. Not denoted: the reach of the body's corners or of its front or rear (the side is read abeam the reference point only), on which side r lies, whether u occupies a lane or which one, or how long u has reached so. |  | u:track, r:region |  | kin.extent, kin.heading, kin.position, st.region_geometry | no concept | 1 |
| `drv.position.leaves_region` | formula | The road user leaves the region at the observation: its footprint does not overlap the region (rel.occupies) here and overlapped it at the previous observation, read as a rise of the absence of that occupancy. It is an event: true at the observation of leaving only, false at the later observations at which the road user stays outside the region and at every observation at which its footprint overlaps the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: entering the region, crossing a line or a mark, the region or way the road user goes to, or the direction of its motion. |  | s:track, r:region |  | rel.occupies | no concept | 10 |
| `drv.road.yield_controlled_carrier` | formula | The travel region c is a carrier whose traffic a device directs to halt or to give way before going on, at the observation: a stop sign (dev.stop_sign), a yield sign (dev.yield_sign), or a traffic signal head (dev.traffic_signal) displaying the state flashing_red governs c (dev.governs). False where no device of these kinds, in that state, is recorded as governing c and what each device present governs is observed; unknown where what a device present governs, or a governing head's state, is unobserved. Not denoted: where a halt is to be made, whether a road user on c halted or gave way, a steady red or any other signal indication, or which intersection c enters. |  | c:region |  | dev.governs, dev.stop_sign, dev.traffic_signal, dev.yield_sign, st.travel_region | no concept | 0 |


Definition: `DEF-NRS-484A-290`: “Traffic-control signal” means any official traffic-control device, whether manually, electrically or mechanically operated, placed or erected by a public authority or railroad, by which traffic is alternately directed to stop or proceed.

Users: `LVMC_11_30_020_o1`, `LVMC_11_30_020_o2`, `LVMC_11_30_070_A`, `NRS_484B_257_1_o1`, `NRS_484B_257_1_o2`, `NRS_484B_257_2_o1`, `NRS_484B_257_2_o2`, `NRS_484B_287_1c`, `NRS_484B_283_1a`

The concept is neither accepted nor depended on by an accepted record.


## Rules

1. **Fix the record, not the gate.** A claim no faithful body can use is dropped or replaced by the
   atom the body does read; a masked atom that cannot make the body unknown is replaced by one that
   can; a formal the body cannot honour is retyped where rule 3 allows it, and the record is
   replaced where it does not. Every change is a change to the record's
   words, and every element keeps a justification that quotes a contract.
   Reuse accepted concepts for any subexpression their contracts already supply: claim the
   concept and call it with the required arguments and parameter meanings, never copy its
   formula or quantity body. A concept never calls a rule; content requiring a rule's verdict
   belongs in the node's declared composition instead.
2. **A definition-born contract keeps its quotation of the definition** (at least three
   consecutive words, verbatim, in double quotation marks). The words around the quote state the
   notion as the atoms observe it and name every tolerance and window as a parameter; they may be
   reworded as rule 3 allows.
3. **What changes under the id.** A concept that is accepted, or that an accepted record
   depends on, keeps its contract text word for word, its formals and its parameters. Any other
   concept's planner contract may be reworded only to state the same notion in neutral, general
   terms, and its formals and parameters may change, where the laws that call it are planned again
   with it before it is coded; never to fit one law or keep a label's match, and never to name a
   figure, a place or a device. A notion that must change, or any other change to an accepted
   concept's contract or interface, is a new record under a new id, written as rule 5 writes a
   split, and the laws that used the concept go back to their planner. A reworded
   contract states what the concept denotes before how it is recognized, bounds an overshoot that
   stops denoting it, and keeps every boundary the concept needs: one the vocabulary cannot tell
   apart is a split, a withdrawal or a gap, never a deletion.
4. **The three scenarios stay**: `holds` → `compliant`, `fails` → `violated`, `blind` → `unknown`
   with `masked` naming atoms the body reads and whose absence leaves the body undecided.
5. **Split** when the notion is two notions the vocabulary carries apart — one per side, one per
   kind, where the body would have to tell a literal formal's spelling, which no formula can test:
   withdraw the record and write the new records, each under its own id, each a complete record in
   the schema below. The laws that used the concept go back to their planner to use the new ones.
6. **Withdraw** only when no split carries the notion: write the withdrawal with the atom or
   operator that is missing and the distinction of the driving task it would decide (the action a
   law requires or forbids, where it is required, its time or order, the road users it concerns, or
   whether a plan can be carried out); the laws that used the concept go back to their planner, and
   the operator sees it as a gap. That a word has no atom of its own is never, by itself, a reason
   to withdraw.
7. **Event-relative history.** When the words relate a condition or a prior act to an event, state
   the event, its recognition point and the relevant history boundary in the record and any concept
   contract. Use an observed onset where it is the boundary the words or the disclosed reading
   require. Do not use a sliding recognition window as the act's beginning, or discard evidence
   before the act begins when the words require prior conduct. Retain a fixed time or distance bound
   where the law requires it, or where a justified, parameterized observation or recognition bound
   is needed; state its purpose and follow the reading approval rules. Never derive a bound or an
   event onset from a recording's length, endpoints or identifier. Inputs missing or uncertain
   within the recording leave the dependent quantity or condition unknown where Core cannot decide
   it; history before the recording is not counted, so a search decides from what the recording
   holds. Other branches may still decide the verdict. If the formula language cannot express the
   required boundary, report an operator gap rather than change the meaning.
8. Decide; do not ask.

## Output

`record.jsonl`, one JSON object per line: the revised record in the concept-record schema below;
or a split or a replacement, `{"concept_id": "<id>", "withdraw": "<why it is two notions, or
another notion>", "replaced_by": ["<new id>", …]}` followed by one line per new record; or a
withdrawal, `{"concept_id": "<id>", "withdraw": "<why>"}`. The harness validates every record and,
if it names a defect, asks you once more with the defect; a record that keeps a defect fails the
concept. A revised record is coded, gated and passes the concept review again before it is
accepted.

```
concept_id, kind: "formula" | "quantity", contract, definition ("DEF-…" or null),
args[{name, sort: "track" | "region" | "literal" | "nat", values (literal only)}], params[{name, unit, meaning}],
act{boundary: "window" | "event", window (window only: the formal parameter in a unit of time that bounds the act), onset, recognition, extent, history} (a concept that recognizes an act over a stretch of time, and only such a concept: the words of the contract, verbatim, stating the act's observed beginning, its point of recognition, its extent, and the history boundary for conduct before it),
elements[{span (words of the contract, verbatim), atoms, concepts, justification}], residues[{span, why}],
literals[{value, unit, why}], scenarios[{name: "holds" | "fails" | "blind", expected, narrative, masked (blind only: a list of atom ids the body reads)}],
used_by[<node ids>], supersedes (null), counterexample (null), differs_from{concept, why} (only when the sorts and atoms match an accepted concept's)
```

Every entry of `args`, `params`, `elements`, `residues`, `literals` and `scenarios` is an object,
never a bare string; every element's `span` is a verbatim part of the contract; the blind scenario
masks atoms the elements claim.

## Finish

Finish when `record.jsonl` is written. No commentary outside it.


## Where to write

Working directory: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-002/repair/drv_control_stop_go_signal_operating`. Write `record.jsonl` there with the Write tool: one JSON object per line — the revised concept record with the same `concept_id`; or a split, `{"concept_id": "<id>", "withdraw": "<why the notion is two notions>", "replaced_by": ["<new id>", ...]}` followed by one line per new record; or a withdrawal, `{"concept_id": "<id>", "withdraw": "<why the notion cannot be defined over this vocabulary>"}`. Everything you may know is in this prompt: you read no file and the shell runs nothing.
