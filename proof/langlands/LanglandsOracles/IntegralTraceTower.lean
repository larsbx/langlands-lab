import LanglandsOracles.ProfiniteTrace

/-! Integral GL2 reconstruction over a compatible coefficient tower.
The split unit-pairing formula is polynomial in its trace inputs and its
supplied inverse witnesses. Compatibility is equality of matrices, not
conjugacy at each independent level. No field theorem is used on local rings. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm

structure CoeffMap (R S : Type) [CommRing R] [CommRing S] where
  toFun : R → S
  map_zero : toFun 0=0
  map_one : toFun 1=1
  map_add : ∀ a b,toFun (a+b)=toFun a+toFun b
  map_mul : ∀ a b,toFun (a*b)=toFun a*toFun b
  map_neg : ∀ a,toFun (-a)= -toFun a
  map_sub : ∀ a b,toFun (a-b)=toFun a-toFun b

namespace CoeffMap

variable {R S : Type} [CommRing R] [CommRing S] (f : CoeffMap R S)

def mapMatrix (A : M2 R) : M2 S :=
  ⟨f.toFun A.a,f.toFun A.b,f.toFun A.c,f.toFun A.d⟩

theorem mapMatrix_one : f.mapMatrix M2.one=M2.one := by
  simp only [mapMatrix,M2.one,f.map_one,f.map_zero]

theorem mapMatrix_mul (A B : M2 R) :
    f.mapMatrix (M2.mul A B)=M2.mul (f.mapMatrix A) (f.mapMatrix B) := by
  simp only [mapMatrix,M2.mul,f.map_add,f.map_mul]

theorem mapMatrix_trace (A : M2 R) : f.toFun (M2.trace A)=M2.trace (f.mapMatrix A) := by
  exact f.map_add _ _

variable {Γ : Type} {G : Grp Γ} {T : Γ → R}

theorem aF_polynomial (g x : Γ) (mu κ : R) :
    aF G T g mu κ x=κ*T (G.mul g x)-κ*mu*T x := by
  simp only [aF,pr,fmul,smulL,idem,sing,List.nil_append,List.cons_append,
    List.append_nil,tr,G.one_mul,G.mul_one]
  ring_eq

theorem map_aF (g x : Γ) (mu κ : R) :
    f.toFun (aF G T g mu κ x)=aF G (fun a => f.toFun (T a)) g (f.toFun mu) (f.toFun κ) x := by
  rw [aF_polynomial,aF_polynomial]
  simp only [f.map_sub,f.map_mul]

theorem map_BF (g x y : Γ) (lam mu κ : R) :
    f.toFun (BF G T g lam mu κ x y)=
      BF G (fun a => f.toFun (T a)) g (f.toFun lam) (f.toFun mu) (f.toFun κ) x y := by
  rw [BF_four,BF_four]
  simp only [f.map_sub,f.map_add,f.map_mul,f.map_neg]

/-- Coefficient reduction commutes with the literal Rouquier matrix entries.
    The same anchors must be used; arbitrary independent bases do not suffice. -/
theorem map_rho (g x₀ y₀ x : Γ) (lam mu κ uinv : R) :
    f.mapMatrix (rho G T g x₀ y₀ lam mu κ uinv x)=
      rho G (fun a => f.toFun (T a)) g x₀ y₀
        (f.toFun lam) (f.toFun mu) (f.toFun κ) (f.toFun uinv) x := by
  simp only [mapMatrix,rho,f.map_aF,f.map_BF,f.map_mul,f.map_sub]

end CoeffMap

/-- Explicit integral reconstruction data. All inverse equations are
    required in the actual coefficient ring, not just its residue field. -/
structure SplitWitness {Γ R : Type} [CommRing R] (G : Grp Γ) (T : Γ → R)
    (g x₀ y₀ : Γ) where
  half : R
  lam : R
  mu : R
  kap : R
  uinv : R
  half_eq : half+half=1
  root_sum : lam+mu=T g
  root_prod : lam*mu+lam*mu=T g*T g-T (G.mul g g)
  gap_inv : kap*(lam-mu)=1
  pair_inv : BF G T g lam mu kap x₀ y₀*uinv=1

namespace SplitWitness
variable {Γ R : Type} [CommRing R] {G : Grp Γ} {T : Γ → R} {g x₀ y₀ : Γ}

