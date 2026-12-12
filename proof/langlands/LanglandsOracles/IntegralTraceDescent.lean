import LanglandsOracles.ModularTraceTower

/-! Nonsplit integral descent: work in quadratic coordinates, lift a
    norm witness rather than importing field descent on a nonfield ring. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm

namespace SquareZeroReduction
variable {R S : Type} [CommRing R] [CommRing S] (f : SquareZeroReduction R S)

theorem root_lift_unique {t d x y : R} {v : S}
    (hx : polynomial t d x=0) (hy : polynomial t d y=0)
    (same : f.map.toFun x=f.map.toFun y)
    (simple : (f.map.toFun x+f.map.toFun x-f.map.toFun t)*v=1) : x=y := by
  have zero : (x-y)*(x+y-t)=0 := by
    unfold polynomial at hx hy
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 hx) (-1) hy)
  have inv : f.map.toFun (x+y-t)*v=1 := by
    rw [f.map.map_sub,f.map.map_add,← same]
    exact simple
  let u := f.inverseLift (x+y-t) v
  have hu : (x+y-t)*u=1 := f.inverseLift_correct inv
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero u zero) (-(x-y)) hu)

end SquareZeroReduction

section QuadMap
variable {R S : Type} [CommRing R] [CommRing S] {δ : R} {ε : S}

def quadMap (f : CoeffMap R S) (hd : f.toFun δ=ε) :
    CoeffMap (Quad R δ) (Quad S ε) where
  toFun z := ⟨f.toFun z.re,f.toFun z.im⟩
  map_zero := by apply Quad.ext' <;> exact f.map_zero
  map_one := by apply Quad.ext'; exact f.map_one; exact f.map_zero
  map_add := by intro a b; apply Quad.ext' <;> exact f.map_add _ _
  map_mul := by
    intro a b
    apply Quad.ext'
    · change f.toFun (a.re*b.re+δ*a.im*b.im)=
        f.toFun a.re*f.toFun b.re+ε*f.toFun a.im*f.toFun b.im
      rw [f.map_add,f.map_mul,f.map_mul,f.map_mul,hd]
    · change f.toFun (a.re*b.im+a.im*b.re)=
        f.toFun a.re*f.toFun b.im+f.toFun a.im*f.toFun b.re
      rw [f.map_add,f.map_mul,f.map_mul]
  map_neg := by intro a; apply Quad.ext' <;> exact f.map_neg _
  map_sub := by intro a b; apply Quad.ext' <;> exact f.map_sub _ _

theorem quadMap_bar (f : CoeffMap R S) (hd : f.toFun δ=ε) (z : Quad R δ) :
    (quadMap f hd).toFun z.bar=((quadMap f hd).toFun z).bar := by
  apply Quad.ext'
  · rfl
  · exact f.map_neg _

theorem quadMap_lift (f : CoeffMap R S) (hd : f.toFun δ=ε) (x : R) :
    (quadMap f hd).toFun (Quad.lift x)=Quad.lift (f.toFun x) := by
  apply Quad.ext'
  · rfl
  · exact f.map_zero

theorem quadMap_norm (f : CoeffMap R S) (hd : f.toFun δ=ε) (z : Quad R δ) :
    f.toFun z.norm=((quadMap f hd).toFun z).norm := by
  unfold Quad.norm
  change f.toFun (z.re*z.re-δ*z.im*z.im)=_
  rw [f.map_sub,f.map_mul,f.map_mul,f.map_mul,hd]
  rfl

def quadSquareZero (f : SquareZeroReduction R S) (hd : f.map.toFun δ=ε) :
    SquareZeroReduction (Quad R δ) (Quad S ε) where
  map := quadMap f.map hd
  lift z := ⟨f.lift z.re,f.lift z.im⟩
  lift_eq z := by apply Quad.ext' <;> exact f.lift_eq _
  square_zero := by
    intro a b ha hb
    have ar : f.map.toFun a.re=0 := congrArg Quad.re ha
    have ai : f.map.toFun a.im=0 := congrArg Quad.im ha
    have br : f.map.toFun b.re=0 := congrArg Quad.re hb
    have bi : f.map.toFun b.im=0 := congrArg Quad.im hb
    have e1 := f.square_zero a.re b.re ar br
    have e2 := f.square_zero a.im b.im ai bi
    have e3 := f.square_zero a.re b.im ar bi
    have e4 := f.square_zero a.im b.re ai br
    apply Quad.ext'
    · change a.re*b.re+δ*a.im*b.im=0
      exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 e1) δ e2)
    · change a.re*b.im+a.im*b.re=0
      exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 e3) 1 e4)

