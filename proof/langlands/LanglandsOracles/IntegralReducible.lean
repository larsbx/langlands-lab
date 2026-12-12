import LanglandsOracles.IntegralTraceUniqueness

/-! Positive integral reducibility scope: an actual zero pairing at every
    coefficient level permits a diagonal split of the trace. A vanishing
    residual pairing alone is not the same hypothesis. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm

structure GapWitness {Γ R : Type} [CommRing R] (G : Grp Γ) (T : Γ → R) (g : Γ) where
  half : R
  lam : R
  mu : R
  kap : R
  half_eq : half+half=1
  root_sum : lam+mu=T g
  root_prod : lam*mu+lam*mu=T g*T g-T (G.mul g g)
  gap_inv : kap*(lam-mu)=1

namespace GapWitness
variable {Γ R : Type} [CommRing R] {G : Grp Γ} {T : Γ → R} {g : Γ}
variable (w : GapWitness G T g)

def diagonal (a : Γ) : M2 R :=
  diag (aF G T g w.mu w.kap a) (T a-aF G T g w.mu w.kap a)

theorem zero_pairing_characters (h : Trace2 G T)
    (zero : ∀ x y,BF G T g w.lam w.mu w.kap x y=0) :
    Character G (aF G T g w.mu w.kap) ∧
      Character G (fun a => T a-aF G T g w.mu w.kap a) ∧ TraceRep G T w.diagonal :=
  pseudochar_rep_reducible h w.root_sum w.root_prod w.half_eq w.gap_inv zero

end GapWitness

section GapLift
variable {Γ R S : Type} [CommRing R] [CommRing S] {G : Grp Γ}
  {T : Γ → R} {U : Γ → S} {g : Γ}

namespace GapWitness
variable (f : SquareZeroReduction R S) (w : GapWitness G U g)

structure Lifted where
  witness : GapWitness G T g
  halfCompat : f.map.toFun witness.half=w.half
  lamCompat : f.map.toFun witness.lam=w.lam
  muCompat : f.map.toFun witness.mu=w.mu
  kapCompat : f.map.toFun witness.kap=w.kap

def liftWitness (compat : ∀ x,f.map.toFun (T x)=U x) : Lifted (T := T) f w := by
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
  have root : SquareZeroReduction.polynomial (f.map.toFun t) (f.map.toFun d) w.lam=0 := by
    rw [tc,dc,← w.root_sum]
    unfold SquareZeroReduction.polynomial
    ring_eq
  have simple : (w.lam+w.lam-f.map.toFun t)*w.kap=1 := by
    rw [tc,← w.root_sum]
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 w.gap_inv)
  let lam := f.rootLift t d w.lam w.kap
  have lc : f.map.toFun lam=w.lam := f.rootLift_reduce (v := w.kap) root
  have lr : SquareZeroReduction.polynomial t d lam=0 := f.rootLift_correct root simple
  let mu := t-lam
  have mc : f.map.toFun mu=w.mu := by
    unfold mu
    rw [f.map.map_sub,tc,lc,← w.root_sum]
    ring_eq
  have sum : lam+mu=T g := by unfold mu t; ring_eq
  have pd : lam*mu=d := by
    unfold mu SquareZeroReduction.polynomial at *
    exact lin_comb (by ring_eq) (lc_add lc_zero (-1) lr)
  have prod : lam*mu+lam*mu=T g*T g-T (G.mul g g) := by
    rw [pd]
    unfold d t
    exact lin_comb (by ring_eq) (lc_add lc_zero (T g*T g-T (G.mul g g)) hHalfEq)
  have gapBelow : f.map.toFun (lam-mu)*w.kap=1 := by
    rw [f.map.map_sub,lc,mc,CommSemiring.mul_comm]
    exact w.gap_inv
  let kap := f.inverseLift (lam-mu) w.kap
  exact ⟨⟨half,lam,mu,kap,hHalfEq,sum,prod,
      (CommSemiring.mul_comm _ _).trans (f.inverseLift_correct gapBelow)⟩,
    halfC,lc,mc,f.inverseLift_reduce gapBelow⟩