def matrix (w : SplitWitness G T g x₀ y₀) : Γ → M2 R :=
  rho G T g x₀ y₀ w.lam w.mu w.kap w.uinv

theorem trace_rep (w : SplitWitness G T g x₀ y₀) (h : Trace2 G T) :
    TraceRep G T w.matrix := by
  have r := pseudochar_rep h.one h.central h.procesi w.root_sum w.root_prod w.half_eq
    w.gap_inv w.pair_inv
  exact ⟨r.1,r.2.1,r.2.2⟩

/-- The normalized matrix formula is constant on literal trace rows. -/
theorem row_constant (w : SplitWitness G T g x₀ y₀) (h : Trace2 G T) {x y : Γ}
    (e : RowEq G T x y) : w.matrix x=w.matrix y := by
  have a : aF G T g w.mu w.kap x=aF G T g w.mu w.kap y := by
    rw [CoeffMap.aF_polynomial,CoeffMap.aF_polynomial,
      row_trace (row_left h.central e g),row_trace e]
  have b := pairing_row_congr h.central g w.lam w.mu w.kap e (row_self (G := G) (T := T) y₀)
  have c := pairing_row_congr h.central g w.lam w.mu w.kap (row_self (G := G) (T := T) x₀) e
  unfold matrix rho
  rw [a,b,c,row_trace e]

end SplitWitness

/-- Surjective square-zero reduction, with a supplied (not necessarily
    multiplicative) section. Finite modular reductions admit such sections.
    The section is computational data, so no choice axiom is needed. -/
structure SquareZeroReduction (R S : Type) [CommRing R] [CommRing S] where
  map : CoeffMap R S
  lift : S → R
  lift_eq : ∀ a,map.toFun (lift a)=a
  square_zero : ∀ a b,map.toFun a=0 → map.toFun b=0 → a*b=0

namespace SquareZeroReduction
variable {R S : Type} [CommRing R] [CommRing S] (f : SquareZeroReduction R S)

def inverseLift (a : R) (u : S) : R :=
  let b := f.lift u
  b+b-a*b*b

theorem inverseLift_reduce {a : R} {u : S} (h : f.map.toFun a*u=1) :
    f.map.toFun (f.inverseLift a u)=u := by
  unfold inverseLift
  simp only [f.map.map_add,f.map.map_sub,f.map.map_mul,f.lift_eq]
  exact lin_comb (by ring_eq) (lc_add lc_zero (-u) h)

theorem inverseLift_correct {a : R} {u : S} (h : f.map.toFun a*u=1) :
    a*f.inverseLift a u=1 := by
  let b := f.lift u
  have zero : f.map.toFun (1-a*b)=0 := by
    rw [f.map.map_sub,f.map.map_one,f.map.map_mul,f.lift_eq,h]
    ring_eq
  have sq := f.square_zero (1-a*b) (1-a*b) zero zero
  change a*(b+b-a*b*b)=1
  exact lin_comb (by ring_eq) (lc_add lc_zero (-1) sq)

def polynomial (t d x : R) : R := x*x-t*x+d

def rootLift (t d : R) (r v : S) : R :=
  let x := f.lift r
  x-f.lift v*polynomial t d x

theorem rootLift_reduce {t d : R} {r v : S}
    (root : polynomial (f.map.toFun t) (f.map.toFun d) r=0) :
    f.map.toFun (f.rootLift t d r v)=r := by
  unfold rootLift polynomial at *
  simp only [f.map.map_sub,f.map.map_add,f.map.map_mul,f.lift_eq,root]
  ring_eq

/-- Newton correction in a square-zero kernel, with a simple root below. -/
theorem rootLift_correct {t d : R} {r v : S}
    (root : polynomial (f.map.toFun t) (f.map.toFun d) r=0)
    (simple : (r+r-f.map.toFun t)*v=1) :
    polynomial t d (f.rootLift t d r v)=0 := by
  let x := f.lift r
  let b := f.lift v
  let p := polynomial t d x
  have ez : f.map.toFun p=0 := by
    unfold p polynomial
    simp only [x,f.map.map_add,f.map.map_sub,f.map.map_mul,f.lift_eq]
    exact root
  have e := f.square_zero p p ez ez
  have dz : f.map.toFun (1-(x+x-t)*b)=0 := by
    simp only [x,b,f.map.map_one,f.map.map_sub,f.map.map_add,f.map.map_mul,f.lift_eq,simple]
    ring_eq
  have ed := f.square_zero p (1-(x+x-t)*b) ez dz
  change polynomial t d (x-b*p)=0
  unfold polynomial at *
  dsimp only [p] at *
  unfold polynomial at *
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 ed) (b*b) e)