end QuadMap

section IntegralDescent
variable {Γ R : Type} [CommRing R] {G : Grp Γ} {T : Γ → R} {δ : R}
local notation "E" => Quad R δ
local notation "L" => (Quad.lift (δ := δ))
local notation "S" => (fun x => L (T x))
local infixl:70 " ⬝ " => M2.mul

theorem bar_gap_inverse {lam mu kap : E} (hl : lam.bar=mu) (hm : mu.bar=lam)
    (hk : kap*(lam-mu)=1) : kap.bar= -kap := by
  have e := congrArg Quad.bar hk
  rw [Quad.bar_mul,Quad.bar_sub,hl,hm,← Quad.lift_one,Quad.bar_lift,Quad.lift_one] at e
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-kap) e) (-kap.bar) hk)

/-- All the data for descent live in the coefficient ring and its
    quadratic algebra. The diagonal pairing is a unit, and the norm
    witness and its inverse are explicit. -/
structure NonsplitWitness (G : Grp Γ) (T : Γ → R) (δ : R) (g x : Γ) where
  half : R
  half_eq : half+half=1
  split : SplitWitness G (fun v => Quad.lift (δ := δ) (T v)) g x x
  conjugateRoots : split.lam.bar=split.mu
  z : Quad R δ
  zinv : Quad R δ
  norm_eq : z*z.bar=BF G (fun v => Quad.lift (δ := δ) (T v)) g split.lam split.mu split.kap x x
  z_unit : z*zinv=1

namespace NonsplitWitness
variable {g x : Γ} (w : NonsplitWitness G T δ g x)

def matrix (v : Γ) : M2 R :=
  descendMatrix (aF G S g w.split.mu w.split.kap v)
    (w.zinv*BF G S g w.split.lam w.split.mu w.split.kap v x)

/-- Ring-level descent. No field axiom is used once the unit-norm witness
    is supplied. This is the integral counterpart of the finite-field
    Hermitian basis change. -/
