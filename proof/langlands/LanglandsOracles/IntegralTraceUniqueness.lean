import LanglandsOracles.IntegralTraceDescent

/-! Integral uniqueness for the split unit-pairing branch. The lower-level
    conjugator is lifted by projecting its columns onto the two eigenlines.
    The normalization is integral because the off-diagonal product is a unit. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm
local infixl:70 " ⬝ " => M2.mul

namespace SplitWitness
variable {Γ R : Type} [CommRing R] {G : Grp Γ} {T : Γ → R} {g x₀ y₀ : Γ}
variable (w : SplitWitness G T g x₀ y₀)

theorem det_anchor : detOf G T w.half g=w.lam*w.mu := by
  unfold detOf
  rw [← w.root_prod]
  exact lin_comb (by ring_eq) (lc_add lc_zero (w.lam*w.mu) w.half_eq)

theorem trace_square_anchor : T (G.mul g g)=w.lam*w.lam+w.mu*w.mu :=
  lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 w.root_prod)
    (-(w.lam+w.mu+T g)) w.root_sum)

theorem a_anchor : aF G T g w.mu w.kap g=w.lam := by
  rw [CoeffMap.aF_polynomial,w.trace_square_anchor,← w.root_sum]
  exact lin_comb (by ring_eq) (lc_add lc_zero w.lam w.gap_inv)

theorem BF_anchor_left (h : Trace2 G T) (v : Γ) :
    BF G T g w.lam w.mu w.kap g v=0 := by
  rw [BF_four]
  have ch := trace_ch h w.half_eq g (G.mul g v)
  rw [G.mul_assoc,w.det_anchor,← w.root_sum] at ch
  exact lin_comb (by ring_eq) (lc_add lc_zero (w.kap*(-w.kap)) ch)

theorem BF_anchor_right (h : Trace2 G T) (v : Γ) :
    BF G T g w.lam w.mu w.kap v g=0 := by
  rw [BF_four]
  have e1 : T (G.mul g (G.mul v (G.mul g g)))=T (G.mul g (G.mul g (G.mul g v))) := by
    rw [h.central g (G.mul v (G.mul g g)),G.mul_assoc v (G.mul g g) g,
      h.central v (G.mul (G.mul g g) g),G.mul_assoc g g g,
      G.mul_assoc g (G.mul g g) v,G.mul_assoc g g v]
  have e2 : T (G.mul g (G.mul v g))=T (G.mul g (G.mul g v)) := by
    rw [← G.mul_assoc,h.central (G.mul g v) g]
  have e3 : T (G.mul v (G.mul g g))=T (G.mul g (G.mul g v)) := by
    rw [h.central v (G.mul g g),G.mul_assoc]
  have e4 := h.central v g
  rw [e1,e2,e3,e4]
  have t := w.BF_anchor_left h v
  rw [BF_four] at t
  exact t

theorem matrix_anchor (h : Trace2 G T) : w.matrix g=diag w.lam w.mu := by
  unfold matrix rho diag
  rw [w.a_anchor,w.BF_anchor_left h,w.BF_anchor_right h,Semiring.zero_mul,← w.root_sum]
  simp only [M2.mk.injEq]
  exact ⟨True.intro,True.intro,True.intro,by ring_eq⟩

theorem matrix_anchor_c : (w.matrix y₀).c=1 := w.pair_inv

/-- Once the anchor is diagonal, the unit pairing gives the integral
    normalizing diagonal matrix and its explicit inverse. -/
theorem normalized_conjugator {A : Γ → M2 R} (hA : TraceRep G T A) (h : Trace2 G T)
    (hg : A g=diag w.lam w.mu) :
    let P := diag (1:R) (A y₀).c
    let Q := diag (1:R) ((A x₀).b*w.uinv)
    P ⬝ Q=M2.one ∧ Q ⬝ P=M2.one ∧ ∀ v,A v ⬝ P=P ⬝ w.matrix v := by
  have a v := aF_of_diagonal hA h w.root_sum w.root_prod w.half_eq w.gap_inv hg v
  have b v z := BF_of_diagonal hA w.gap_inv hg v z
  have unit : (A x₀).b * (A y₀).c * w.uinv=1 :=
    (congrArg (·*w.uinv) (b x₀ y₀)).symm.trans w.pair_inv
  dsimp
  refine ⟨?_,?_,?_⟩
  · simp only [diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 unit)
  · simp only [diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 unit)
  · intro v
    simp only [diag,M2.mul,M2.mk.injEq,matrix,rho,a,b,← hA.trace v,M2.trace]
    refine ⟨?_,?_,?_,?_⟩
    · ring_eq
    · ring_eq
    · exact lin_comb (by ring_eq) (lc_add lc_zero (-(A v).c) unit)
    · ring_eq