section WitnessLift
variable {Γ : Type} {G : Grp Γ} {T : Γ → R} {U : Γ → S} {g x₀ y₀ : Γ}

structure Lifted (w : SplitWitness G U g x₀ y₀) where
  witness : SplitWitness G T g x₀ y₀
  halfCompat : f.map.toFun witness.half=w.half
  lamCompat : f.map.toFun witness.lam=w.lam
  muCompat : f.map.toFun witness.mu=w.mu
  kapCompat : f.map.toFun witness.kap=w.kap
  invCompat : f.map.toFun witness.uinv=w.uinv

/-- Lift all split reconstruction witnesses from one residual level.
    Gap invertibility and the single pairing unit propagate automatically. -/
def liftWitness (w : SplitWitness G U g x₀ y₀)
    (compat : ∀ x,f.map.toFun (T x)=U x) : f.Lifted (T := T) w := by
  have halfBelow : f.map.toFun ((1:R)+1)*w.half=1 := by
    rw [f.map.map_add,f.map.map_one]
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 w.half_eq)
  let half := f.inverseLift ((1:R)+1) w.half
  have hHalf : ((1:R)+1)*half=1 := f.inverseLift_correct halfBelow
  have hHalfEq : half+half=1 := lin_comb (by ring_eq) (lc_add lc_zero 1 hHalf)
  have halfC : f.map.toFun half=w.half := f.inverseLift_reduce halfBelow
  let t := T g
  let d := half*(t*t-T (G.mul g g))
  have tc : f.map.toFun t=U g := compat g
  have dc : f.map.toFun d=w.lam*w.mu := by
    unfold d
    rw [f.map.map_mul,f.map.map_sub,f.map.map_mul,halfC,tc,compat,← w.root_prod]
    exact lin_comb (by ring_eq) (lc_add lc_zero (w.lam*w.mu) w.half_eq)
  have root : polynomial (f.map.toFun t) (f.map.toFun d) w.lam=0 := by
    rw [tc,dc,← w.root_sum]
    unfold polynomial
    ring_eq
  have simple : (w.lam+w.lam-f.map.toFun t)*w.kap=1 := by
    rw [tc,← w.root_sum]
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 w.gap_inv)
  let lam := f.rootLift t d w.lam w.kap
  have lc : f.map.toFun lam=w.lam := f.rootLift_reduce (v := w.kap) root
  have lr : polynomial t d lam=0 := f.rootLift_correct root simple
  let mu := t-lam
  have mc : f.map.toFun mu=w.mu := by
    unfold mu
    rw [f.map.map_sub,tc,lc,← w.root_sum]
    ring_eq
  have sum : lam+mu=T g := by unfold mu t; ring_eq
  have pd : lam*mu=d := by
    unfold mu polynomial at *
    exact lin_comb (by ring_eq) (lc_add lc_zero (-1) lr)
  have prod : lam*mu+lam*mu=T g*T g-T (G.mul g g) := by
    rw [pd]
    unfold d t
    exact lin_comb (by ring_eq) (lc_add lc_zero (T g*T g-T (G.mul g g)) hHalfEq)
  have gapBelow : f.map.toFun (lam-mu)*w.kap=1 := by
    rw [f.map.map_sub,lc,mc,CommSemiring.mul_comm]
    exact w.gap_inv
  let kap := f.inverseLift (lam-mu) w.kap
  have kc : f.map.toFun kap=w.kap := f.inverseLift_reduce gapBelow
  have gap : kap*(lam-mu)=1 := (CommSemiring.mul_comm _ _).trans (f.inverseLift_correct gapBelow)
  let b := BF G T g lam mu kap x₀ y₀
  have bc : f.map.toFun b=BF G U g w.lam w.mu w.kap x₀ y₀ := by
    unfold b
    rw [f.map.map_BF,lc,mc,kc,show (fun x => f.map.toFun (T x))=U from funext compat]
  have pairBelow : f.map.toFun b*w.uinv=1 := by rw [bc]; exact w.pair_inv
  let uinv := f.inverseLift b w.uinv
  exact ⟨⟨half,lam,mu,kap,uinv,hHalfEq,sum,prod,gap,f.inverseLift_correct pairBelow⟩,
    halfC,lc,mc,kc,f.inverseLift_reduce pairBelow⟩