theorem trace_rep (h : Trace2 G T) : TraceRep G T w.matrix := by
  let lam := w.split.lam
  let mu := w.split.mu
  let κ := w.split.kap
  let ui := w.split.uinv
  let z := w.z
  let zi := w.zinv
  have hl : lam.bar=mu := w.conjugateRoots
  have hm : mu.bar=lam := by rw [← hl,Quad.bar_bar]
  have hk : κ*(lam-mu)=1 := w.split.gap_inv
  have hc := bar_gap_inverse hl hm hk
  have hw : z*zi=1 := w.z_unit
  have normEq : z*z.bar=BF G S g lam mu κ x x := w.norm_eq
  have hu : BF G S g lam mu κ x x*ui=1 := w.split.pair_inv
  have wb' := congrArg Quad.bar hw
  rw [Quad.bar_mul,← Quad.lift_one,Quad.bar_lift,Quad.lift_one] at wb'
  have wb : zi.bar=z*ui :=
    lin_comb (by ring_eq) (lc_add (lc_add (lc_add lc_zero (z*ui) wb')
      (-ui*zi.bar) normEq) (-zi.bar) hu)
  let A := w.split.matrix
  have hA := w.split.trace_rep (lift_trace (δ := δ) h)
  let P := diag z (1 : E)
  let Q := diag zi (1 : E)
  have hPQ : P ⬝ Q=M2.one := by
    simp only [P,Q,diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 hw)
  have hQP : Q ⬝ P=M2.one := by
    simp only [P,Q,diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 hw)
  let B := inBasis A P Q
  have hB := inBasis_rep hA P Q hPQ hQP
  have form (v : Γ) : B v=hermitianForm (aF G S g mu κ v) (zi*BF G S g lam mu κ v x) := by
    have af := aF_bar h w.split.root_sum w.split.root_prod w.half_eq hk hm hc v
    change (aF G S g mu κ v).bar=S v-aF G S g mu κ v at af
    simp only [B,A,SplitWitness.matrix,inBasis,P,Q,diag,rho,hermitianForm,M2.mul,M2.mk.injEq]
    change _ ∧ _ ∧ _ ∧ _
    -- Identify structure fields explicitly with their local abbreviations.
    dsimp only [lam,mu,κ,ui,z,zi] at *
    simp only [Quad.bar_mul,wb,BF_bar (g := g) h hl hm hc,af]
    refine ⟨?_,?_,?_,?_⟩
    · exact lin_comb (by ring_eq) (lc_add lc_zero (aF G S g w.split.mu w.split.kap v) hw)
    · ring_eq
    · ring_eq
    · ring_eq
  have shape (v : Γ) : B v=hermitianForm (B v).a (B v).b := by rw [form v]; rfl
  have desc := descend_trace_rep hB shape
  have e : (fun v => descendMatrix (B v).a (B v).b)=w.matrix := by
    funext v
    rw [form v]
    rfl
  rw [e] at desc
  exact desc

end NonsplitWitness
end IntegralDescent

section NormLift
variable {R S : Type} [CommRing R] [CommRing S] {δ : R} {ε : S}
variable (f : SquareZeroReduction R S) (hd : f.map.toFun δ=ε)

def normLift (half u : R) (z : Quad S ε) (inv : S) : Quad R δ :=
  let a := (quadSquareZero f hd).lift z
  let n := a.norm
  let c := 1+half*(u-n)*f.inverseLift n inv
  Quad.lift c*a

theorem normLift_reduce {half u : R} {z : Quad S ε} {inv : S}
    (compat : f.map.toFun u=z.norm) :
    (quadMap f.map hd).toFun (normLift f hd half u z inv)=z := by
  let a := (quadSquareZero f hd).lift z
  have ar : (quadMap f.map hd).toFun a=z := (quadSquareZero f hd).lift_eq z
  have nc : f.map.toFun a.norm=z.norm := (quadMap_norm f.map hd a).trans (congrArg Quad.norm ar)
  have zero : f.map.toFun (u-a.norm)=0 := by rw [f.map.map_sub,compat,nc]; ring_eq
  have c : f.map.toFun (1+half*(u-a.norm)*f.inverseLift a.norm inv)=1 := by
    rw [f.map.map_add,f.map.map_one,f.map.map_mul,f.map.map_mul,zero]
    ring_eq
  change (quadMap f.map hd).toFun (Quad.lift (1+half*(u-a.norm)*f.inverseLift a.norm inv)*a)=z
  rw [(quadMap f.map hd).map_mul,quadMap_lift,c,ar,Quad.lift_one]
  exact Semiring.one_mul _

theorem normLift_correct {half u : R} {z : Quad S ε} {inv : S}
    (hh : half+half=1) (compat : f.map.toFun u=z.norm) (unit : z.norm*inv=1) :
    (normLift f hd half u z inv).norm=u := by
  let a := (quadSquareZero f hd).lift z
  let n := a.norm
  let v := f.inverseLift n inv
  let e := u-n
  let c := 1+half*e*v
  have ar : (quadMap f.map hd).toFun a=z := (quadSquareZero f hd).lift_eq z
  have nc : f.map.toFun n=z.norm := (quadMap_norm f.map hd a).trans (congrArg Quad.norm ar)
  have hi : f.map.toFun n*inv=1 := nc ▸ unit
  have nv : n*v=1 := f.inverseLift_correct hi
  have ez : f.map.toFun e=0 := by
    unfold e
    rw [f.map.map_sub,compat,nc]
    ring_eq
  have ee : e*e=0 := f.square_zero e e ez ez
  have normScale : (Quad.lift (δ := δ) c*a).norm=c*c*n := by
    unfold Quad.norm
    simp only [Quad.re_mul,Quad.im_mul,Quad.re_lift,Quad.im_lift]
    unfold n Quad.norm
    ring_eq
  change (Quad.lift c*a).norm=u
  rw [normScale]
  change (1+half*e*v)*(1+half*e*v)*n=u
  have ed : e=u-n := rfl
  exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add (lc_add lc_zero
    ((half+half)*e) nv) e hh) (half*half*v*v*n) ee) 1 ed)

