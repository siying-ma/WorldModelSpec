import TrafficSpec.Tests.Semantics
import TrafficSpec.Tests.Refinement
import TrafficSpec.Core.Language.EvalFast
namespace TrafficSpec.Tests.EvalFast
open TrafficSpec Units TrafficSpec.Semantics TrafficSpec.Tests.Semantics

-- ---------------------------------------------------------------------------------------------
-- The cached evaluator against `evalAll`: the same value and the same reasons at every instant.
-- ---------------------------------------------------------------------------------------------
def sameR (a b : Array R) : Bool := a.size == b.size && (a.zip b).all fun (x, y) => x.v == y.v && x.why == y.why
def sameQ (a b : Array QR) : Bool := a.size == b.size && (a.zip b).all fun
  | (.ok x, .ok y) => Q.eq x y | (.error e, .error e') => e == e' | _ => false
def agrees (cells : Nat) (c : SemCtx) (φ : Formula) : Bool := sameR (evalFastWith cells c φ).1 (evalAll c φ)
def agreesT (cells : Nat) (c : SemCtx) (t : Term) : Bool := sameQ (evalFastTWith cells c t).1 (evalTAll c t)

def Z : Arg := .var "z"
-- a body whose sub-formulas repeat under a quantifier, reading the outer and the bound variable
def nested : Formula :=
  .forallUser "u" (.and fast4 (.existsRegion (.lit "lane") "r"
    (.or (.atom "rel_occupies" [.var "u", .var "r"] []) (.atom "rel_occupies" [X, .var "r"] []))))
-- `x` bound by the binding and again by a quantifier: the inner `x` is the quantified user
def shadowed : Formula := .and fast4 (.existsUser "x" (.and slow (.forallUser "x" fast)))
-- an unbound variable: unknown at every instant
def unbound : Formula := .cmp (.measure "kin_speed" [Z]) .ge (mps 1)
def previously (φ : Formula) : Formula := .or (.rises (.not φ)) (.and φ (.not (.rises φ)))
def deg0 : Term := .lit (degrees 0) .degree
def corpus : List Formula :=
  [.tt, .ff, fast4, slow, fast, never, stopped, following timeGap, onWet .le 7, pathGe 10,
   .until slow halted, .since green halted, .always (.implies fast4 (.eventually halted)),
   .holdsFor .path (.lit (metres 3) .metre) "x" slow, .within .time (sec 2) "x" halted,
   .untilWithin .time (sec 3) "x" (.not halted) halted, .atLast .time (sec 4) "x" green fast4,
   .onceWithin .time (sec 2) "x" halted, .onceWithin .path (.lit (metres 3) .metre) "x" fast4,
   .not (.onceWithin .time (sec 1) "x" (.and fast4 (.not halted))),
   .existsUser "u" (.onceWithin .time (sec 2) "u" (.cmp (.measure "kin_speed" [.var "u"]) .le (mps 1))),
   .onceWithin .time (ms 500) "x" slow, .onceWithin .time (ms 500) "x" fast4, .onceWithin .time (ms 900) "x" fast,
   .onceWithin .path (.lit (metres 1) .metre) "x" slow, .onceWithin .time (sec 2) "x" (.or halted unbound),
   .onceWithin .time (ms 500) "x" (.or fast unbound),
   .within .time (ms 500) "x" slow, .within .time (ms 500) "x" fast4, .within .time (ms 900) "x" (.or halted unbound),
   .within .path (.lit (metres 1) .metre) "x" slow, .untilWithin .time (ms 500) "x" fast4 slow,
   .untilWithin .time (ms 900) "x" (.not halted) halted, .untilWithin .time (ms 500) "x" (.or fast4 unbound) slow,
   .untilWithin .path (.lit (metres 1) .metre) "x" .tt slow,
   .count green (.rises halted) .ge 1, .definedWhen fast4 slow, nested, shadowed, unbound,
   previously (previously fast4), .existsUser "u" (.cmp (.distanceWhile "u" halted) .ge (.lit (metres 0) .metre)),
   .cmp (.aggregate .max "u" .tt (.measure "kin_speed" [.var "u"])) .ge (mps 8),
   .cmp (.cond fast4 (sec 1) (sec 2)) .eq (sec 1), .cmp (.sinceRise halted) .ge (sec 1),
   agg "x" "D-1::vehicle", .existsDevice (.lit "traffic_signal") "s" (.atom "dev_governs" [.var "s", .nat 7] []),
   .forallDevice (.lit "traffic_signal") "s" .ff, .forallRegion (.lit "lane") "r" .tt,
   .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [X, .var "h"] []), .rule "some/rule" [],
   .cmp (.headingSince "x" (sec 1) halted) .ge deg0,
   .existsUser "u" (.cmp (.headingSince "u" (sec 1) halted) .le (.lit (degrees 90) .degree)),
   .existsUser "x" (.cmp (.headingSince "x" (sec 1) halted) .le (.lit (degrees 90) .degree)),
   .and (.cmp (.sinceRise halted) .ge (sec 1)) (.cmp (.headingSince "x" (sec 1) halted) .ge deg0)]