end WitnessLift
end SquareZeroReduction

section Tower
variable {Γ : Type} {G : Grp Γ} (R : Nat → Type) [∀ n, CommRing (R n)]

/-- A tower of adjacent coefficient maps. The inverse limit here is a
    literal compatible sequence of matrices, without assuming a completed
    local-field topology or identifying it with Z_l. -/
structure CoefficientTower where
  reduce : ∀ n,CoeffMap (R (n+1)) (R n)

variable (C : CoefficientTower R)

def MatrixLimit :=
  {m : ∀ n,M2 (R n) // ∀ n,(C.reduce n).mapMatrix (m (n+1))=m n}

def matrixLimitOne : MatrixLimit R C :=
  ⟨fun _ => M2.one,fun n => (C.reduce n).mapMatrix_one⟩

def matrixLimitMul (a b : MatrixLimit R C) : MatrixLimit R C :=
  ⟨fun n => M2.mul (a.val n) (b.val n),fun n => by
    rw [(C.reduce n).mapMatrix_mul,a.property n,b.property n]⟩

/-- Input traces and the split unit witnesses are required to reduce to
    the preceding levels. The same literal group anchors are fixed. -/
structure CompatibleSplitTrace (T : ∀ n,Γ → R n) (g x₀ y₀ : Γ) where
  traceLaw : ∀ n,Trace2 G (T n)
  traceCompat : ∀ n x,(C.reduce n).toFun (T (n+1) x)=T n x
  witness : ∀ n,SplitWitness G (T n) g x₀ y₀
  halfCompat : ∀ n,(C.reduce n).toFun (witness (n+1)).half=(witness n).half
  lamCompat : ∀ n,(C.reduce n).toFun (witness (n+1)).lam=(witness n).lam
  muCompat : ∀ n,(C.reduce n).toFun (witness (n+1)).mu=(witness n).mu
  kapCompat : ∀ n,(C.reduce n).toFun (witness (n+1)).kap=(witness n).kap
  invCompat : ∀ n,(C.reduce n).toFun (witness (n+1)).uinv=(witness n).uinv

namespace CompatibleSplitTrace
variable {R C} {T : ∀ n,Γ → R n} {g x₀ y₀ : Γ}
variable (w : CompatibleSplitTrace (G := G) R C T g x₀ y₀)

theorem matrix_compat (n : Nat) (x : Γ) :
    (C.reduce n).mapMatrix ((w.witness (n+1)).matrix x)=(w.witness n).matrix x := by
  unfold SplitWitness.matrix
  rw [(C.reduce n).map_rho,w.lamCompat,w.muCompat,w.kapCompat,w.invCompat]
  have h : (fun y => (C.reduce n).toFun (T (n+1) y))=T n := funext (w.traceCompat n)
  rw [h]

def realization (x : Γ) : MatrixLimit R C :=
  ⟨fun n => (w.witness n).matrix x,fun n => w.matrix_compat n x⟩

theorem realization_one :
    w.realization G.one=matrixLimitOne R C := by
  apply Subtype.ext
  funext n
  exact ((w.witness n).trace_rep (w.traceLaw n)).one

theorem realization_mul (x y : Γ) :
    w.realization (G.mul x y)=matrixLimitMul R C (w.realization x) (w.realization y) := by
  apply Subtype.ext
  funext n
  exact ((w.witness n).trace_rep (w.traceLaw n)).mul x y

theorem realization_trace (x : Γ) (n : Nat) :
    M2.trace ((w.realization x).val n)=T n x :=
  ((w.witness n).trace_rep (w.traceLaw n)).trace x

theorem realization_inv (x : Γ) :
    matrixLimitMul R C (w.realization x) (w.realization (G.inv x))=matrixLimitOne R C ∧
    matrixLimitMul R C (w.realization (G.inv x)) (w.realization x)=matrixLimitOne R C := by
  constructor
  · rw [← w.realization_mul,G.mul_inv,w.realization_one]
  · rw [← w.realization_mul,G.inv_mul,w.realization_one]

end CompatibleSplitTrace

/-- Actual square-zero transition data on every coefficient level. -/
structure SquareZeroTower where
  step : ∀ n,SquareZeroReduction (R (n+1)) (R n)

namespace SquareZeroTower
variable {R} (L : SquareZeroTower R)

def coefficientTower : CoefficientTower R := ⟨fun n => (L.step n).map⟩

variable (T : ∀ n,Γ → R n) (g x₀ y₀ : Γ)
variable (compat : ∀ n x,(L.step n).map.toFun (T (n+1) x)=T n x)

/-- Recursion from one residual split witness; the data at each successor
    are obtained by the proved square-zero Newton correction. -/
def witnesses (w₀ : SplitWitness G (T 0) g x₀ y₀) :
    ∀ n,SplitWitness G (T n) g x₀ y₀
  | 0 => w₀
  | n+1 => ((L.step n).liftWitness
      (witnesses w₀ n) (compat n)).witness

def compatible (laws : ∀ n,Trace2 G (T n)) (w₀ : SplitWitness G (T 0) g x₀ y₀) :
    CompatibleSplitTrace (G := G) R L.coefficientTower T g x₀ y₀ where
  traceLaw := laws
  traceCompat := compat
  witness := L.witnesses T g x₀ y₀ compat w₀
  halfCompat := fun n => ((L.step n).liftWitness (L.witnesses T g x₀ y₀ compat w₀ n) (compat n)).halfCompat
  lamCompat := fun n => ((L.step n).liftWitness (L.witnesses T g x₀ y₀ compat w₀ n) (compat n)).lamCompat
  muCompat := fun n => ((L.step n).liftWitness (L.witnesses T g x₀ y₀ compat w₀ n) (compat n)).muCompat
  kapCompat := fun n => ((L.step n).liftWitness (L.witnesses T g x₀ y₀ compat w₀ n) (compat n)).kapCompat
  invCompat := fun n => ((L.step n).liftWitness (L.witnesses T g x₀ y₀ compat w₀ n) (compat n)).invCompat

include compat in
/-- A single residual split and unit-pairing witness suffices for a
    compatible inverse-limit realization. No independent basis choices
    at the successive levels. -/
theorem split_tower_realization (laws : ∀ n,Trace2 G (T n))
    (w₀ : SplitWitness G (T 0) g x₀ y₀) :
    ∃ A : Γ → MatrixLimit R L.coefficientTower,
      A G.one=matrixLimitOne R L.coefficientTower ∧
      (∀ x y,A (G.mul x y)=matrixLimitMul R L.coefficientTower (A x) (A y)) ∧
      (∀ x n,M2.trace ((A x).val n)=T n x) ∧
      (∀ x,matrixLimitMul R L.coefficientTower (A x) (A (G.inv x))=matrixLimitOne R L.coefficientTower ∧
        matrixLimitMul R L.coefficientTower (A (G.inv x)) (A x)=matrixLimitOne R L.coefficientTower) := by
  let w := L.compatible T g x₀ y₀ compat laws w₀
  exact ⟨w.realization,w.realization_one,w.realization_mul,w.realization_trace,w.realization_inv⟩

include compat in
/-- Each finite coefficient coordinate is continuous for a compact directed
    finite-quotient source, given continuity of the corresponding trace.
    This is the inverse-limit cylinder continuity condition. -/
theorem split_tower_continuous {I : Type} (B : FiniteQuotientBasis G I)
    (hc : B.Compact) (ht : ∀ n,B.Continuous (T n))
    (laws : ∀ n,Trace2 G (T n)) (w₀ : SplitWitness G (T 0) g x₀ y₀) :
    ∃ A : Γ → MatrixLimit R L.coefficientTower,
      A G.one=matrixLimitOne R L.coefficientTower ∧
      (∀ x y,A (G.mul x y)=matrixLimitMul R L.coefficientTower (A x) (A y)) ∧
      (∀ x n,M2.trace ((A x).val n)=T n x) ∧
      (∀ n,B.Continuous (fun x => (A x).val n)) := by
  let w := L.compatible T g x₀ y₀ compat laws w₀
  refine ⟨w.realization,w.realization_one,w.realization_mul,w.realization_trace,?_⟩
  intro n
  obtain ⟨i,hi⟩ := B.continuous_uniform_level hc (ht n)
  intro x
  refine ⟨i,?_⟩
  intro y eq
  have row : RowEq G (T n) y x := by
    intro z
    apply hi
    rw [(B.proj i).map_mul,(B.proj i).map_mul,eq]
  exact (w.witness n).row_constant (laws n) row

end SquareZeroTower
end Tower

end Oracles.PseudocharRep