end NormLift

section NonsplitLift
variable {Γ R S : Type} [CommRing R] [CommRing S] {G : Grp Γ}
  {T : Γ → R} {U : Γ → S} {δ : R} {ε : S} {g x : Γ}

namespace NonsplitWitness
variable (f : SquareZeroReduction R S) (hd : f.map.toFun δ=ε)
variable (w : NonsplitWitness G U ε g x)

structure Lifted where
  witness : NonsplitWitness G T δ g x
  halfCompat : f.map.toFun witness.half=w.half
  lamCompat : (quadMap f.map hd).toFun witness.split.lam=w.split.lam
  muCompat : (quadMap f.map hd).toFun witness.split.mu=w.split.mu
  kapCompat : (quadMap f.map hd).toFun witness.split.kap=w.split.kap
  pairCompat : (quadMap f.map hd).toFun witness.split.uinv=w.split.uinv
  zCompat : (quadMap f.map hd).toFun witness.z=w.z
  zinvCompat : (quadMap f.map hd).toFun witness.zinv=w.zinv

/-- The norm normalization lifts, as do the trace roots. The exchange
    of roots by conjugation is forced by uniqueness of the simple lift. -/
def liftWitness (h : Trace2 G T) (compat : ∀ a,f.map.toFun (T a)=U a) :
    Lifted (T := T) f hd w := by
  let q := quadSquareZero f hd
  have hc (a : Γ) : q.map.toFun (Quad.lift (δ := δ) (T a))=Quad.lift (δ := ε) (U a) := by
    change (quadMap f.map hd).toFun (Quad.lift (T a))=Quad.lift (U a)
    rw [quadMap_lift,compat]
  let l := q.liftWitness w.split hc
  let s := l.witness
  have halfBelow : f.map.toFun ((1:R)+1)*w.half=1 := by
    rw [f.map.map_add,f.map.map_one]
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 w.half_eq)
  let half := f.inverseLift ((1:R)+1) w.half
  have halfC : f.map.toFun half=w.half := f.inverseLift_reduce halfBelow
  have halfU : ((1:R)+1)*half=1 := f.inverseLift_correct halfBelow
  have hh : half+half=1 := lin_comb (by ring_eq) (lc_add lc_zero 1 halfU)
  let t := Quad.lift (δ := δ) (T g)
  let d := Quad.lift (δ := δ) (half*(T g*T g-T (G.mul g g)))
  have dh : d=s.lam*s.mu := by
    unfold d
    rw [Quad.lift_mul,Quad.lift_sub,Quad.lift_mul,← s.root_prod]
    have h2 := lift_half (δ := δ) hh
    exact lin_comb (by ring_eq) (lc_add lc_zero (s.lam*s.mu) h2)
  have sr : s.lam+s.mu=t := s.root_sum
  have rl : SquareZeroReduction.polynomial t d s.lam=0 := by
    rw [dh,← sr]
    unfold SquareZeroReduction.polynomial
    ring_eq
  have rm : SquareZeroReduction.polynomial t d s.mu=0 := by
    rw [dh,← sr]
    unfold SquareZeroReduction.polynomial
    ring_eq
  have rb : SquareZeroReduction.polynomial t d s.lam.bar=0 := by
    have e := congrArg Quad.bar rl
    unfold SquareZeroReduction.polynomial at *
    simp only [Quad.bar_sub,Quad.bar_mul,Quad.bar_add] at e
    change (_-t.bar*s.lam.bar+d.bar)=(0:Quad R δ).bar at e
    rw [show t.bar=t from Quad.bar_lift _,show d.bar=d from Quad.bar_lift _,
      show (0:Quad R δ).bar=0 from by rw [← Quad.lift_zero,Quad.bar_lift]] at e
    exact e
  have lc : q.map.toFun s.lam=w.split.lam := l.lamCompat
  have mc : q.map.toFun s.mu=w.split.mu := l.muCompat
  have bc : q.map.toFun s.lam.bar=w.split.mu :=
    (quadMap_bar f.map hd s.lam).trans ((congrArg Quad.bar lc).trans w.conjugateRoots)
  have simple : (q.map.toFun s.mu+q.map.toFun s.mu-q.map.toFun t)*(-w.split.kap)=1 := by
    rw [mc,show q.map.toFun t=Quad.lift (δ := ε) (U g) from hc g,← w.split.root_sum]
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 w.split.gap_inv)
  have exchange : s.mu=s.lam.bar := q.root_lift_unique rm rb (mc.trans bc.symm) simple
  have hl : s.lam.bar=s.mu := exchange.symm
  have hm : s.mu.bar=s.lam := by rw [← hl,Quad.bar_bar]
  have hk := bar_gap_inverse hl hm s.gap_inv
  let b := BF G (fun a => Quad.lift (δ := δ) (T a)) g s.lam s.mu s.kap x x
  have fixed : b.bar=b := BF_bar h hl hm hk x x
  have bl : b=Quad.lift b.re := bar_fixed_lift hh fixed
  have bC : q.map.toFun b=BF G (fun a => Quad.lift (δ := ε) (U a)) g
      w.split.lam w.split.mu w.split.kap x x := by
    unfold b
    rw [q.map.map_BF,lc,mc,show q.map.toFun s.kap=w.split.kap from l.kapCompat,
      show (fun a => q.map.toFun (Quad.lift (δ := δ) (T a)))=(fun a => Quad.lift (δ := ε) (U a)) from funext hc]
  have normC : f.map.toFun b.re=w.z.norm := by
    have eq := bC.trans w.norm_eq.symm
    rw [Quad.mul_bar] at eq
    exact congrArg Quad.re eq
  have normUnit : w.z.norm*w.split.uinv.re=1 := by
    have e := w.split.pair_inv
    rw [← w.norm_eq,Quad.mul_bar] at e
    have ee := congrArg Quad.re e
    simp only [Quad.re_mul,Quad.re_lift,Quad.im_lift,Quad.re_one] at ee
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 ee)
  let z := normLift f hd half b.re w.z w.split.uinv.re
  have zc : q.map.toFun z=w.z := normLift_reduce f hd normC
  have norm : z*z.bar=b := (Quad.mul_bar z).trans
    ((congrArg Quad.lift (normLift_correct f hd hh normC normUnit)).trans bl.symm)
  have zu : q.map.toFun z*w.zinv=1 := by rw [zc]; exact w.z_unit
  let zi := q.inverseLift z w.zinv
  exact ⟨⟨half,hh,s,hl,z,zi,norm,q.inverseLift_correct zu⟩,halfC,lc,mc,l.kapCompat,
    l.invCompat,zc,q.inverseLift_reduce zu⟩

