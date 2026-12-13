import LanglandsOracles.AdicCoefficientLimit

namespace Oracles.PseudocharRep
open Lean.Grind RingNorm
local infixl:70 " ⬝ " => M2.mul

section NormCriterion
variable {R : Type} [CommRing R] {δ p : R}
local notation "E" => Quad R δ

/-- No inverse of z, or of its norm, is used. -/
def weightedDescend (z : E) (v : WeightedUnits p δ) : M2 R :=
  descendMatrix v.val.val.1.a (v.val.val.1.b*z)

theorem weighted_descend_mul (z : E) (hz : z*z.bar=Quad.lift p)
    (a b c d : E) :
    descendMatrix (a*c+Quad.lift p*b*d.bar) ((a*d+b*c.bar)*z) =
      descendMatrix a (b*z) ⬝ descendMatrix c (d*z) := by
  rw [← descend_mul, Quad.bar_mul]
  have h₁ : a*c+Quad.lift p*b*d.bar=a*c+(b*z)*(d.bar*z.bar) :=
    lin_comb (by ring_eq) (lc_add lc_zero (-(b*d.bar)) hz)
  have h₂ : (a*d+b*c.bar)*z=a*(d*z)+(b*z)*c.bar := by ring_eq
  rw [h₁,h₂]

theorem weighted_norm_realization (z : E) (hz : z.norm=p) :
    TraceRep (weightedGroup p δ) weightedTrace (weightedDescend z) := by
  have hzz : z*z.bar=Quad.lift p := (Quad.mul_bar z).trans (congrArg Quad.lift hz)
  refine ⟨?_,?_,?_⟩
  · change descendMatrix (1:E) (0*z)=M2.one
    rw [Semiring.zero_mul]
    exact descend_one
  · intro x y
    have e : ((weightedGroup p δ).mul x y).val.val.1 =
      weightedForm p (x.val.val.1.a*y.val.val.1.a+
        Quad.lift p*x.val.val.1.b*y.val.val.1.b.bar)
        (x.val.val.1.a*y.val.val.1.b+x.val.val.1.b*y.val.val.1.a.bar) := by
      change x.val.val.1 ⬝ y.val.val.1=_
      calc
        _ = weightedForm p x.val.val.1.a x.val.val.1.b ⬝
            weightedForm p y.val.val.1.a y.val.val.1.b :=
          congr (congrArg M2.mul x.property.1) y.property.1
        _ = _ := weighted_mul _ _ _ _ _
    unfold weightedDescend
    rw [e]
    exact weighted_descend_mul z hzz _ _ _ _
  · intro x
    unfold weightedDescend weightedTrace
    rw [descend_trace]
    have e := x.property.1
    change x.val.val.1=weightedForm p x.val.val.1.a x.val.val.1.b at e
    rw [e]
    rfl

/-- Necessity in the fixed companion basis: XY=-YX forces Y to
    be multiplication by z followed by conjugation. -/
theorem companion_norm_necessary
    (Y : M2 R) (anti : (⟨0,δ,1,0⟩ : M2 R) ⬝ Y =
      ⟨-((Y ⬝ (⟨0,δ,1,0⟩ : M2 R)).a),-((Y ⬝ (⟨0,δ,1,0⟩ : M2 R)).b),
       -((Y ⬝ (⟨0,δ,1,0⟩ : M2 R)).c),-((Y ⬝ (⟨0,δ,1,0⟩ : M2 R)).d)⟩)
    (sq : Y ⬝ Y=diag p p) : ∃ z : E,z.norm=p := by
  have h₁ : Y.b= -(δ*Y.c) := by
    have h := congrArg M2.d anti
    change 1*Y.b+0*Y.d= -(Y.c*δ+Y.d*0) at h
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 h)
  have h₂ : Y.d= -Y.a := by
    have h := congrArg M2.c anti
    change 1*Y.a+0*Y.c= -(Y.c*0+Y.d*1) at h
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 h)
  refine ⟨⟨Y.a,Y.c⟩,?_⟩
  have h := congrArg M2.a sq
  change Y.a*Y.a+Y.b*Y.c=p at h
  change Y.a*Y.a-δ*Y.c*Y.c=p
  rw [h₁] at h
  exact lin_comb (by ring_eq) (lc_add lc_zero 1 h)

/-- Five-value style necessity, without assuming an anticommutator
    identity as input. The splitting element is in its companion basis. -/
theorem companion_trace_norm_necessary (Y : M2 R)
    (tr : M2.trace Y=0)
    (orth : M2.trace ((⟨0,δ,1,0⟩ : M2 R) ⬝ Y)=0)
    (det : determinant Y= -p) : ∃ z : E,z.norm=p := by
  change Y.a+Y.d=0 at tr
  change 0*Y.a+δ*Y.c+(1*Y.b+0*Y.d)=0 at orth
  change Y.a*Y.d-Y.b*Y.c= -p at det
  have h₁ : Y.d= -Y.a := lin_comb (by ring_eq) (lc_add lc_zero 1 tr)
  have h₂ : Y.b= -(δ*Y.c) := lin_comb (by ring_eq) (lc_add lc_zero 1 orth)
  refine ⟨⟨Y.a,Y.c⟩,?_⟩
  rw [h₁,h₂] at det
  change Y.a*Y.a-δ*Y.c*Y.c=p
  exact lin_comb (by ring_eq) (lc_add lc_zero (-1) det)