theorem Lifted.diagonal_compat {f : SquareZeroReduction R S} {w : GapWitness G U g}
    (l : Lifted (T := T) f w) (compat : ∀ a,f.map.toFun (T a)=U a) (a : Γ) :
    f.map.mapMatrix (l.witness.diagonal a)=w.diagonal a := by
  unfold diagonal
  rw [f.map.map_diag,f.map.map_sub,f.map.map_aF,l.muCompat,l.kapCompat,compat,
    show (fun v => f.map.toFun (T v))=U from funext compat]

end GapWitness
end GapLift

section ReducibleTower
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (L : SquareZeroTower R) (T : ∀ n,Γ → R n) (g : Γ)
  (tc : ∀ n a,(L.step n).map.toFun (T (n+1) a)=T n a)
  (w₀ : GapWitness G (T 0) g)

namespace SquareZeroTower

def gapWitnesses : ∀ n,GapWitness G (T n) g
  | 0 => w₀
  | n+1 => ((gapWitnesses n).liftWitness (L.step n) (tc n)).witness

def diagonalRealization (a : Γ) : MatrixLimit R L.coefficientTower :=
  ⟨fun n => (L.gapWitnesses T g tc w₀ n).diagonal a,fun n =>
    ((L.gapWitnesses T g tc w₀ n).liftWitness (L.step n) (tc n)).diagonal_compat (tc n) a⟩

/-- Full zero-pairing branch, not merely residual reducibility.
    A single residual gap witness lifts the eigenvalues, and the
    zero-pairing identities prove both diagonal characters at all levels. -/
theorem zero_pairing_tower_realization (laws : ∀ n,Trace2 G (T n))
    (zero : ∀ n x y,let w := L.gapWitnesses T g tc w₀ n
      BF G (T n) g w.lam w.mu w.kap x y=0) :
    ∃ A : Γ → MatrixLimit R L.coefficientTower,
      A G.one=matrixLimitOne R L.coefficientTower ∧
      (∀ a b,A (G.mul a b)=matrixLimitMul R L.coefficientTower (A a) (A b)) ∧
      (∀ a n,M2.trace ((A a).val n)=T n a) ∧
      (∀ a n,(A a).val n=(L.gapWitnesses T g tc w₀ n).diagonal a) := by
  let A := L.diagonalRealization T g tc w₀
  have reps (n : Nat) := ((L.gapWitnesses T g tc w₀ n).zero_pairing_characters (laws n) (zero n)).2.2
  refine ⟨A,?_,?_,fun a n => (reps n).trace a,fun _ _ => rfl⟩
  · apply Subtype.ext
    funext n
    exact (reps n).one
  · intro a b
    apply Subtype.ext
    funext n
    exact (reps n).mul a b

end SquareZeroTower
end ReducibleTower

section NonsplitGap
variable {Γ R : Type} [CommRing R] {G : Grp Γ} {T : Γ → R} {δ : R} {g : Γ}
local notation "E" => Quad R δ

namespace GapWitness
variable (w : GapWitness G (fun v : Γ => Quad.lift (δ := δ) (T v)) g)

theorem half_real : w.half.re+w.half.re=1 := congrArg Quad.re w.half_eq

theorem half_fixed : w.half.bar=w.half := by
  have hb := congrArg Quad.bar w.half_eq
  rw [Quad.bar_add,← Quad.lift_one,Quad.bar_lift,Quad.lift_one] at hb
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero w.half hb) (-w.half.bar) w.half_eq)

def descended (a : Γ) : M2 R :=
  descendMatrix (aF G (fun v => Quad.lift (δ := δ) (T v)) g w.mu w.kap a) (0:E)