end NonsplitWitness
end NonsplitLift

section DescentCompat
variable {Γ R S : Type} [CommRing R] [CommRing S] {G : Grp Γ}
  {T : Γ → R} {U : Γ → S} {δ : R} {ε : S} {g x : Γ}

theorem map_descendMatrix (f : CoeffMap R S) (hd : f.toFun δ=ε) (a b : Quad R δ) :
    f.mapMatrix (descendMatrix a b)=
    descendMatrix ((quadMap f hd).toFun a) ((quadMap f hd).toFun b) := by
  unfold CoeffMap.mapMatrix descendMatrix
  simp only [f.map_add,f.map_mul,f.map_sub,hd]
  rfl

namespace NonsplitWitness
variable {f : SquareZeroReduction R S} {hd : f.map.toFun δ=ε}
  {w : NonsplitWitness G U ε g x}

theorem Lifted.matrix_compat (l : Lifted (T := T) f hd w)
    (compat : ∀ a,f.map.toFun (T a)=U a) (v : Γ) :
    f.map.mapMatrix (l.witness.matrix v)=w.matrix v := by
  let q := quadMap f.map hd
  have hc (a : Γ) : q.toFun (Quad.lift (δ := δ) (T a))=Quad.lift (δ := ε) (U a) := by
    change (quadMap f.map hd).toFun (Quad.lift (T a))=Quad.lift (U a)
    rw [quadMap_lift,compat]
  have tr : (fun a => q.toFun (Quad.lift (δ := δ) (T a)))=fun a => Quad.lift (δ := ε) (U a) :=
    funext hc
  unfold matrix
  rw [map_descendMatrix]
  change descendMatrix (q.toFun (aF _ _ _ _ _ _)) (q.toFun (_*_))=_
  rw [q.map_aF,q.map_mul,q.map_BF,tr,
      show q.toFun l.witness.split.lam=w.split.lam from l.lamCompat,
      show q.toFun l.witness.split.mu=w.split.mu from l.muCompat,
      show q.toFun l.witness.split.kap=w.split.kap from l.kapCompat,
      show q.toFun l.witness.zinv=w.zinv from l.zinvCompat]

