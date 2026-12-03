import TrafficSpec.Tests.Semantics
import TrafficSpec.Core.Runtime.Grounding
namespace TrafficSpec.Tests.Monotone
open TrafficSpec Units TrafficSpec.Semantics TrafficSpec.Temporal TrafficSpec.Tests.Semantics

-- The evaluation is monotone in the information order (unknown below true and below false) in
-- what `lawful` leaves read, which `lawfulFix` iterates: proved for the pointwise connectives and
-- the verdict, checked here on every refinement of small inputs for the operators over arrays and
-- for the rule evaluation that composes them. A refinement decides one unknown; monotone on every
-- such step is monotone, the order being transitive.

-- ---------------------------------------------------------------------------------------------
-- Proved: the pointwise connectives, the verdict, the incomplete set, the defined-when guard
-- ---------------------------------------------------------------------------------------------
/-- `a` is below `b`: unknown, or equal. -/
def Tri.le (a b : Tri) : Prop := a = .u ∨ a = b
def R.le (a b : R) : Prop := Tri.le a.v b.v

theorem not_mono {a b : Tri} (h : Tri.le a b) : Tri.le (Tri.not a) (Tri.not b) := by
  cases a <;> cases b <;> simp_all [Tri.le, Tri.not]
theorem and_mono {a a' b b' : Tri} (ha : Tri.le a a') (hb : Tri.le b b') : Tri.le (Tri.and a b) (Tri.and a' b') := by
  cases a <;> cases a' <;> cases b <;> cases b' <;> simp_all [Tri.le, Tri.and]
theorem or_mono {a a' b b' : Tri} (ha : Tri.le a a') (hb : Tri.le b b') : Tri.le (Tri.or a b) (Tri.or a' b') := by
  cases a <;> cases a' <;> cases b <;> cases b' <;> simp_all [Tri.le, Tri.or]
theorem implies_mono {a a' b b' : Tri} (ha : Tri.le a a') (hb : Tri.le b b') :
    Tri.le (Tri.implies a b) (Tri.implies a' b') := or_mono (not_mono ha) hb
theorem R_and_mono {a a' b b' : R} (ha : R.le a a') (hb : R.le b b') : R.le (R.and a b) (R.and a' b') := by
  simp only [R.le, R.and_v]; exact and_mono ha hb
theorem R_or_mono {a a' b b' : R} (ha : R.le a a') (hb : R.le b b') : R.le (R.or a b) (R.or a' b') := by
  simp only [R.le, R.or_v]; exact or_mono ha hb

/-- A verdict as a rule composed reads it (`Rule.asRAll`). -/
def asTri : Verdict → Tri
  | .compliant | .notApplicable => .t
  | .violated => .f
  | .unknown _ => .u
theorem verdict_mono {a a' o o' : R} (ha : R.le a a') (ho : R.le o o') :
    Tri.le (asTri (verdictAt a o)) (asTri (verdictAt a' o')) := by
  simp only [R.le] at ha ho
  rcases ha with h | h
  · simp [verdictAt, h, asTri, Tri.le]
  · rcases ho with g | g <;> simp only [verdictAt, h, g] <;> cases a'.v <;> simp [asTri, Tri.le] <;>
      cases o'.v <;> simp

/-- What a set the run declares incomplete makes of a value: `undecidable` becomes unknown. -/
def masked (undecidable : Tri) (x : Tri) : Tri := if x = undecidable then .u else x
theorem masked_mono (k : Tri) {a b : Tri} (h : Tri.le a b) : Tri.le (masked k a) (masked k b) := by
  rcases h with rfl | rfl
  · cases k <;> simp [masked, Tri.le]
  · exact Or.inr rfl
theorem definedWhen_mono {p p' x x' : R} (hp : R.le p p') (hx : R.le x x') : R.le (definedWhenR p x) (definedWhenR p' x') := by
  simp only [R.le] at hp hx
  rcases hp with h | h
  · simp [definedWhenR, h, R.le, Tri.le]
  · simp only [definedWhenR, h]; cases p'.v <;> simp [R.le, Tri.le, R.u] <;> exact hx