def contexts : List SemCtx := [c, ca, clane, cgeo, cunk, carr, SemCtx.mk' [] ρ β, SemCtx.mk' τ ρ {}]

-- every formula in every context, with a cache large enough to keep everything and one so small
-- that it is emptied again and again
#guard contexts.all fun c => corpus.all (agrees defaultCells c)
#guard contexts.all fun c => corpus.all (agrees 10 c)
#guard contexts.all fun c => [timeGap, .aggregate .min "u" fast4 (.measure "kin_speed" [.var "u"]),
  .cond green (mps 1) (.measure "kin_speed" [Z]), .distanceWhile "z" halted, .headingSince "x" (sec 1) halted].all (agreesT 10 c)

-- reads and emptyings: a repeated sub-formula is read from the cache; a bound of one value per
-- observation empties it on every store and still gives the same values
#guard (evalFastWith defaultCells c (previously (previously fast4))).2.hits > 0
#guard (evalFastWith defaultCells c (previously (previously fast4))).2.evictions = 0
#guard (evalFastWith 9 c (previously (previously fast4))).2.evictions > 0
#guard (evalFastWith defaultCells c nested).2.hits > 0
-- the empty trace and the empty binding
#guard (evalFastAll (SemCtx.mk' [] ρ β) nested).size = 0
#guard (evalFastAll (SemCtx.mk' τ ρ {}) fast4).all fun r => r.v == .u
-- three values occur
#guard [Tri.t, .f, .u].all fun x => (corpus.flatMap fun φ => (evalFastAll cunk φ).toList).any (·.v == x)

-- composition reads the whole binding: a rule composed under two bindings, through one cache
def inner : Rule := { id := "t_inner", laws := [], binders := [{ name := "a", cls := .tt }], applicability := .tt,
                      obligation := .cmp (.measure "kin_speed" [.var "a"]) .ge (mps 4) }
def outer : Formula := .and (.rule "t_inner" [("a", "x")]) (.existsUser "x" (.rule "t_inner" [("a", "x")]))
def cr : SemCtx := Rule.context [inner] c.d β
#guard sameR (evalFastAll cr outer) (evalAll cr outer)
#guard sameR (evalFastAll cr (.ruleApplies "t_inner" [("a", "y")])) (evalAll cr (.ruleApplies "t_inner" [("a", "y")]))
#guard (Key.ofF (.rule "t_inner" [("a", "x")]) β).whole = β.binds
#guard (Key.ofF fast4 β).whole = []