end SplitWitness

section Eigenprojection
variable {R S : Type} [CommRing R] [CommRing S]

/-- Apply the two complementary spectral idempotents to the first and
    second columns respectively, with a fixed ordering of the roots. -/
def projectBasis (M P : M2 R) (lam mu κ : R) : M2 R :=
  ⟨κ*((M.a-mu)*P.a+M.b*P.c), κ*((lam-M.a)*P.b-M.b*P.d),
    κ*(M.c*P.a+(M.d-mu)*P.c), κ*(-M.c*P.b+(lam-M.d)*P.d)⟩

theorem projectBasis_eigen (M P : M2 R) {lam mu κ : R}
    (hs : lam+mu=M2.trace M) (hp : determinant M=lam*mu) :
    M ⬝ projectBasis M P lam mu κ=projectBasis M P lam mu κ ⬝ diag lam mu := by
  unfold M2.trace at hs
  unfold determinant at hp
  simp only [projectBasis,diag,M2.mul,M2.mk.injEq]
  refine ⟨?_,?_,?_,?_⟩
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-κ*(M.a*P.a+M.b*P.c)) hs) (-κ*P.a) hp)
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (κ*(M.a*P.b+M.b*P.d)) hs) (κ*P.b) hp)
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-κ*(M.c*P.a+M.d*P.c)) hs) (-κ*P.c) hp)
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (κ*(M.c*P.b+M.d*P.d)) hs) (κ*P.d) hp)

theorem projectBasis_fixed (M P : M2 R) {lam mu κ : R}
    (hk : κ*(lam-mu)=1) (e : M ⬝ P=P ⬝ diag lam mu) :
    projectBasis M P lam mu κ=P := by
  simp only [M2.mul,diag,M2.mk.injEq] at e
  obtain ⟨ea,eb,ec,ed⟩ := e
  have eta : P=⟨P.a,P.b,P.c,P.d⟩ := by cases P; rfl
  conv => rhs; rw [eta]
  simp only [projectBasis,M2.mk.injEq]
  refine ⟨?_,?_,?_,?_⟩
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero κ ea) P.a hk)
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-κ) eb) P.b hk)
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero κ ec) P.c hk)
  · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-κ) ed) P.d hk)

theorem map_projectBasis (f : CoeffMap R S) (M P : M2 R) (lam mu κ : R) :
    f.mapMatrix (projectBasis M P lam mu κ)=
      projectBasis (f.mapMatrix M) (f.mapMatrix P) (f.toFun lam) (f.toFun mu) (f.toFun κ) := by
  simp only [projectBasis,CoeffMap.mapMatrix,f.map_mul,f.map_add,f.map_sub,f.map_neg]

theorem CoeffMap.map_det (f : CoeffMap R S) (M : M2 R) :
    f.toFun (determinant M)=determinant (f.mapMatrix M) := by
  simp only [determinant,CoeffMap.mapMatrix,f.map_mul,f.map_sub]

theorem CoeffMap.map_diag (f : CoeffMap R S) (a b : R) :
    f.mapMatrix (diag a b)=diag (f.toFun a) (f.toFun b) := by
  simp only [diag,CoeffMap.mapMatrix,f.map_zero]

namespace SquareZeroReduction
variable (f : SquareZeroReduction R S)

def lift_matrix (P : M2 S) : M2 R := ⟨f.lift P.a,f.lift P.b,f.lift P.c,f.lift P.d⟩

theorem lift_matrix_reduce (P : M2 S) : f.map.mapMatrix (f.lift_matrix P)=P := by
  cases P
  simp only [lift_matrix,CoeffMap.mapMatrix,f.lift_eq]