-- ---------------------------------------------------------------------------------------------
-- Checked: every one-step refinement of small inputs
-- ---------------------------------------------------------------------------------------------
def tris : List Tri := [.t, .f, .u]
def arrays : Nat → List (List Tri)
  | 0 => [[]]
  | n + 1 => (arrays n).flatMap fun xs => tris.map (· :: xs)
/-- Every `(x, y)` with `y` deciding one unknown of `x`. -/
def steps (n : Nat) : List (List Tri × List Tri) :=
  (arrays n).flatMap fun xs => (List.range n).flatMap fun k =>
    if xs[k]! == .u then [Tri.t, .f].map fun v => (xs, xs.set k v) else []
def toR (xs : List Tri) : Array R := xs.toArray.map fun v => if v == .u then R.u .outOfRange else ⟨v, []⟩
def leT (a b : Array R) : Bool := a.size == b.size && (a.zip b).all fun (x, y) => x.v == .u || x.v == y.v
def leQ (a b : Array QR) : Bool := a.size == b.size && (a.zip b).all fun
  | (.error _, _) => true | (.ok x, .ok y) => Q.eq x y | _ => false
def leE {α : Type} [BEq α] (a b : Array (Except UnknownReason α)) : Bool := a.size == b.size && (a.zip b).all fun
  | (.error _, _) => true | (.ok x, .ok y) => x == y | _ => false
def mono1 (n : Nat) (f : Array R → Array R) : Bool := (steps n).all fun (x, y) => leT (f (toR x)) (f (toR y))
/-- A two-operand operator, a refinement of either operand at a time. -/
def mono2 (n : Nat) (f : Array R → Array R → Array R) : Bool :=
  (steps n).all fun (x, y) => (arrays n).all fun z => leT (f (toR x) (toR z)) (f (toR y) (toR z)) && leT (f (toR z) (toR x)) (f (toR z) (toR y))

