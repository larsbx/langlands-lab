import LanglandsOracles.IntegralObstruction

/-! Assemble the literal compatible sequences into a commutative ring.
For the power tower Fin(ell^(n+1)) this is the defining inverse-limit
ring of ell-adic integers. We do not identify it with a separately
implemented analytic completion or construct its field of fractions. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm
attribute [local instance] Semiring.natCast Ring.intCast

namespace CoeffMap
variable {K E : Type} [CommRing K] [CommRing E] (f : CoeffMap K E)

theorem mapOfNat (n : Nat) : f.toFun (OfNat.ofNat (α := K) n)=OfNat.ofNat (α := E) n := by
  induction n with
  | zero => exact f.map_zero
  | succ n ih => rw [Semiring.ofNat_succ, f.map_add, ih, f.map_one, ← Semiring.ofNat_succ]

theorem mapIntCast (i : Int) : f.toFun (Int.cast (R := K) i)=Int.cast (R := E) i := by
  have nat (n : Nat) : f.toFun (Int.cast (R := K) (Int.ofNat n))=Int.cast (R := E) (Int.ofNat n) := by
    have hk : Int.cast (R := K) (Int.ofNat n)=OfNat.ofNat (α := K) n := Ring.intCast_ofNat n
    have he : Int.cast (R := E) (Int.ofNat n)=OfNat.ofNat (α := E) n := Ring.intCast_ofNat n
    rw [hk,he]
    exact f.mapOfNat n
  cases i with
  | ofNat n => exact nat n
  | negSucc n =>
    rw [Int.negSucc_eq, ← Int.natCast_succ, Ring.intCast_neg,Ring.intCast_neg,f.map_neg]
    exact congrArg Neg.neg (nat (n+1))

end CoeffMap

section CoefficientLimit
variable {R : Nat → Type} [∀ n,CommRing (R n)] (C : CoefficientTower R)