/-- Scaling by a scalar permits a nonunit norm without inverting it.
    In particular, a unit norm times a square is admissible. -/
theorem scaled_norm (r : R) (z : E) :
    (Quad.lift (δ := δ) r*z).norm=r*r*z.norm := by
  unfold Quad.norm
  simp only [Quad.re_mul,Quad.im_mul,Quad.re_lift,Quad.im_lift]
  ring_eq

theorem weighted_square_scaled_realization (r : R) (z : E) :
    TraceRep (weightedGroup (r*r*z.norm) δ) weightedTrace
      (weightedDescend (Quad.lift r*z)) :=
  weighted_norm_realization _ (scaled_norm r z)

end NormCriterion

section CompatibleNorm
variable {R S : Type} [CommRing R] [CommRing S] {δ p : R} {ε q : S}
  (f : CoeffMap R S) (dc : f.toFun δ=ε) (pc : f.toFun p=q)

/-- Compatible norm witnesses give compatible literal base matrices. -/
theorem weighted_descend_map (z : Quad R δ) (v : WeightedUnits p δ) :
    f.mapMatrix (weightedDescend z v) =
      weightedDescend ((quadMap f dc).toFun z) ((weightedMap f dc pc).toFun v) := by
  unfold weightedDescend
  rw [map_descendMatrix f dc,(quadMap f dc).map_mul]
  rfl

/-- The primitive factor has nonzero residual norm, so a supplied
    uniformizer factorization accounts for all norm divisibility. -/
theorem primitive_norm_residue [DecidableEq S] (F : FieldLaw S)
    (hn : ∀ x : S,x*x≠ε) (w : Quad R δ)
    (hw : (quadMap f dc).toFun w≠0) : f.toFun w.norm≠0 := by
  rw [quadMap_norm f dc]
  exact Quad.norm_ne_zero F hn hw

/-- Lift the unit part with PR #34's Newton correction, then scale.
    The nonunit factor itself is never inverted. -/
theorem scaled_norm_lift (red : SquareZeroReduction R S)
    (hd : red.map.toFun δ=ε) (half r u : R) (z : Quad S ε) (inv : S)
    (hh : half+half=1) (hc : red.map.toFun u=z.norm)
    (hu : z.norm*inv=1) :
    (Quad.lift (δ := δ) r*normLift red hd half u z inv).norm=r*r*u := by
  rw [scaled_norm,normLift_correct red hd hh hc hu]

end CompatibleNorm

section TowerNorm
variable {R : Nat → Type} [∀ n,CommRing (R n)] (L : SquareZeroTower R)
  (δ p : ∀ n,R n)
  (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
  (pc : ∀ n,(L.step n).map.toFun (p (n+1))=p n)

theorem weighted_adic_norm_realization (z : ∀ n,Quad (R n) (δ n))
    (norm : ∀ n,(z n).norm=p n)
    (compat : ∀ n,(quadMap (L.step n).map (dc n)).toFun (z (n+1))=z n) :
    ∃ A : WeightedLimit L δ p dc pc → M2 (CoefficientLimit L.coefficientTower),
      TraceRep (weightedLimitGroup L δ p dc pc)
        (limitTrace L.coefficientTower (weightedLimitTrace_compat L δ p dc pc)) A := by
  let A (v : WeightedLimit L δ p dc pc) : MatrixLimit R L.coefficientTower :=
    ⟨fun n => weightedDescend (z n) (v.val n),fun n => by
      change (L.step n).map.mapMatrix (weightedDescend (z (n+1)) (v.val (n+1)))=_
      rw [weighted_descend_map (L.step n).map (dc n) (pc n),compat n,v.property n]⟩
  refine ⟨_,assemble_trace_rep L.coefficientTower
    (weightedLimitTrace_compat L δ p dc pc) A ?_ ?_ ?_⟩
  · apply Subtype.ext
    funext n
    exact (weighted_norm_realization (z n) (norm n)).one
  · intro a b
    apply Subtype.ext
    funext n
    exact (weighted_norm_realization (z n) (norm n)).mul (a.val n) (b.val n)
  · intro a n
    exact (weighted_norm_realization (z n) (norm n)).trace (a.val n)

end TowerNorm

namespace NonunitControls
theorem mod9_norm_excludes_three :
    ∀ a b : Fin 9, (⟨a,b⟩ : Quad (Fin 9) (2:Fin 9)).norm ≠ 3 := by decide +kernel

theorem mod27_norm_excludes_valuation_one :
    ∀ a b : Fin 27, let n := (⟨a,b⟩ : Quad (Fin 27) (2:Fin 27)).norm
      n.val % 3 = 0 → n.val % 9 = 0 := by decide +kernel

theorem mod27_nonunit_nine :
    (⟨3,0⟩ : Quad (Fin 27) (2:Fin 27)).norm=9 := by decide

theorem mod27_realization :
    TraceRep (weightedGroup (9:Fin 27) 2) weightedTrace
      (weightedDescend (⟨3,0⟩ : Quad (Fin 27) (2:Fin 27))) :=
  weighted_norm_realization _ mod27_nonunit_nine

end NonunitControls
end Oracles.PseudocharRep