theorem descended_rep (h : Trace2 G T) (hl : w.lam.bar=w.mu)
    (zero : ∀ a b,BF G (fun v => Quad.lift (δ := δ) (T v)) g w.lam w.mu w.kap a b=0) :
    TraceRep G T w.descended := by
  have hm : w.mu.bar=w.lam := by rw [← hl,Quad.bar_bar]
  have hc := bar_gap_inverse hl hm w.gap_inv
  have hA := (w.zero_pairing_characters (lift_trace (δ := δ) h) zero).2.2
  have shape (a : Γ) : w.diagonal a=hermitianForm (w.diagonal a).a (w.diagonal a).b := by
    simp only [diagonal,diag,hermitianForm,M2.mk.injEq]
    refine ⟨True.intro,True.intro,?_,?_⟩
    · rw [← Quad.lift_zero,Quad.bar_lift,Quad.lift_zero]
    · exact (aF_bar h w.root_sum w.root_prod w.half_real w.gap_inv hm hc a).symm
  exact descend_trace_rep hA shape

end GapWitness
end NonsplitGap

section ExchangeLift
variable {Γ R S : Type} [CommRing R] [CommRing S] {G : Grp Γ}
  {T : Γ → R} {U : Γ → S} {δ : R} {ε : S} {g : Γ}
  (f : SquareZeroReduction R S) (dc : f.map.toFun δ=ε)
  (w : GapWitness G (fun v => Quad.lift (δ := ε) (U v)) g)
  (l : GapWitness.Lifted (T := fun v => Quad.lift (δ := δ) (T v)) (quadSquareZero f dc) w)

theorem gap_exchange_lift (tc : ∀ v,f.map.toFun (T v)=U v) (hl : w.lam.bar=w.mu) :
    l.witness.lam.bar=l.witness.mu := by
  let q := quadSquareZero f dc
  let s := l.witness
  let t := Quad.lift (δ := δ) (T g)
  let d := Quad.lift (δ := δ) (s.half.re*(T g*T g-T (G.mul g g)))
  have dh : d=s.lam*s.mu := by
    unfold d
    rw [Quad.lift_mul,Quad.lift_sub,Quad.lift_mul,← s.root_prod]
    have hh := lift_half (δ := δ) s.half_real
    exact lin_comb (by ring_eq) (lc_add lc_zero (s.lam*s.mu) hh)
  have sr : s.lam+s.mu=t := s.root_sum
  have rl : SquareZeroReduction.polynomial t d s.lam=0 := by
    rw [dh,← sr]; unfold SquareZeroReduction.polynomial; ring_eq
  have rm : SquareZeroReduction.polynomial t d s.mu=0 := by
    rw [dh,← sr]; unfold SquareZeroReduction.polynomial; ring_eq
  have rb : SquareZeroReduction.polynomial t d s.lam.bar=0 := by
    have e := congrArg Quad.bar rl
    unfold SquareZeroReduction.polynomial at *
    simp only [Quad.bar_sub,Quad.bar_mul,Quad.bar_add] at e
    change (_-t.bar*s.lam.bar+d.bar)=(0:Quad R δ).bar at e
    rw [show t.bar=t from Quad.bar_lift _,show d.bar=d from Quad.bar_lift _,
      show (0:Quad R δ).bar=0 from by rw [← Quad.lift_zero,Quad.bar_lift]] at e
    exact e
  have lc : q.map.toFun s.lam=w.lam := l.lamCompat
  have mc : q.map.toFun s.mu=w.mu := l.muCompat
  have barc : q.map.toFun s.lam.bar=w.mu :=
    (quadMap_bar f.map dc _).trans ((congrArg Quad.bar lc).trans hl)
  have simple : (q.map.toFun s.mu+q.map.toFun s.mu-q.map.toFun t)*(-w.kap)=1 := by
    have tg : q.map.toFun t=Quad.lift (δ := ε) (U g) := by
      change (quadMap f.map dc).toFun (Quad.lift (T g))=Quad.lift (U g)
      rw [quadMap_lift,tc]
    rw [mc,tg,← w.root_sum]
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 w.gap_inv)
  exact (q.root_lift_unique rm rb (mc.trans barc.symm) simple).symm