-- region quantifiers through the tables, on scenes with a repeated id, absent regions, masked
-- kinds and region order that differs between scenes: every kind, both quantifiers, nested
def tCtx : SemCtx := Refinement.tCtx
def occR (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def regionCorpus : List Formula :=
  Refinement.structureKinds.flatMap fun k =>
    [.existsRegion (.lit k.toString) "r" (occR "x" "r"), .forallRegion (.lit k.toString) "r" (occR "y" "r"),
     .forallUser "u" (.existsRegion (.lit k.toString) "r" (.or (occR "u" "r") (.existsRegion (.lit "travel_region") "q" (occR "u" "q"))))]
#guard regionCorpus.all (agrees defaultCells tCtx)
#guard regionCorpus.all (agrees 10 tCtx)
#guard corpus.all (agrees defaultCells tCtx)
#guard corpus.all (agrees 10 tCtx)

-- the arm the evaluator calls is the former region branch, for the evaluator itself
example (c : SemCtx) (kd : StructureKind) (v : String) (φ : Formula) :
    regionArm fastF c kd v φ R.and R.any = (do
      let ev ← (regionsOf c kd).mapM fun r =>
        return (r, Array.zipWith R.and (regionIsKind c r kd) (← fastF (c.bindVar v (.region r)) φ))
      return perScene c ev (fun s r => (s.structure? r).isSome) R.any) :=
  regionArm_eq _ _ _ _ _ _ _
example (c : SemCtx) (kd : StructureKind) (v : String) (φ : Formula) :
    regionArm fastF c kd v φ R.implies R.all = (do
      let ev ← (regionsOf c kd).mapM fun r =>
        return (r, Array.zipWith R.implies (regionIsKind c r kd) (← fastF (c.bindVar v (.region r)) φ))
      return perScene c ev (fun s r => (s.structure? r).isSome) R.all) :=
  regionArm_eq _ _ _ _ _ _ _

-- evaluation under a demand: guards read before a quantifier's members, members skipped by their
-- atomic guards, one body under quantifiers over different members, guards that make a universal
-- true, a composition kept inside the quantifier whose variable it maps
def lifted : Formula :=
  .existsUser "u" (.and (.not (.same (.var "u") X)) (.and (.since slow fast4)
    (.existsRegion (.lit "lane") "r" (.and (occR "u" "r") (.cmp (.measure "kin_speed" [.var "u"]) .ge (mps 2))))))
def twoKinds (k k' : String) : Formula :=
  let body : Formula := .and (occR "x" "r") (.rises (occR "x" "r"))
  .and (.existsRegion (.lit k) "r" body) (.existsRegion (.lit k') "r" body)
def guardedAll : Formula :=
  .forallUser "u" (.implies (.and (.not (.same (.var "u") X)) (.rises slow))
    (.existsRegion (.lit "lane") "r" (occR "u" "r")))
def maskCorpus : List Formula :=
  [lifted, guardedAll, .existsUser "u" (.and (.since halted fast4) (.existsRegion (.lit "lane") "r" (occR "u" "r"))),
   .existsUser "u" (.and (.not (.same (.var "u") X)) (.onceWithin .time (sec 2) "x" (.existsRegion (.lit "lane") "r" (occR "u" "r"))))] ++
  Refinement.structureKinds.map fun k => twoKinds "lane" k.toString
#guard maskCorpus.all (agrees defaultCells tCtx)
#guard maskCorpus.all (agrees 10 tCtx)
#guard contexts.all fun c => maskCorpus.all (agrees defaultCells c)
#guard contexts.all fun c => maskCorpus.all (agrees 10 c)
def composedIn : Formula := .existsUser "x" (.and fast4 (.and (.rule "t_inner" [("a", "x")]) (.rises slow)))
#guard sameR (evalFastAll cr composedIn) (evalAll cr composedIn)
#guard (evalFastWith defaultCells tCtx lifted).2.act.size > 0

-- a rule's formulas through one cache: each the value `evalAll` gives it
#guard ((evalFastMany c corpus).zip corpus).all fun (v, φ) => sameR v (evalAll c φ)
#guard sameR (inner.engagedObligation cr).1 (inner.engagedAll cr)
#guard sameR (inner.engagedObligation cr).2 (evalAll cr inner.obligation)

-- counting a miss before storing gives the cache that storing before counting gives
theorem putF_misses (c : Cache) (key : Key) (v : Array R) :
    { c.putF key v with misses := c.misses + 1 } = Cache.putF { c with misses := c.misses + 1 } key v := by
  have h1 : ({ c with misses := c.misses + 1 } : Cache).noteKey key = { c.noteKey key with misses := c.misses + 1 } := by
    unfold Cache.noteKey; split <;> rfl
  have h2 : ∀ c' : Cache, ({ c' with misses := c.misses + 1 } : Cache).noteVal v = { c'.noteVal v with misses := c.misses + 1 } := by
    intro c'; unfold Cache.noteVal; split
    · rfl
    · split <;> rfl
  unfold Cache.putF
  rw [h1, h2]
  simp only [Cache.charge, Cache.canonKey, Cache.canonVal]
  repeat' split
  all_goals rfl
theorem putT_misses (c : Cache) (key : Key) (v : Array QR) :
    { c.putT key v with misses := c.misses + 1 } = Cache.putT { c with misses := c.misses + 1 } key v := by
  have h1 : ({ c with misses := c.misses + 1 } : Cache).noteKey key = { c.noteKey key with misses := c.misses + 1 } := by
    unfold Cache.noteKey; split <;> rfl
  unfold Cache.putT
  rw [h1]
  simp only [Cache.canonKey]
  split <;> rfl

end TrafficSpec.Tests.EvalFast