def CoefficientLimit :=
  {a : ∀ n,R n // ∀ n,(C.reduce n).toFun (a (n+1))=a n}

namespace CoefficientLimit

def ofNat (n : Nat) : CoefficientLimit C :=
  ⟨fun k => OfNat.ofNat (α := R k) n,fun k => (C.reduce k).mapOfNat n⟩

def ofInt (i : Int) : CoefficientLimit C :=
  ⟨fun k => Int.cast (R := R k) i,fun k => (C.reduce k).mapIntCast i⟩

def add (a b : CoefficientLimit C) : CoefficientLimit C :=
  ⟨fun n => a.val n+b.val n,fun n => by rw [(C.reduce n).map_add,a.property n,b.property n]⟩

def mul (a b : CoefficientLimit C) : CoefficientLimit C :=
  ⟨fun n => a.val n*b.val n,fun n => by rw [(C.reduce n).map_mul,a.property n,b.property n]⟩

def neg (a : CoefficientLimit C) : CoefficientLimit C :=
  ⟨fun n => -a.val n,fun n => by rw [(C.reduce n).map_neg,a.property n]⟩

def sub (a b : CoefficientLimit C) : CoefficientLimit C :=
  ⟨fun n => a.val n-b.val n,fun n => by rw [(C.reduce n).map_sub,a.property n,b.property n]⟩

def pow (a : CoefficientLimit C) : Nat → CoefficientLimit C
  | 0 => ofNat C 1
  | n+1 => mul C (pow a n) a

instance : CommRing (CoefficientLimit C) where
  add := add C
  mul := mul C
  neg := neg C
  sub := sub C
  natCast := ⟨ofNat C⟩
  ofNat := fun n => ⟨ofNat C n⟩
  nsmul := ⟨fun n a => mul C (ofNat C n) a⟩
  npow := ⟨pow C⟩
  intCast := ⟨ofInt C⟩
  zsmul := ⟨fun i a => mul C (ofInt C i) a⟩
  add_zero a := by apply Subtype.ext; funext n; exact Semiring.add_zero (a.val n)
  add_comm a b := by apply Subtype.ext; funext n; exact Semiring.add_comm (a.val n) (b.val n)
  add_assoc a b c := by apply Subtype.ext; funext n; exact Semiring.add_assoc (a.val n) (b.val n) (c.val n)
  mul_assoc a b c := by apply Subtype.ext; funext n; exact Semiring.mul_assoc (a.val n) (b.val n) (c.val n)
  mul_one a := by apply Subtype.ext; funext n; exact Semiring.mul_one (a.val n)
  one_mul a := by apply Subtype.ext; funext n; exact Semiring.one_mul (a.val n)
  left_distrib a b c := by apply Subtype.ext; funext n; exact Semiring.left_distrib (a.val n) (b.val n) (c.val n)
  right_distrib a b c := by apply Subtype.ext; funext n; exact Semiring.right_distrib (a.val n) (b.val n) (c.val n)
  zero_mul a := by apply Subtype.ext; funext n; exact Semiring.zero_mul (a.val n)
  mul_zero a := by apply Subtype.ext; funext n; exact Semiring.mul_zero (a.val n)
  pow_zero _ := rfl
  pow_succ _ _ := rfl
  ofNat_succ k := by apply Subtype.ext; funext n; exact Semiring.ofNat_succ k
  ofNat_eq_natCast _ := rfl
  neg_add_cancel a := by apply Subtype.ext; funext n; exact Ring.neg_add_cancel (a.val n)
  sub_eq_add_neg a b := by apply Subtype.ext; funext n; exact Ring.sub_eq_add_neg (a.val n) (b.val n)
  neg_zsmul i a := by
    apply Subtype.ext
    funext n
    change Int.cast (R := R n) (-i)*a.val n= -(Int.cast (R := R n) i*a.val n)
    rw [Ring.intCast_neg]
    ring_eq
  zsmul_natCast_eq_nsmul k a := by
    apply Subtype.ext
    funext n
    change Int.cast (R := R n) (Int.ofNat k)*a.val n=OfNat.ofNat (α := R n) k*a.val n
    exact congrArg (fun v : R n => v*a.val n) (Ring.intCast_ofNat k)
  intCast_ofNat k := by
    apply Subtype.ext
    funext n
    change Int.cast (R := R n) (Int.ofNat k)=OfNat.ofNat (α := R n) k
    exact Ring.intCast_ofNat k
  intCast_neg i := by
    apply Subtype.ext
    funext n
    change Int.cast (R := R n) (-i)= -(Int.cast (R := R n) i)
    exact Ring.intCast_neg i
  mul_comm a b := by apply Subtype.ext; funext n; exact CommSemiring.mul_comm (a.val n) (b.val n)

def eval (n : Nat) : CoeffMap (CoefficientLimit C) (R n) where
  toFun a := a.val n
  map_zero := rfl
  map_one := rfl
  map_add _ _ := rfl
  map_mul _ _ := rfl
  map_neg _ := rfl
  map_sub _ _ := rfl

theorem ext {a b : CoefficientLimit C} (e : ∀ n,a.val n=b.val n) : a=b :=
  Subtype.ext (funext e)

end CoefficientLimit

/-- Matrix entries of a compatible matrix family are compatible scalar
    sequences, so the matrix is literally over the inverse-limit ring. -/
def assembleMatrix (A : MatrixLimit R C) : M2 (CoefficientLimit C) :=
  ⟨⟨fun n => (A.val n).a,fun n => congrArg M2.a (A.property n)⟩,
   ⟨fun n => (A.val n).b,fun n => congrArg M2.b (A.property n)⟩,
   ⟨fun n => (A.val n).c,fun n => congrArg M2.c (A.property n)⟩,
   ⟨fun n => (A.val n).d,fun n => congrArg M2.d (A.property n)⟩⟩

theorem assembled_eval (A : MatrixLimit R C) (n : Nat) :
    (CoefficientLimit.eval C n).mapMatrix (assembleMatrix C A)=A.val n := by
  cases A with | mk a h =>
    cases a n
    rfl

theorem limitMatrix_ext {A B : M2 (CoefficientLimit C)}
    (e : ∀ n,(CoefficientLimit.eval C n).mapMatrix A=(CoefficientLimit.eval C n).mapMatrix B) : A=B := by
  cases A with | mk a b c d =>
    cases B with | mk u v w x =>
      apply congr (congr (congr (congrArg M2.mk (CoefficientLimit.ext C (fun n => congrArg M2.a (e n))))
        (CoefficientLimit.ext C (fun n => congrArg M2.b (e n))))
        (CoefficientLimit.ext C (fun n => congrArg M2.c (e n))))
        (CoefficientLimit.ext C (fun n => congrArg M2.d (e n)))

theorem assemble_one : assembleMatrix C (matrixLimitOne R C)=M2.one := by
  apply limitMatrix_ext C
  intro n
  rw [assembled_eval,(CoefficientLimit.eval C n).mapMatrix_one]
  rfl

theorem assemble_mul (A B : MatrixLimit R C) :
    assembleMatrix C (matrixLimitMul R C A B)=M2.mul (assembleMatrix C A) (assembleMatrix C B) := by
  apply limitMatrix_ext C
  intro n
  rw [assembled_eval,(CoefficientLimit.eval C n).mapMatrix_mul,assembled_eval,assembled_eval]
  rfl

variable {Γ : Type} {G : Grp Γ} {T : ∀ n,Γ → R n}
  (tc : ∀ n a,(C.reduce n).toFun (T (n+1) a)=T n a)

def limitTrace (a : Γ) : CoefficientLimit C :=
  ⟨fun n => T n a,fun n => tc n a⟩

theorem assemble_trace_rep (A : Γ → MatrixLimit R C)
    (one : A G.one=matrixLimitOne R C)
    (mul : ∀ a b,A (G.mul a b)=matrixLimitMul R C (A a) (A b))
    (tr : ∀ a n,M2.trace ((A a).val n)=T n a) :
    TraceRep G (limitTrace C tc) (fun a => assembleMatrix C (A a)) := by
  refine ⟨?_,?_,?_⟩
  · rw [one,assemble_one]
  · intro a b
    rw [mul,assemble_mul]
  · intro a
    apply CoefficientLimit.ext C
    intro n
    change (CoefficientLimit.eval C n).toFun (M2.trace (assembleMatrix C (A a)))=T n a
    rw [(CoefficientLimit.eval C n).mapMatrix_trace,assembled_eval]
    exact tr a n

theorem assemble_conjugator {A B : Γ → MatrixLimit R C} (P Q : MatrixLimit R C)
    (pq : matrixLimitMul R C P Q=matrixLimitOne R C)
    (qp : matrixLimitMul R C Q P=matrixLimitOne R C)
    (inter : ∀ a n,M2.mul ((A a).val n) (P.val n)=M2.mul (P.val n) ((B a).val n)) :
    Conjugate (fun a => assembleMatrix C (A a)) (fun a => assembleMatrix C (B a)) := by
  refine ⟨assembleMatrix C P,assembleMatrix C Q,?_,?_,?_⟩
  · rw [← assemble_mul,pq,assemble_one]
  · rw [← assemble_mul,qp,assemble_one]
  · intro a
    apply limitMatrix_ext C
    intro n
    simp only [(CoefficientLimit.eval C n).mapMatrix_mul,assembled_eval]
    exact inter a n

end CoefficientLimit

section ActualRing
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (C : CoefficientTower R)

theorem CoeffMap.map_trace_rep {K E : Type} [CommRing K] [CommRing E]
    (f : CoeffMap K E) {T : Γ → K} {A : Γ → M2 K} (h : TraceRep G T A) :
    TraceRep G (fun a => f.toFun (T a)) (fun a => f.mapMatrix (A a)) := by
  refine ⟨?_,?_,?_⟩
  · rw [h.one,f.mapMatrix_one]
  · intro x y
    rw [h.mul,f.mapMatrix_mul]
  · intro x
    rw [← f.mapMatrix_trace,h.trace]

def disassembleMatrix (A : M2 (CoefficientLimit C)) : MatrixLimit R C :=
  ⟨fun n => (CoefficientLimit.eval C n).mapMatrix A,fun n => by
    cases A with | mk a b c d =>
      simp only [CoeffMap.mapMatrix,CoefficientLimit.eval,M2.mk.injEq]
      exact ⟨a.property n,b.property n,c.property n,d.property n⟩⟩

theorem assemble_disassemble (A : M2 (CoefficientLimit C)) :
    assembleMatrix C (disassembleMatrix C A)=A := by
  apply limitMatrix_ext C
  intro n
  rw [assembled_eval]
  rfl

variable {T : ∀ n,Γ → R n} (tc : ∀ n a,(C.reduce n).toFun (T (n+1) a)=T n a)

theorem level_trace_rep {A : Γ → M2 (CoefficientLimit C)}
    (h : TraceRep G (limitTrace C tc) A) (n : Nat) :
    TraceRep G (T n) (fun a => (disassembleMatrix C (A a)).val n) :=
  (CoefficientLimit.eval C n).map_trace_rep h

end ActualRing

section AdicEndpoints
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (L : SquareZeroTower R) (T : ∀ n,Γ → R n)
  (tc : ∀ n a,(L.step n).map.toFun (T (n+1) a)=T n a)
  (laws : ∀ n,Trace2 G (T n))

include laws in
/-- The split residual unit case is a representation over the literal
    inverse-limit coefficient ring, not just independent finite matrices. -/
theorem split_adic_realization (g x y : Γ) (w₀ : SplitWitness G (T 0) g x y) :
    ∃ A : Γ → M2 (CoefficientLimit L.coefficientTower),
      TraceRep G (limitTrace L.coefficientTower tc) A := by
  obtain ⟨A,one,mul,tr,_⟩ := L.split_tower_realization T g x y tc laws w₀
  exact ⟨_,assemble_trace_rep L.coefficientTower tc A one mul tr⟩

include laws in
theorem split_adic_unique [DecidableEq (R 0)] (F : FieldLaw (R 0)) (g x y : Γ)
    (w₀ : SplitWitness G (T 0) g x y)
    {A B : Γ → M2 (CoefficientLimit L.coefficientTower)}
    (ha : TraceRep G (limitTrace L.coefficientTower tc) A)
    (hb : TraceRep G (limitTrace L.coefficientTower tc) B) : Conjugate A B := by
  let A' n a := (disassembleMatrix L.coefficientTower (A a)).val n
  let B' n a := (disassembleMatrix L.coefficientTower (B a)).val n
  have ar (n : Nat) := level_trace_rep L.coefficientTower tc ha n
  have br (n : Nat) := level_trace_rep L.coefficientTower tc hb n
  have ac (n : Nat) (a : Γ) := (disassembleMatrix L.coefficientTower (A a)).property n
  have bc (n : Nat) (a : Γ) := (disassembleMatrix L.coefficientTower (B a)).property n
  obtain ⟨PA,QA,pa,qa,ia⟩ := L.split_tower_unique T g x y tc laws w₀ A' ar ac F
  obtain ⟨PB,QB,pb,qb,ib⟩ := L.split_tower_unique T g x y tc laws w₀ B' br bc F
  let V := fun a => (L.compatible T g x y tc laws w₀).realization a
  have aC : Conjugate A (fun a => assembleMatrix L.coefficientTower (V a)) := by
    have e := assemble_conjugator L.coefficientTower
      (A := fun a => disassembleMatrix L.coefficientTower (A a)) (B := V)
      PA QA pa qa (fun a n => ia n a)
    have eq : (fun a => assembleMatrix L.coefficientTower (disassembleMatrix L.coefficientTower (A a)))=A :=
      funext (fun a => assemble_disassemble L.coefficientTower (A a))
    rw [eq] at e
    exact e
  have bC : Conjugate B (fun a => assembleMatrix L.coefficientTower (V a)) := by
    have e := assemble_conjugator L.coefficientTower
      (A := fun a => disassembleMatrix L.coefficientTower (B a)) (B := V)
      PB QB pb qb (fun a n => ib n a)
    have eq : (fun a => assembleMatrix L.coefficientTower (disassembleMatrix L.coefficientTower (B a)))=B :=
      funext (fun a => assemble_disassemble L.coefficientTower (B a))
    rw [eq] at e
    exact e
  exact conjugate_trans aC (conjugate_symm bC)

include laws in
theorem nonsplit_adic_realization (δ : ∀ n,R n) (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
    (g x : Γ) (w₀ : NonsplitWitness G (T 0) (δ 0) g x) :
    ∃ A : Γ → M2 (CoefficientLimit L.coefficientTower),
      TraceRep G (limitTrace L.coefficientTower tc) A := by
  obtain ⟨A,one,mul,tr,_⟩ := L.nonsplit_tower_realization T δ g x tc dc laws w₀
  exact ⟨_,assemble_trace_rep L.coefficientTower tc A one mul tr⟩

include laws in
theorem nonsplit_adic_unique [DecidableEq (R 0)] (F : FieldLaw (R 0))
    (δ : ∀ n,R n) (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
    (hn : ∀ z : R 0,z*z≠δ 0) (g x : Γ) (w₀ : NonsplitWitness G (T 0) (δ 0) g x)
    {A B : Γ → M2 (CoefficientLimit L.coefficientTower)}
    (ha : TraceRep G (limitTrace L.coefficientTower tc) A)
    (hb : TraceRep G (limitTrace L.coefficientTower tc) B) : Conjugate A B := by
  let A' n a := (disassembleMatrix L.coefficientTower (A a)).val n
  let B' n a := (disassembleMatrix L.coefficientTower (B a)).val n
  obtain ⟨P,Q,pq,qp,inter⟩ := nonsplit_tower_unique_pair L T δ g x tc dc laws w₀ F hn A' B'
    (fun n => level_trace_rep L.coefficientTower tc ha n) (fun n => level_trace_rep L.coefficientTower tc hb n)
    (fun n a => (disassembleMatrix L.coefficientTower (A a)).property n)
    (fun n a => (disassembleMatrix L.coefficientTower (B a)).property n)
  have c := assemble_conjugator L.coefficientTower
    (A := fun a => disassembleMatrix L.coefficientTower (A a))
    (B := fun a => disassembleMatrix L.coefficientTower (B a)) P Q pq qp (fun a n => inter n a)
  have aeq : (fun a => assembleMatrix L.coefficientTower (disassembleMatrix L.coefficientTower (A a)))=A :=
    funext (fun a => assemble_disassemble L.coefficientTower (A a))
  have beq : (fun a => assembleMatrix L.coefficientTower (disassembleMatrix L.coefficientTower (B a)))=B :=
    funext (fun a => assemble_disassemble L.coefficientTower (B a))
  rw [aeq,beq] at c
  exact c

end AdicEndpoints

namespace AdicCounterexample
local instance : ∀ n,CommRing (R n) := modPowerRing 3 (by decide)

theorem no_adic_integral_realization :
    ¬∃ A : Source → M2 (CoefficientLimit tower.coefficientTower),
      TraceRep G (limitTrace tower.coefficientTower compatible_trace.2) A := by
  intro ex
  obtain ⟨A,hA⟩ := ex
  exact no_compatible_realization ⟨fun n a => (disassembleMatrix tower.coefficientTower (A a)).val n,
    fun n => level_trace_rep tower.coefficientTower compatible_trace.2 hA n⟩

end AdicCounterexample

section ActualAdic
variable (ell : Nat) [NeZero ell]
local instance modPowerRings : ∀ n,CommRing (ModPower ell n) :=
  modPowerRing ell (Nat.pos_of_ne_zero (NeZero.ne ell))

/-- The defining inverse-limit ring lim_n Z/ell^(n+1)Z. For an odd prime
    ell this is the usual algebraic model of Z_ell. -/
abbrev AdicIntegers :=
  CoefficientLimit (modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell))).coefficientTower

end ActualAdic

section CharacterTower
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (C : CoefficientTower R)

theorem limit_character (a : ∀ n,Γ → R n)
    (ac : ∀ n v,(C.reduce n).toFun (a (n+1) v)=a n v)
    (ha : ∀ n,Character G (a n)) : Character G (limitTrace C ac) := by
  constructor
  · apply CoefficientLimit.ext C
    intro n
    exact (ha n).one
  · intro v w
    apply CoefficientLimit.ext C
    intro n
    exact (ha n).mul v w

/-- Supplied compatible characters yield an integral direct sum, even
    when their residual characters coincide. This is not a claim that
    residual reducibility produces such a character decomposition. -/
theorem compatible_character_sum (T a d : ∀ n,Γ → R n)
    (tc : ∀ n v,(C.reduce n).toFun (T (n+1) v)=T n v)
    (ac : ∀ n v,(C.reduce n).toFun (a (n+1) v)=a n v)
    (dc : ∀ n v,(C.reduce n).toFun (d (n+1) v)=d n v)
    (ha : ∀ n,Character G (a n)) (hd : ∀ n,Character G (d n))
    (sum : ∀ n v,a n v+d n v=T n v) :
    TraceRep G (limitTrace C tc) (fun v => diag (limitTrace C ac v) (limitTrace C dc v)) := by
  apply diag_rep (limit_character C a ac ha) (limit_character C d dc hd)
  intro v
  apply CoefficientLimit.ext C
  intro n
  exact sum n v

end CharacterTower

end Oracles.PseudocharRep