theorem gap_descended_compat (tc : ∀ v,f.map.toFun (T v)=U v) (a : Γ) :
    f.map.mapMatrix (l.witness.descended a)=w.descended a := by
  let q := quadMap f.map dc
  have ct : (fun v => q.toFun (Quad.lift (δ := δ) (T v)))=(fun v => Quad.lift (δ := ε) (U v)) := by
    funext v
    change (quadMap f.map dc).toFun (Quad.lift (T v))=Quad.lift (U v)
    rw [quadMap_lift,tc]
  unfold GapWitness.descended
  rw [map_descendMatrix]
  change descendMatrix (q.toFun (aF _ _ _ _ _ _)) (q.toFun 0)=_
  rw [q.map_aF,q.map_zero,
    show q.toFun l.witness.mu=w.mu from l.muCompat,
    show q.toFun l.witness.kap=w.kap from l.kapCompat,ct]

end ExchangeLift

section NonsplitReducibleTower
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (L : SquareZeroTower R) (T : ∀ n,Γ → R n) (δ : ∀ n,R n) (g : Γ)
  (tc : ∀ n a,(L.step n).map.toFun (T (n+1) a)=T n a)
  (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
  (w₀ : GapWitness G (fun a => Quad.lift (δ := δ 0) (T 0 a)) g)

include tc in
theorem quadraticTraceCompat (n : Nat) (a : Γ) :
    ((quadraticTower L δ dc).step n).map.toFun (Quad.lift (T (n+1) a))=Quad.lift (T n a) := by
  change (quadMap (L.step n).map (dc n)).toFun (Quad.lift (T (n+1) a))=Quad.lift (T n a)
  rw [quadMap_lift,tc]

def quadGapWitnesses : ∀ n,GapWitness G (fun a => Quad.lift (δ := δ n) (T n a)) g :=
  (quadraticTower L δ dc).gapWitnesses (fun n a => Quad.lift (T n a)) g
    (quadraticTraceCompat L T δ tc dc) w₀

theorem quadGap_exchange (hl : w₀.lam.bar=w₀.mu) (n : Nat) :
    (quadGapWitnesses L T δ g tc dc w₀ n).lam.bar=(quadGapWitnesses L T δ g tc dc w₀ n).mu := by
  induction n with
  | zero => exact hl
  | succ n ih =>
    exact gap_exchange_lift (L.step n) (dc n) (quadGapWitnesses L T δ g tc dc w₀ n)
      ((quadGapWitnesses L T δ g tc dc w₀ n).liftWitness ((quadraticTower L δ dc).step n)
        (quadraticTraceCompat L T δ tc dc n)) (tc n) ih

theorem nonsplit_zero_pairing_tower (hl : w₀.lam.bar=w₀.mu)
    (laws : ∀ n,Trace2 G (T n))
    (zero : ∀ n a b,let w := quadGapWitnesses L T δ g tc dc w₀ n
      BF G (fun v => Quad.lift (T n v)) g w.lam w.mu w.kap a b=0) :
    ∃ A : Γ → MatrixLimit R L.coefficientTower,
      A G.one=matrixLimitOne R L.coefficientTower ∧
      (∀ a b,A (G.mul a b)=matrixLimitMul R L.coefficientTower (A a) (A b)) ∧
      (∀ a n,M2.trace ((A a).val n)=T n a) := by
  let A (a : Γ) : MatrixLimit R L.coefficientTower :=
    ⟨fun n => (quadGapWitnesses L T δ g tc dc w₀ n).descended a,fun n =>
      gap_descended_compat (L.step n) (dc n) (quadGapWitnesses L T δ g tc dc w₀ n)
        ((quadGapWitnesses L T δ g tc dc w₀ n).liftWitness ((quadraticTower L δ dc).step n)
          (quadraticTraceCompat L T δ tc dc n)) (tc n) a⟩
  have rep (n : Nat) := (quadGapWitnesses L T δ g tc dc w₀ n).descended_rep (laws n)
    (quadGap_exchange L T δ g tc dc w₀ hl n) (zero n)
  refine ⟨A,?_,?_,fun a n => (rep n).trace a⟩
  · apply Subtype.ext
    funext n
    exact (rep n).one
  · intro a b
    apply Subtype.ext
    funext n
    exact (rep n).mul a b

end NonsplitReducibleTower

end Oracles.PseudocharRep