def half : Q := Q.mk' 1 2
def at_ (xs : List Q) : Array (Option Q) := (xs.map some).toArray
-- evenly sampled, a gap wider than half of most windows, a missing position
def posA : Array (Option Q) := at_ [Q.zero, half, Q.ofInt 1, Q.mk' 3 2]
def posB : Array (Option Q) := at_ [Q.zero, half, Q.mk' 5 2, Q.ofInt 3]
def posC : Array (Option Q) := #[some Q.zero, none, some (Q.ofInt 1), some (Q.mk' 3 2)]
def poss : List (Array (Option Q)) := [posA, posB, posC]
def lens : List Q := [Q.zero, half, Q.ofInt 1, Q.ofInt 2, Q.ofInt 10]
def w3 (p : Array (Option Q)) : Array (Option Q) := p.extract 0 3
def miss : UnknownReason := .outOfRange

#guard mono1 4 alwaysAll && mono1 4 eventuallyAll && mono1 4 onceAll && mono1 4 risesAll && mono1 4 (prevAll (R.u (.absentAtom "p")))
#guard mono2 3 untilAll && mono2 3 sinceAll && mono2 3 zipAnd && mono2 3 zipOr && mono2 3 zipImplies
#guard mono2 3 (fun a b => allOf 3 [a, b]) && mono2 3 (fun a b => anyOf 3 [a, b])
#guard poss.all fun p => lens.all fun d => mono1 4 (holdsForAll p d "h" miss) && mono1 4 (withinAll p d "w" miss)
#guard poss.all fun p => lens.all fun d => mono2 3 (atLastAll (w3 p) d "a" miss) && mono2 3 (untilWithinAll (w3 p) d "u" miss)
#guard (List.range 4).all fun lo => (List.range 4).all fun hi =>
  mono1 4 (fun a => #[(RangeAgg.build a).all lo hi]) && mono1 4 (fun a => #[(RangeAgg.build a).any lo hi])
-- runs and counts, `count`'s comparison read on a decided count only
def times4 : Array Q := #[Q.zero, half, Q.ofInt 1, Q.mk' 3 2]
#guard (steps 4).all fun (x, y) => leE (runStartAll "r" (toR x)) (runStartAll "r" (toR y)) && leE (firstTrueAll (toR x)) (firstTrueAll (toR y))
#guard (steps 3).all fun (x, y) => (arrays 3).all fun z =>
  leE (countEdgesAll "c" (toR x) (toR z)) (countEdgesAll "c" (toR y) (toR z)) &&
  leE (countEdgesAll "c" (toR z) (toR x)) (countEdgesAll "c" (toR z) (toR y))
#guard poss.all fun p => (steps 4).all fun (x, y) =>
  leQ (distanceWhileAll p (toR x)) (distanceWhileAll p (toR y)) && leQ (sinceRiseAll times4 (toR x)) (sinceRiseAll times4 (toR y))
def rates : List (Array (Option Q)) := [at_ [half, Q.ofInt 1, Q.ofInt 2, half], #[some half, none, some (Q.ofInt 1), some half]]
#guard rates.all fun rt => [half, Q.ofInt 1].all fun step => (steps 4).all fun (x, y) =>
  leQ (Accumulate.sinceRiseIntegralAll times4 rt step "hs" miss (toR x)) (Accumulate.sinceRiseIntegralAll times4 rt step "hs" miss (toR y))
-- a sampled duration: its bounds narrow as values are decided, and its comparison with them
def timesB : Array Q := #[Q.zero, half, Q.mk' 5 2, Q.ofInt 3]
def ops : List CmpOp := [.lt, .le, .eq, .ge, .gt]
#guard [times4, timesB].all fun ts => [Q.ofInt 1, Q.ofInt 2, Q.ofInt 10].all fun w => [half, Q.ofInt 1].all fun step =>
  ops.all fun op => [Q.zero, half, Q.ofInt 1].all fun b => (steps 4).all fun (x, y) =>
    leT ((SampledDuration.boundsAll ts w step "d" (toR x)).map (durationAt op b))
        ((SampledDuration.boundsAll ts w step "d" (toR y)).map (durationAt op b))
-- a selection and an aggregate at one instant: an error is below every value
def qrs : List QR := [.error miss, .ok (Q.ofInt 1), .ok (Q.mk' 2 2), .ok (Q.ofInt 2)]
def refQ : List (QR × QR) := qrs.flatMap fun a => qrs.filterMap fun b => if leQ #[a] #[b] then some (a, b) else none
def refR : List (R × R) := [(R.u miss, R.t), (R.u miss, R.f), (R.u miss, R.u miss), (R.t, R.t), (R.f, R.f)]
#guard refR.all fun (g, g') => refQ.all fun (a, a') => refQ.all fun (b, b') => leQ #[condAt g a b] #[condAt g' a' b']
#guard [AggOp.count, .min, .max, .median].all fun op => (steps 3).all fun (x, y) => refQ.all fun (q, q') =>
  let mk (ms : List Tri) (v : QR) : List (R × QR) := (toR ms).toList.map (·, v)
  leQ #[aggregateAt op (mk x q)] #[aggregateAt op (mk y q)] && leQ #[aggregateAt op (mk x q)] #[aggregateAt op (mk x q')]

-- ---------------------------------------------------------------------------------------------
-- Checked: a rule's evaluation, every formula form around a `lawful` leaf whose values are refined
-- ---------------------------------------------------------------------------------------------
def τ3 : Trace := [3, 4, 5].map sceneAt
def d3 : Primitives.Ctx := Primitives.Ctx.mk' τ3 ρ
def L (who : String := "x") : Formula := .lawful .every who
def Y : Arg := .var "y"
def at7 : Formula := .atom "rel_occupies" [X, .nat 7] []
def forms : List Formula :=
  [L, .not (L), .and (L) halted, .or (L) halted, .implies (L) halted, .implies halted (L),
   .always (L), .eventually (L), .until (L) halted, .until halted (L), .since (L) halted, .since halted (L),
   .holdsFor .time (sec 1) "x" (L), .holdsFor .path (.lit (metres 4) .metre) "x" (L), .within .time (sec 1) "x" (L),
   .untilWithin .time (sec 1) "x" (L) halted, .untilWithin .time (sec 1) "x" halted (L),
   .atLast .time (sec 1) "x" (L) halted, .atLast .time (sec 1) "x" halted (L),
   .count (L) (L) .ge 1, .count halted (L) .le 0,
   .durationWithin (sec 1) (.lit half .second) (L) .gt (.lit half .second), .rises (L),
   .definedWhen (L) halted, .definedWhen halted (L),
   .cmp (.sinceRise (L)) .le (sec 1), .cmp (.distanceWhile "x" (L)) .ge (.lit (metres 2) .metre),
   .cmp (.headingSince "x" (.lit half .second) (L)) .le (.lit (degrees 10) .degree),
   .cmp (.cond (L) (sec 1) (sec 2)) .eq (sec 1),
   .cmp (.aggregate .count "v" (L "v") (sec 0)) .ge (.lit (Q.ofInt 1) .count),
   .cmp (.aggregate .max "v" (L "v") (.measure "kin_speed" [.var "v"])) .ge (mps 1),
   .existsUser "v" (L "v"), .forallUser "v" (L "v"), .and (L "y") (L),
   .existsRegion (.lit "lane") "r" (.and (.atom "rel_occupies" [X, .var "r"] []) (L)),
   .forallDevice (.lit "traffic_signal") "s" (.implies (.atom "dev_traffic_signal_shows" [.var "s", .lit "circular_green"] []) (L))]
/-- The `lawful` values of a refinement step: `x` for road user 1, `x` reversed for road user 2. -/
def table (xs : List Tri) : LawfulValues :=
  ({} : LawfulValues).insert ("#lawful:every", 1) (toR xs) |>.insert ("#lawful:every", 2) (toR xs.reverse)
/-- A rule reading `φ` in its obligation, one in its applicability and one in a case, and a rule
    composing each as a whole, as engaged, and by its case. -/
def readers (φ : Formula) : List Rule :=
  [{ id := "m/obl", laws := [], binders := [⟨"x", .atom "ru_motor_vehicle" [X] []⟩, ⟨"y", .tt⟩], applicability := at7, obligation := φ },
   { id := "m/app", laws := [], binders := [⟨"x", .atom "ru_motor_vehicle" [X] []⟩], applicability := φ, obligation := halted,
     cases := [{ name := "c", kind := .requires .halt, shown := halted, when := φ }] },
   { id := "m/outer", laws := [], binders := [⟨"x", .tt⟩], applicability := .ruleApplies "m/app" [("x", "x")],
     obligation := .and (.rule "m/obl" [("x", "x"), ("y", "y")]) (.or (.ruleCase "m/app" "c" [("x", "x")]) (.rule "m/app" [("x", "x")])) }]
def βxy : Binding := ({} : Binding).bind "x" (.track 1) |>.bind "y" (.track 2)
def run (φ : Formula) (lv : LawfulValues) (id : String) (engaged : Bool) : Array R :=
  composeWith (readers φ) none [] (Thunk.pure lv) d3 12 id [("x", "x"), ("y", "y")] βxy engaged
def evalPlain (φ : Formula) (lv : LawfulValues) : Array R :=
  evalAll { d := d3, β := βxy, compose := composeWith (readers φ) none [] (Thunk.pure lv) d3 12 } φ
#guard forms.all fun φ => (steps 3).all fun (x, y) =>
  leT (evalPlain φ (table x)) (evalPlain φ (table y)) && leT (run φ (table x) "m/obl" false) (run φ (table y) "m/obl" false) &&
  [false, true].all fun e => leT (run φ (table x) "m/outer" e) (run φ (table y) "m/outer" e)
-- the set's value as the fixed point's rounds compose it: the scope's rules, readers among them,
-- under every other road user; declared incomplete or not
#guard forms.all fun φ => (steps 3).all fun (x, y) => [[], ["#lawful:every"]].all fun inc => [1].all fun w =>
  let v (xs : List Tri) := setMask inc "#lawful:every"
    (setEval (readers φ) none d3 (fun rs => composeWith rs none inc (Thunk.pure (table xs)) d3 12) "#lawful:every" ⟨[("who", .track w)]⟩ true)
  leT (v x) (v y)

end TrafficSpec.Tests.Monotone