theorem row_constant (w : NonsplitWitness G T δ g x) (h : Trace2 G T) {a b : Γ}
    (e : RowEq G T a b) : w.matrix a=w.matrix b := by
  have el : RowEq G (fun v => Quad.lift (δ := δ) (T v)) a b := fun v => congrArg Quad.lift (e v)
  have hE := lift_trace (δ := δ) h
  have ae : aF G (fun v => Quad.lift (δ := δ) (T v)) g w.split.mu w.split.kap a=
      aF G (fun v => Quad.lift (δ := δ) (T v)) g w.split.mu w.split.kap b := by
    rw [CoeffMap.aF_polynomial,CoeffMap.aF_polynomial,row_trace (row_left hE.central el g),row_trace el]
  have be := pairing_row_congr hE.central g w.split.lam w.split.mu w.split.kap el
    (row_self (G := G) (T := fun v => Quad.lift (δ := δ) (T v)) x)
  unfold matrix
  rw [ae,be]

end NonsplitWitness
end DescentCompat

section NonsplitTower
variable {Γ : Type} {G : Grp Γ} {R : Nat → Type} [∀ n,CommRing (R n)]
  (L : SquareZeroTower R)
  (T : ∀ n,Γ → R n) (δ : ∀ n,R n) (g x : Γ)
  (compat : ∀ n a,(L.step n).map.toFun (T (n+1) a)=T n a)
  (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
  (laws : ∀ n,Trace2 G (T n))

namespace SquareZeroTower

/-- The quadratic algebra parameter is compatible across reductions.
    For an unramified quadratic extension one may use a fixed integral
    lift of the residual nonsquare. -/
def nonsplitWitnesses (w₀ : NonsplitWitness G (T 0) (δ 0) g x) :
    ∀ n,NonsplitWitness G (T n) (δ n) g x
  | 0 => w₀
  | n+1 => ((nonsplitWitnesses w₀ n).liftWitness (L.step n) (dc n)
      (laws (n+1)) (compat n)).witness

def nonsplitRealization (w₀ : NonsplitWitness G (T 0) (δ 0) g x) (a : Γ) :
    MatrixLimit R L.coefficientTower :=
  ⟨fun n => (L.nonsplitWitnesses T δ g x compat dc laws w₀ n).matrix a,fun n =>
    ((L.nonsplitWitnesses T δ g x compat dc laws w₀ n).liftWitness (L.step n) (dc n)
      (laws (n+1)) (compat n)).matrix_compat (compat n) a⟩

include compat dc laws in
theorem nonsplit_tower_realization (w₀ : NonsplitWitness G (T 0) (δ 0) g x) :
    ∃ A : Γ → MatrixLimit R L.coefficientTower,
      A G.one=matrixLimitOne R L.coefficientTower ∧
      (∀ a b,A (G.mul a b)=matrixLimitMul R L.coefficientTower (A a) (A b)) ∧
      (∀ a n,M2.trace ((A a).val n)=T n a) ∧
      (∀ a,matrixLimitMul R L.coefficientTower (A a) (A (G.inv a))=matrixLimitOne R L.coefficientTower ∧
        matrixLimitMul R L.coefficientTower (A (G.inv a)) (A a)=matrixLimitOne R L.coefficientTower) := by
  let A := L.nonsplitRealization T δ g x compat dc laws w₀
  have rep (n : Nat) := (L.nonsplitWitnesses T δ g x compat dc laws w₀ n).trace_rep (laws n)
  have one : A G.one=matrixLimitOne R L.coefficientTower := by
    apply Subtype.ext
    funext n
    exact (rep n).one
  have mul (a b : Γ) : A (G.mul a b)=matrixLimitMul R L.coefficientTower (A a) (A b) := by
    apply Subtype.ext
    funext n
    exact (rep n).mul a b
  refine ⟨A,one,mul,fun a n => (rep n).trace a,?_⟩
  intro a
  constructor
  · rw [← mul,G.mul_inv,one]
  · rw [← mul,G.inv_mul,one]

include compat dc laws in
theorem nonsplit_tower_continuous {I : Type} (B : FiniteQuotientBasis G I)
    (hc : B.Compact) (ht : ∀ n,B.Continuous (T n))
    (w₀ : NonsplitWitness G (T 0) (δ 0) g x) :
    ∃ A : Γ → MatrixLimit R L.coefficientTower,
      A G.one=matrixLimitOne R L.coefficientTower ∧
      (∀ a b,A (G.mul a b)=matrixLimitMul R L.coefficientTower (A a) (A b)) ∧
      (∀ a n,M2.trace ((A a).val n)=T n a) ∧ (∀ n,B.Continuous (fun a => (A a).val n)) := by
  let A := L.nonsplitRealization T δ g x compat dc laws w₀
  have rep (n : Nat) := (L.nonsplitWitnesses T δ g x compat dc laws w₀ n).trace_rep (laws n)
  refine ⟨A,?_,?_,fun a n => (rep n).trace a,?_⟩
  · apply Subtype.ext
    funext n
    exact (rep n).one
  · intro a b
    apply Subtype.ext
    funext n
    exact (rep n).mul a b
  · intro n
    obtain ⟨i,hi⟩ := B.continuous_uniform_level hc (ht n)
    intro a
    refine ⟨i,?_⟩
    intro b eq
    have row : RowEq G (T n) b a := by
      intro z
      apply hi
      rw [(B.proj i).map_mul,(B.proj i).map_mul,eq]
    exact (L.nonsplitWitnesses T δ g x compat dc laws w₀ n).row_constant (laws n) row

end SquareZeroTower
end NonsplitTower

section ResidualWitness
variable {Γ K : Type} [CommRing K] [DecidableEq K] {G : Grp Γ} {T : Γ → K} {δ : K}
local notation "E" => Quad K δ
local notation "S" => (fun v => Quad.lift (δ := δ) (T v))

/-- Finite-field nonsplit residue data provide a norm-normalized witness
    at some actual group anchor. No norm or inverse choices at higher
    levels are required by the tower. -/
theorem nonsplit_residual_witness (F : FieldLaw K) (C : FiniteCarrier K)
    (hn : ∀ v : K,v*v≠δ) (h : Trace2 G T) {half : K} (hh : half+half=1)
    {g : Γ} {lam mu kap : E}
    (hs : lam+mu=S g) (hp : lam*mu+lam*mu=S g*S g-S (G.mul g g))
    (hk : kap*(lam-mu)=1) (hl : lam.bar=mu)
    {x y : Γ} (hne : BF G S g lam mu kap x y≠0) :
    Nonempty (NonsplitWitness G T δ g x) := by
  let FE := Quad.fieldLaw F hn
  have hm : mu.bar=lam := by rw [← hl,Quad.bar_bar]
  have hc := bar_gap_inverse hl hm hk
  let u := BF G S g lam mu kap x x
  have un : u≠0 := nonzero_diag_pair h FE hs hp hh hk hl hm hc hne
  have ub : u.bar=u := BF_bar h hl hm hc x x
  have ul := bar_fixed_lift hh ub
  have nd : δ≠0 := by
    intro e
    exact hn 0 (lin_comb (by ring_eq) (lc_add lc_zero (-1) e))
  obtain ⟨z,hz⟩ := finite_norm_surjective F C nd u.re
  have norm : z*z.bar=u := (Quad.mul_bar z).trans ((congrArg Quad.lift hz).trans ul.symm)
  have nz : z≠0 := by
    intro e
    rw [e,Semiring.zero_mul] at norm
    exact un norm.symm
  obtain ⟨zi,hzi⟩ := FE.inv z nz
  obtain ⟨ui,hui⟩ := FE.inv u un
  exact ⟨⟨half,hh,⟨Quad.lift half,lam,mu,kap,ui,lift_half hh,hs,hp,hk,hui⟩,hl,z,zi,norm,hzi⟩⟩

end ResidualWitness

end Oracles.PseudocharRep