theorem matrix_inverse_lift {P : M2 R} {P₀ Q₀ : M2 S}
    (pr : f.map.mapMatrix P=P₀) (base : P₀ ⬝ Q₀=M2.one) :
    ∃ Q : M2 R,P ⬝ Q=M2.one ∧ Q ⬝ P=M2.one ∧ f.map.mapMatrix Q=Q₀ := by
  have d : f.map.toFun (determinant P)*determinant Q₀=1 := by
    rw [f.map.map_det,pr,← determinant_mul,base,determinant_one]
  obtain ⟨Q,hPQ,hQP⟩ := matrix_inverse P _ (f.inverseLift_correct d)
  have red : P₀ ⬝ f.map.mapMatrix Q=M2.one := by
    rw [← pr,← f.map.mapMatrix_mul,hPQ,f.map.mapMatrix_one]
  have red' : f.map.mapMatrix Q ⬝ P₀=M2.one := by
    rw [← pr,← f.map.mapMatrix_mul,hQP,f.map.mapMatrix_one]
  have eq : f.map.mapMatrix Q=Q₀ := by
    calc f.map.mapMatrix Q = f.map.mapMatrix Q ⬝ M2.one := (M2.mul_one csrOfRing _).symm
      _ = f.map.mapMatrix Q ⬝ (P₀ ⬝ Q₀) := by rw [base]
      _ = Q₀ := by rw [← M2.mul_assoc csrOfRing,red',M2.one_mul csrOfRing]
  exact ⟨Q,hPQ,hQP,eq⟩

end SquareZeroReduction
end Eigenprojection

section Conjugator
variable {Γ R : Type} [CommRing R]

/-- Computational conjugator data; unlike a mere existential proposition,
    these fields can be used to recurse through the coefficient tower. -/
structure IntegralConjugator (A B : Γ → M2 R) where
  p : M2 R
  q : M2 R
  pq : p ⬝ q=M2.one
  qp : q ⬝ p=M2.one
  inter : ∀ x,A x ⬝ p=p ⬝ B x

namespace IntegralConjugator
variable {A B D : Γ → M2 R}

def trans (a : IntegralConjugator A B) (b : IntegralConjugator B D) : IntegralConjugator A D where
  p := a.p ⬝ b.p
  q := b.q ⬝ a.q
  pq := GL2.mul_inv_witness csrOfRing a.pq b.pq
  qp := GL2.mul_inv_witness csrOfRing b.qp a.qp
  inter x := by rw [← M2.mul_assoc csrOfRing,a.inter,M2.mul_assoc csrOfRing,b.inter,← M2.mul_assoc csrOfRing]

def symm (a : IntegralConjugator A B) : IntegralConjugator B A where
  p := a.q
  q := a.p
  pq := a.qp
  qp := a.pq
  inter x := by
    have e : a.q ⬝ A x ⬝ a.p=B x := by
      rw [M2.mul_assoc csrOfRing,a.inter,← M2.mul_assoc csrOfRing,a.qp,M2.one_mul csrOfRing]
    calc B x ⬝ a.q = (a.q ⬝ A x ⬝ a.p) ⬝ a.q := congrArg (fun M => M ⬝ a.q) e.symm
      _ = a.q ⬝ A x := by rw [M2.mul_assoc csrOfRing,a.pq,M2.mul_one csrOfRing]

theorem conjugate (a : IntegralConjugator A B) : Conjugate A B :=
  ⟨a.p,a.q,a.pq,a.qp,a.inter⟩

end IntegralConjugator
end Conjugator

section LiftConjugator
variable {Γ R S : Type} [CommRing R] [CommRing S] {G : Grp Γ}
  {T : Γ → R} {U : Γ → S} {g x₀ y₀ : Γ}

def adjInverse (P : M2 R) (u : R) : M2 R :=
  ⟨u*P.d,-(u*P.b),-(u*P.c),u*P.a⟩

theorem adjInverse_spec (P : M2 R) (u : R) (hu : determinant P*u=1) :
    P ⬝ adjInverse P u=M2.one ∧ adjInverse P u ⬝ P=M2.one := by
  constructor <;> simp only [adjInverse,M2.mul,M2.one,M2.mk.injEq] <;>
    refine ⟨?_,?_,?_,?_⟩
  all_goals first | ring_eq | exact lin_comb (by simp only [determinant]; ring_eq) (lc_add lc_zero 1 hu)

theorem inverse_eq_of_left_right {P Q V : M2 R} (h1 : Q ⬝ P=M2.one)
    (h2 : P ⬝ V=M2.one) : Q=V := by
  calc Q = Q ⬝ M2.one := (M2.mul_one csrOfRing _).symm
    _ = Q ⬝ (P ⬝ V) := by rw [h2]
    _ = V := by rw [← M2.mul_assoc csrOfRing,h1,M2.one_mul csrOfRing]

namespace SquareZeroReduction
variable (f : SquareZeroReduction R S)
variable {w₀ : SplitWitness G U g x₀ y₀} (l : f.Lifted (T := T) w₀)

/-- Lift an actual intertwiner to a normalized split realization. The
    resulting conjugator reduces to the *given* lower-level conjugator. -/
structure ConjugatorLift {A : Γ → M2 R} {A₀ : Γ → M2 S}
    (c₀ : IntegralConjugator A₀ w₀.matrix) where
  conj : IntegralConjugator A l.witness.matrix
  pCompat : f.map.mapMatrix conj.p=c₀.p
  qCompat : f.map.mapMatrix conj.q=c₀.q

def liftConjugator {A : Γ → M2 R} {A₀ : Γ → M2 S}
    (h : Trace2 G T) (h₀ : Trace2 G U) (hA : TraceRep G T A)
    (compat : ∀ a,f.map.mapMatrix (A a)=A₀ a)
    (c₀ : IntegralConjugator A₀ w₀.matrix) : ConjugatorLift (A := A) f l c₀ := by
  let w := l.witness
  let P := projectBasis (A g) (f.lift_matrix c₀.p) w.lam w.mu w.kap
  have eig0 := c₀.inter g
  rw [w₀.matrix_anchor h₀] at eig0
  have pr : f.map.mapMatrix P=c₀.p := by
    unfold P
    rw [map_projectBasis,compat,f.lift_matrix_reduce,
      show f.map.toFun w.lam=w₀.lam from l.lamCompat,
      show f.map.toFun w.mu=w₀.mu from l.muCompat,
      show f.map.toFun w.kap=w₀.kap from l.kapCompat]
    exact projectBasis_fixed _ _ w₀.gap_inv eig0
  have detU : f.map.toFun (determinant P)*determinant c₀.q=1 := by
    rw [f.map.map_det,pr,← determinant_mul,c₀.pq,determinant_one]
  let Q := adjInverse P (f.inverseLift (determinant P) (determinant c₀.q))
  have invs : P ⬝ Q=M2.one ∧ Q ⬝ P=M2.one := adjInverse_spec _ _ (f.inverseLift_correct detU)
  have qr : f.map.mapMatrix Q=c₀.q := by
    apply inverse_eq_of_left_right (P := c₀.p)
    · rw [← pr,← f.map.mapMatrix_mul,invs.2,f.map.mapMatrix_one]
    · exact c₀.pq
  have detg : determinant (A g)=w.lam*w.mu := (determinant_rep hA w.half_eq g).trans w.det_anchor
  have sumg : w.lam+w.mu=M2.trace (A g) := w.root_sum.trans (hA.trace g).symm
  have eig : A g ⬝ P=P ⬝ diag w.lam w.mu := projectBasis_eigen _ _ sumg detg
  let B := inBasis A P Q
  have hB := inBasis_rep hA P Q invs.1 invs.2
  have hg : B g=diag w.lam w.mu := by
    unfold B inBasis
    rw [eig,← M2.mul_assoc csrOfRing,invs.2,M2.one_mul csrOfRing]
  have lower (a : Γ) : f.map.mapMatrix (B a)=w₀.matrix a := by
    unfold B inBasis
    rw [f.map.mapMatrix_mul,f.map.mapMatrix_mul,pr,qr,compat,c₀.inter,
      ← M2.mul_assoc csrOfRing,c₀.qp,M2.one_mul csrOfRing]
  let V := diag (1:R) (B y₀).c
  let W := diag (1:R) ((B x₀).b*w.uinv)
  have nr := w.normalized_conjugator hB h hg
  have vRed : f.map.mapMatrix V=M2.one := by
    have cr : f.map.toFun (B y₀).c=1 := (congrArg M2.c (lower y₀)).trans w₀.matrix_anchor_c
    unfold V
    rw [f.map.map_diag,f.map.map_one,cr]
    rfl
  have wRed : f.map.mapMatrix W=M2.one := by
    have e : f.map.mapMatrix (W ⬝ V)=f.map.mapMatrix M2.one :=
      congrArg f.map.mapMatrix nr.2.1
    rw [f.map.mapMatrix_mul,vRed,f.map.mapMatrix_one,M2.mul_one csrOfRing] at e
    exact e
  let p := P ⬝ V
  let q := W ⬝ Q
  have pq : p ⬝ q=M2.one := GL2.mul_inv_witness csrOfRing invs.1 nr.1
  have qp : q ⬝ p=M2.one := GL2.mul_inv_witness csrOfRing nr.2.1 invs.2
  have inter (a : Γ) : A a ⬝ p=p ⬝ w.matrix a := by
    have ab : A a ⬝ P=P ⬝ B a := by
      unfold B inBasis
      rw [← M2.mul_assoc csrOfRing,invs.1,M2.one_mul csrOfRing]
    unfold p
    rw [← M2.mul_assoc csrOfRing,ab,M2.mul_assoc csrOfRing,nr.2.2 a,← M2.mul_assoc csrOfRing]
  refine ⟨⟨p,q,pq,qp,inter⟩,?_,?_⟩
  · unfold p
    rw [f.map.mapMatrix_mul,pr,vRed,M2.mul_one csrOfRing]
  · unfold q
    rw [f.map.mapMatrix_mul,wRed,qr,M2.one_mul csrOfRing]

end SquareZeroReduction
end LiftConjugator

section TowerUniqueness
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (L : SquareZeroTower R) (T : ∀ n,Γ → R n) (g x₀ y₀ : Γ)
  (tc : ∀ n a,(L.step n).map.toFun (T (n+1) a)=T n a)
  (laws : ∀ n,Trace2 G (T n))
  (w₀ : SplitWitness G (T 0) g x₀ y₀)
  (A : ∀ n,Γ → M2 (R n)) (aRep : ∀ n,TraceRep G (T n) (A n))
  (ac : ∀ n a,(L.step n).map.mapMatrix (A (n+1) a)=A n a)

namespace SquareZeroTower

def splitConjugators (c₀ : IntegralConjugator (A 0) w₀.matrix) :
    ∀ n,IntegralConjugator (A n) (L.witnesses T g x₀ y₀ tc w₀ n).matrix
  | 0 => c₀
  | n+1 => ((L.step n).liftConjugator
    ((L.step n).liftWitness (L.witnesses T g x₀ y₀ tc w₀ n) (tc n))
    (laws (n+1)) (laws n) (aRep (n+1)) (ac n) (splitConjugators c₀ n)).conj

theorem splitConjugators_p_compat (c₀ : IntegralConjugator (A 0) w₀.matrix) (n : Nat) :
    (L.step n).map.mapMatrix (L.splitConjugators T g x₀ y₀ tc laws w₀ A aRep ac c₀ (n+1)).p=
      (L.splitConjugators T g x₀ y₀ tc laws w₀ A aRep ac c₀ n).p :=
  ((L.step n).liftConjugator
    ((L.step n).liftWitness (L.witnesses T g x₀ y₀ tc w₀ n) (tc n))
    (laws (n+1)) (laws n) (aRep (n+1)) (ac n)
    (L.splitConjugators T g x₀ y₀ tc laws w₀ A aRep ac c₀ n)).pCompat

theorem splitConjugators_q_compat (c₀ : IntegralConjugator (A 0) w₀.matrix) (n : Nat) :
    (L.step n).map.mapMatrix (L.splitConjugators T g x₀ y₀ tc laws w₀ A aRep ac c₀ (n+1)).q=
      (L.splitConjugators T g x₀ y₀ tc laws w₀ A aRep ac c₀ n).q :=
  ((L.step n).liftConjugator
    ((L.step n).liftWitness (L.witnesses T g x₀ y₀ tc w₀ n) (tc n))
    (laws (n+1)) (laws n) (aRep (n+1)) (ac n)
    (L.splitConjugators T g x₀ y₀ tc laws w₀ A aRep ac c₀ n)).qCompat

include laws aRep ac in
/-- Any compatible integral realization of the split residual trace is
    conjugate by a *single compatible sequence* of invertible matrices.
    We choose the residue-field conjugator once; the higher conjugators
    are computed, not selected by countable choice. -/
theorem split_tower_unique [DecidableEq (R 0)] (F : FieldLaw (R 0)) :
    ∃ P Q : MatrixLimit R L.coefficientTower,
      matrixLimitMul R L.coefficientTower P Q=matrixLimitOne R L.coefficientTower ∧
      matrixLimitMul R L.coefficientTower Q P=matrixLimitOne R L.coefficientTower ∧
      ∀ n a,A n a ⬝ P.val n=P.val n ⬝ (L.witnesses T g x₀ y₀ tc w₀ n).matrix a := by
  obtain ⟨p,q,pq,qp,inter⟩ := pseudochar_rep_unique F (aRep 0) (laws 0)
    w₀.root_sum w₀.root_prod w₀.half_eq w₀.gap_inv w₀.pair_inv
  let c₀ : IntegralConjugator (A 0) w₀.matrix := ⟨p,q,pq,qp,inter⟩
  let c := L.splitConjugators T g x₀ y₀ tc laws w₀ A aRep ac c₀
  let P : MatrixLimit R L.coefficientTower :=
    ⟨fun n => (c n).p,L.splitConjugators_p_compat T g x₀ y₀ tc laws w₀ A aRep ac c₀⟩
  let Q : MatrixLimit R L.coefficientTower :=
    ⟨fun n => (c n).q,L.splitConjugators_q_compat T g x₀ y₀ tc laws w₀ A aRep ac c₀⟩
  refine ⟨P,Q,?_,?_,fun n a => (c n).inter a⟩
  · apply Subtype.ext
    funext n
    exact (c n).pq
  · apply Subtype.ext
    funext n
    exact (c n).qp

end SquareZeroTower
end TowerUniqueness

section LimitInverse
variable {R : Nat → Type} [∀ n,CommRing (R n)] (L : SquareZeroTower R)
  (P : MatrixLimit R L.coefficientTower)

structure DetUnit {K : Type} [CommRing K] (M : M2 K) where
  inv : K
  unit : determinant M*inv=1

def detUnits (d₀ : DetUnit (P.val 0)) : ∀ n,DetUnit (P.val n)
  | 0 => d₀
  | n+1 =>
    let prev := detUnits d₀ n
    have eq : (L.step n).map.toFun (determinant (P.val (n+1)))*prev.inv=1 := by
      rw [(L.step n).map.map_det,show (L.step n).map.mapMatrix (P.val (n+1))=P.val n from P.property n]
      exact prev.unit
    ⟨(L.step n).inverseLift (determinant (P.val (n+1))) prev.inv,
      (L.step n).inverseLift_correct eq⟩

theorem detUnits_compat (d₀ : DetUnit (P.val 0)) (n : Nat) :
    (L.step n).map.toFun (detUnits L P d₀ (n+1)).inv=(detUnits L P d₀ n).inv := by
  change (L.step n).map.toFun ((L.step n).inverseLift _ (detUnits L P d₀ n).inv)=_
  apply (L.step n).inverseLift_reduce
  rw [(L.step n).map.map_det,show (L.step n).map.mapMatrix (P.val (n+1))=P.val n from P.property n]
  exact (detUnits L P d₀ n).unit

theorem map_adjInverse {K E : Type} [CommRing K] [CommRing E] (f : CoeffMap K E)
    (M : M2 K) (u : K) :
    f.mapMatrix (adjInverse M u)=adjInverse (f.mapMatrix M) (f.toFun u) := by
  simp only [CoeffMap.mapMatrix,adjInverse,f.map_mul,f.map_neg]

def limitInverse (d₀ : DetUnit (P.val 0)) : MatrixLimit R L.coefficientTower :=
  ⟨fun n => adjInverse (P.val n) (detUnits L P d₀ n).inv,fun n => by
    change (L.step n).map.mapMatrix _=_
    rw [map_adjInverse,show (L.step n).map.mapMatrix (P.val (n+1))=P.val n from P.property n,detUnits_compat L P d₀ n]⟩

theorem limitInverse_spec (d₀ : DetUnit (P.val 0)) :
    matrixLimitMul R L.coefficientTower P (limitInverse L P d₀)=matrixLimitOne R L.coefficientTower ∧
    matrixLimitMul R L.coefficientTower (limitInverse L P d₀) P=matrixLimitOne R L.coefficientTower := by
  constructor <;> apply Subtype.ext <;> funext n
  · exact (adjInverse_spec _ _ (detUnits L P d₀ n).unit).1
  · exact (adjInverse_spec _ _ (detUnits L P d₀ n).unit).2

end LimitInverse

inductive PencilChoice where
  | real | plus | minus

def descentPencil {K : Type} [CommRing K] {δ : K} (c : PencilChoice) (P : M2 (Quad K δ)) : M2 K :=
  match c with
  | .real => realMatrix P
  | .plus => plusMatrix (realMatrix P) (imagMatrix P)
  | .minus => minusMatrix (realMatrix P) (imagMatrix P)

theorem descent_pencil_unit {K : Type} [CommRing K] [DecidableEq K] {δ : K}
    (F : FieldLaw K) (FE : FieldLaw (Quad K δ)) {half : K} (hh : half+half=1)
    (P Q : M2 (Quad K δ)) (inv : P ⬝ Q=M2.one) :
    ∃ c : PencilChoice,∃ u : K,determinant (descentPencil c P)*u=1 := by
  have du : determinant P*determinant Q=1 := by rw [← determinant_mul,inv,determinant_one]
  have dn := FE.ne_zero_of_unit du
  by_cases z0 : determinant (realMatrix P)=0
  · by_cases zp : determinant (plusMatrix (realMatrix P) (imagMatrix P))=0
    · by_cases zm : determinant (minusMatrix (realMatrix P) (imagMatrix P))=0
      · exact False.elim (dn (singular_three hh P z0 zp zm))
      · obtain ⟨u,hu⟩ := F.inv _ zm
        exact ⟨.minus,u,hu⟩
    · obtain ⟨u,hu⟩ := F.inv _ zp
      exact ⟨.plus,u,hu⟩
  · obtain ⟨u,hu⟩ := F.inv _ z0
    exact ⟨.real,u,hu⟩

theorem descent_pencil_inter {K : Type} [CommRing K] {δ : K}
    (A B : M2 K) (P : M2 (Quad K δ)) (c : PencilChoice)
    (e : liftMatrix A ⬝ P=P ⬝ liftMatrix B) :
    A ⬝ descentPencil c P=descentPencil c P ⬝ B := by
  have re := congrArg realMatrix e
  rw [real_mul_left,real_mul_right] at re
  have im := congrArg imagMatrix e
  rw [imag_mul_left,imag_mul_right] at im
  cases c with
  | real => exact re
  | plus => exact plus_intertwines _ _ _ _ re im
  | minus => exact minus_intertwines _ _ _ _ re im

theorem descent_pencil_map {R S : Type} [CommRing R] [CommRing S] {δ : R} {ε : S}
    (f : CoeffMap R S) (hd : f.toFun δ=ε) (c : PencilChoice) (P : M2 (Quad R δ)) :
    f.mapMatrix (descentPencil c P)=descentPencil c ((quadMap f hd).mapMatrix P) := by
  cases c <;> simp only [descentPencil,realMatrix,imagMatrix,plusMatrix,minusMatrix,
    CoeffMap.mapMatrix,quadMap,f.map_add,f.map_sub]

theorem quad_map_liftMatrix {R S : Type} [CommRing R] [CommRing S] {δ : R} {ε : S}
    (f : CoeffMap R S) (hd : f.toFun δ=ε) (P : M2 R) :
    (quadMap f hd).mapMatrix (liftMatrix P)=liftMatrix (f.mapMatrix P) := by
  simp only [CoeffMap.mapMatrix,liftMatrix,quadMap_lift]

section NonsplitUnique
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (L : SquareZeroTower R) (T : ∀ n,Γ → R n) (δ : ∀ n,R n) (g x : Γ)
  (tc : ∀ n a,(L.step n).map.toFun (T (n+1) a)=T n a)
  (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
  (laws : ∀ n,Trace2 G (T n))
  (w₀ : NonsplitWitness G (T 0) (δ 0) g x)

def quadraticTower : SquareZeroTower (fun n => Quad (R n) (δ n)) :=
  ⟨fun n => quadSquareZero (L.step n) (dc n)⟩

include tc dc laws w₀ in
/-- Any two compatible base-ring representations of the nonsplit
    absolutely irreducible residual trace are integrally conjugate.
    Choose the determinant pencil member once at the residue field,
    not independently at each level. -/
theorem nonsplit_tower_unique_pair [DecidableEq (R 0)] (F : FieldLaw (R 0))
    (hn : ∀ z : R 0,z*z≠δ 0)
    (A B : ∀ n,Γ → M2 (R n))
    (ha : ∀ n,TraceRep G (T n) (A n)) (hb : ∀ n,TraceRep G (T n) (B n))
    (ac : ∀ n v,(L.step n).map.mapMatrix (A (n+1) v)=A n v)
    (bc : ∀ n v,(L.step n).map.mapMatrix (B (n+1) v)=B n v) :
    ∃ P Q : MatrixLimit R L.coefficientTower,
      matrixLimitMul R L.coefficientTower P Q=matrixLimitOne R L.coefficientTower ∧
      matrixLimitMul R L.coefficientTower Q P=matrixLimitOne R L.coefficientTower ∧
      ∀ n v,A n v ⬝ P.val n=P.val n ⬝ B n v := by
  let E := fun n => Quad (R n) (δ n)
  letI : ∀ n,CommRing (E n) := fun _ => inferInstance
  let Lq := quadraticTower L δ dc
  let U := fun n v => Quad.lift (δ := δ n) (T n v)
  let A' := fun n v => liftMatrix (δ := δ n) (A n v)
  let B' := fun n v => liftMatrix (δ := δ n) (B n v)
  have uq (n : Nat) (v : Γ) : (Lq.step n).map.toFun (U (n+1) v)=U n v := by
    change (quadMap (L.step n).map (dc n)).toFun (Quad.lift (T (n+1) v))=Quad.lift (T n v)
    rw [quadMap_lift,tc]
  have aq (n : Nat) (v : Γ) : (Lq.step n).map.mapMatrix (A' (n+1) v)=A' n v := by
    change (quadMap (L.step n).map (dc n)).mapMatrix (liftMatrix (A (n+1) v))=liftMatrix (A n v)
    rw [quad_map_liftMatrix,ac]
  have bq (n : Nat) (v : Γ) : (Lq.step n).map.mapMatrix (B' (n+1) v)=B' n v := by
    change (quadMap (L.step n).map (dc n)).mapMatrix (liftMatrix (B (n+1) v))=liftMatrix (B n v)
    rw [quad_map_liftMatrix,bc]
  have ul (n : Nat) : Trace2 G (U n) := lift_trace (δ := δ n) (laws n)
  have al (n : Nat) : TraceRep G (U n) (A' n) := lift_trace_rep (δ := δ n) (ha n)
  have bl (n : Nat) : TraceRep G (U n) (B' n) := lift_trace_rep (δ := δ n) (hb n)
  let FE := Quad.fieldLaw F hn
  obtain ⟨PA,QA,pa,qa,ia⟩ := Lq.split_tower_unique U g x x uq ul w₀.split A' al aq FE
  obtain ⟨PB,QB,pb,qb,ib⟩ := Lq.split_tower_unique U g x x uq ul w₀.split B' bl bq FE
  let C n : IntegralConjugator (A' n) (B' n) :=
    let a : IntegralConjugator (A' n) (Lq.witnesses U g x x uq w₀.split n).matrix :=
      ⟨PA.val n,QA.val n,congrArg (fun M => M.val n) pa,congrArg (fun M => M.val n) qa,ia n⟩
    let b : IntegralConjugator (B' n) (Lq.witnesses U g x x uq w₀.split n).matrix :=
      ⟨PB.val n,QB.val n,congrArg (fun M => M.val n) pb,congrArg (fun M => M.val n) qb,ib n⟩
    a.trans b.symm
  have pcompat (n : Nat) : (Lq.step n).map.mapMatrix (C (n+1)).p=(C n).p := by
    change (Lq.step n).map.mapMatrix (PA.val (n+1) ⬝ QB.val (n+1))=PA.val n ⬝ QB.val n
    rw [(Lq.step n).map.mapMatrix_mul]
    exact congr (congrArg M2.mul (PA.property n)) (QB.property n)
  obtain ⟨c,u,du⟩ := descent_pencil_unit F FE w₀.half_eq (C 0).p (C 0).q (C 0).pq
  let P : MatrixLimit R L.coefficientTower :=
    ⟨fun n => descentPencil c (C n).p,fun n => by
      change (L.step n).map.mapMatrix (descentPencil c (C (n+1)).p)=descentPencil c (C n).p
      rw [descent_pencil_map (L.step n).map (dc n)]
      exact congrArg (descentPencil c) (pcompat n)⟩
  let d₀ : DetUnit (P.val 0) := ⟨u,du⟩
  have inv := limitInverse_spec L P d₀
  exact ⟨P,limitInverse L P d₀,inv.1,inv.2,fun n v =>
    descent_pencil_inter (A n v) (B n v) (C n).p c ((C n).inter v)⟩

end NonsplitUnique

end Oracles.PseudocharRep
