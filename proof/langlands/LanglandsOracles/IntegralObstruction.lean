import LanglandsOracles.IntegralReducible

/-! The unit-pairing hypothesis cannot be replaced by residual
    reducibility. A weighted quadratic algebra has base-valued trace
    pseudocharacters but need not admit a base-ring realization. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm
local infixl:70 " ⬝ " => M2.mul

section WeightedAlgebra
variable {R : Type} [CommRing R] {δ : R}

def weightedForm (p : R) (a b : Quad R δ) : M2 (Quad R δ) :=
  ⟨a,b,Quad.lift p*b.bar,a.bar⟩

def WeightedShape (p : R) (M : M2 (Quad R δ)) : Prop :=
  M=weightedForm p M.a M.b

theorem weighted_one (p : R) : WeightedShape (δ := δ) p M2.one := by
  unfold WeightedShape weightedForm
  simp only [M2.one,M2.mk.injEq]
  refine ⟨True.intro,True.intro,?_,?_⟩
  · rw [← Quad.lift_zero,Quad.bar_lift,Quad.lift_zero,Semiring.mul_zero]
  · rw [← Quad.lift_one,Quad.bar_lift,Quad.lift_one]

theorem weighted_mul (p : R) (a b c d : Quad R δ) :
    weightedForm p a b ⬝ weightedForm p c d =
      weightedForm p (a*c+Quad.lift p*b*d.bar) (a*d+b*c.bar) := by
  simp only [weightedForm,M2.mul,M2.mk.injEq,Quad.bar_add,Quad.bar_mul,
    Quad.bar_bar,Quad.bar_lift]
  refine ⟨?_,?_,?_,?_⟩ <;> first | exact True.intro | ring_eq

theorem weighted_closed (p : R) {A B : M2 (Quad R δ)}
    (ha : WeightedShape p A) (hb : WeightedShape p B) : WeightedShape p (A ⬝ B) := by
  unfold WeightedShape at *
  rw [ha,hb,weighted_mul]
  rfl

def WeightedUnits (p : R) (δ : R) :=
  {a : GL2 (Quad R δ) // WeightedShape p a.val.1 ∧ WeightedShape p a.val.2}

def weightedGroup (p : R) (δ : R) : Grp (WeightedUnits p δ) where
  mul a b := ⟨(grpGL2 csrOfRing).mul a.val b.val,
    weighted_closed p a.property.1 b.property.1,weighted_closed p b.property.2 a.property.2⟩
  one := ⟨(grpGL2 csrOfRing).one,weighted_one p,weighted_one p⟩
  inv a := ⟨(grpGL2 csrOfRing).inv a.val,a.property.2,a.property.1⟩
  mul_assoc a b c := Subtype.ext ((grpGL2 csrOfRing).mul_assoc a.val b.val c.val)
  one_mul a := Subtype.ext ((grpGL2 csrOfRing).one_mul a.val)
  mul_one a := Subtype.ext ((grpGL2 csrOfRing).mul_one a.val)
  inv_mul a := Subtype.ext ((grpGL2 csrOfRing).inv_mul a.val)

def weightedTrace {p δ : R} (a : WeightedUnits p δ) : R :=
  (M2.trace a.val.val.1).re

theorem weighted_trace_base {p δ : R} (a : WeightedUnits p δ) :
    M2.trace a.val.val.1=Quad.lift (weightedTrace a) := by
  unfold weightedTrace
  have e := a.property.1
  unfold WeightedShape at e
  rw [e]
  apply Quad.ext'
  · rfl
  · simp only [weightedForm,M2.trace,Quad.im_add,Quad.im_bar,Quad.im_lift]
    ring_eq

theorem weighted_trace2 (p δ : R) : Trace2 (weightedGroup p δ) weightedTrace := by
  refine ⟨?_,?_,?_⟩
  · change ((1:Quad R δ)+(1:Quad R δ)).re=1+1
    rfl
  · intro x y
    exact congrArg Quad.re (M2.trace_mul_comm csrOfRing x.val.val.1 y.val.val.1)
  · intro x y z
    have e := M2.procesi csrOfRing x.val.val.1 y.val.val.1 z.val.val.1
    change M2.trace x.val.val.1 * M2.trace y.val.val.1 * M2.trace z.val.val.1 +
      M2.trace (((weightedGroup p δ).mul ((weightedGroup p δ).mul x y) z).val.val.1) +
      M2.trace (((weightedGroup p δ).mul ((weightedGroup p δ).mul x z) y).val.val.1) =
      M2.trace (((weightedGroup p δ).mul x y).val.val.1)*M2.trace z.val.val.1 +
      M2.trace (((weightedGroup p δ).mul x z).val.val.1)*M2.trace y.val.val.1 +
      M2.trace (((weightedGroup p δ).mul y z).val.val.1)*M2.trace x.val.val.1 at e
    rw [weighted_trace_base x,weighted_trace_base y,weighted_trace_base z,
      weighted_trace_base,weighted_trace_base,weighted_trace_base,weighted_trace_base,weighted_trace_base] at e
    simp only [← Quad.lift_mul,← Quad.lift_add] at e
    exact congrArg Quad.re e

end WeightedAlgebra

namespace Obstruction

abbrev R9 := Fin 9
abbrev E9 := Quad R9 (2:R9)
abbrev Source := WeightedUnits (3:R9) (2:R9)
def G : Grp Source := weightedGroup 3 2
def T : Source → R9 := weightedTrace
def theta : E9 := ⟨0,1⟩

def i : Source :=
  ⟨⟨(weightedForm 3 theta 0,weightedForm 3 (⟨0,5⟩:E9) 0),by decide,by decide⟩,
    rfl,rfl⟩

def jOne : Source :=
  ⟨⟨(weightedForm 3 (1:E9) 1,weightedForm 3 (4:E9) 5),by decide,by decide⟩,
    rfl,rfl⟩

theorem trace_values :
    T i=0 ∧ T (G.mul i i)=4 ∧
    T jOne=2 ∧ T (G.mul jOne jOne)=8 ∧ T (G.mul i jOne)=0 := by decide

def reduction : SquareZeroReduction R9 (Fin 3) :=
  finSquareZero 3 9 (by decide) (by decide)

def minusIdentity (A : M2 R9) : M2 R9 := ⟨A.a-1,A.b,A.c,A.d-1⟩

/-- Exact mod-3 anisotropy control. With the nonsplit element's trace
    and determinant, a traceless orthogonal square-zero matrix vanishes. -/
theorem anisotropic_control :
    ∀ a b c d e f g h : Fin 3,
      let X : M2 (Fin 3) := ⟨a,b,c,d⟩
      let Y : M2 (Fin 3) := ⟨e,f,g,h⟩
      M2.trace X=0 → determinant X=1 → M2.trace Y=0 →
      M2.trace (X ⬝ Y)=0 → determinant Y=0 →
      e=0 ∧ f=0 ∧ g=0 ∧ h=0 := by decide +kernel

theorem matrix_ch_zero_trace {K : Type} [CommRing K] (A : M2 K)
    (h : M2.trace A=0) :
    A ⬝ A=diag (-determinant A) (-determinant A) := by
  unfold M2.trace at h
  simp only [M2.mul,diag,M2.mk.injEq,determinant]
  exact ⟨lin_comb (by ring_eq) (lc_add lc_zero A.a h),
    lin_comb (by ring_eq) (lc_add lc_zero A.b h),
    lin_comb (by ring_eq) (lc_add lc_zero A.c h),
    lin_comb (by ring_eq) (lc_add lc_zero A.d h)⟩

/-- Only five values of the trace are needed to rule out a base-ring
    representation. Thus the obstruction is independent of a search
    for all homomorphisms on this group. -/
theorem five_values_obstruction {Γ : Type} {G : Grp Γ} {T : Γ → R9}
    (i jOne : Γ)
    (values : T i=0 ∧ T (G.mul i i)=4 ∧ T jOne=2 ∧
      T (G.mul jOne jOne)=8 ∧ T (G.mul i jOne)=0) :
    ¬∃ A : Γ → M2 R9,TraceRep G T A := by
  intro ex
  obtain ⟨A,hA⟩ := ex
  obtain ⟨ti,tii,tj,tjj,tij⟩ := values
  let X := A i
  let Y := minusIdentity (A jOne)
  have trX : M2.trace X=0 := (hA.trace i).trans ti
  have detX : determinant X=7 := by
    change determinant (A i)=7
    rw [determinant_rep hA (show (5:R9)+5=1 by decide),detOf,ti,tii]
    decide
  have trJ : M2.trace (A jOne)=2 := (hA.trace jOne).trans tj
  have detJ : determinant (A jOne)=7 := by
    rw [determinant_rep hA (show (5:R9)+5=1 by decide),detOf,tj,tjj]
    decide
  have trY : M2.trace Y=0 := by
    change ((A jOne).a-1)+((A jOne).d-1)=0
    have tj' : (A jOne).a+(A jOne).d=(1:R9)+1 := trJ.trans (by decide)
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 tj')
  have detY : determinant Y=6 := by
    change ((A jOne).a-1)*((A jOne).d-1)-(A jOne).b*(A jOne).c=6
    have tj' : (A jOne).a+(A jOne).d=(2:R9) := trJ
    have dj' : (A jOne).a*(A jOne).d-(A jOne).b*(A jOne).c=7 := detJ
    have e : (7:R9)-2+1=6 := by decide
    exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add lc_zero 1 dj') (-1) tj') 1 e)
  have trXY : M2.trace (X ⬝ Y)=0 := by
    have traceXJ : M2.trace (A i ⬝ A jOne)=0 := by rw [← hA.mul,hA.trace,tij]
    change (A i).a*((A jOne).a-1)+(A i).b*(A jOne).c+
      ((A i).c*(A jOne).b+(A i).d*((A jOne).d-1))=0
    have xt : (A i).a+(A i).d=0 := trX
    have xjt : (A i).a*(A jOne).a+(A i).b*(A jOne).c+
      ((A i).c*(A jOne).b+(A i).d*(A jOne).d)=0 := traceXJ
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 xjt) (-1) xt)
  let x := reduction.map.mapMatrix X
  let y := reduction.map.mapMatrix Y
  have tx : M2.trace x=0 := by rw [← reduction.map.mapMatrix_trace,trX,reduction.map.map_zero]
  have dx : determinant x=1 := by rw [← reduction.map.map_det,detX]; decide
  have ty : M2.trace y=0 := by rw [← reduction.map.mapMatrix_trace,trY,reduction.map.map_zero]
  have txy : M2.trace (x ⬝ y)=0 := by rw [← reduction.map.mapMatrix_mul,← reduction.map.mapMatrix_trace,trXY,reduction.map.map_zero]
  have dy : determinant y=0 := by rw [← reduction.map.map_det,detY]; decide
  obtain ⟨ya,yb,yc,yd⟩ := anisotropic_control x.a x.b x.c x.d y.a y.b y.c y.d tx dx ty txy dy
  have za : reduction.map.toFun Y.a=0 := ya
  have zb : reduction.map.toFun Y.b=0 := yb
  have zc : reduction.map.toFun Y.c=0 := yc
  have zd : reduction.map.toFun Y.d=0 := yd
  have yy := matrix_ch_zero_trace Y trY
  have aa : (Y ⬝ Y).a=0 := by
    change Y.a*Y.a+Y.b*Y.c=0
    rw [reduction.square_zero _ _ za za,reduction.square_zero _ _ zb zc]
    ring_eq
  have ab : (Y ⬝ Y).a=3 := by rw [yy,detY]; decide
  exact (by decide : (0:R9)≠3) (aa.symm.trans ab)

theorem no_integral_realization : ¬∃ A : Source → M2 R9,TraceRep G T A :=
  five_values_obstruction i jOne trace_values

theorem pseudocharacter_without_realization : Trace2 G T ∧ ¬∃ A : Source → M2 R9,TraceRep G T A :=
  ⟨weighted_trace2 3 2,no_integral_realization⟩

/-- The trace has two actual residual characters over F9, not just
    a numerical suggestion of reducibility. The weighted lower-left
    entry disappears modulo 3. -/
def residualMatrix (a : Source) : M2 (Quad (Fin 3) (2:Fin 3)) :=
  (quadMap reduction.map (show reduction.map.toFun (2:R9)=2 by decide)).mapMatrix a.val.val.1

theorem residual_mul (a b : Source) :
    residualMatrix (G.mul a b)=residualMatrix a ⬝ residualMatrix b :=
  (quadMap reduction.map (show reduction.map.toFun (2:R9)=2 by decide)).mapMatrix_mul _ _

theorem residual_lower_zero (a : Source) : (residualMatrix a).c=0 := by
  have e := congrArg M2.c a.property.1
  change a.val.val.1.c=Quad.lift (3:R9)*a.val.val.1.b.bar at e
  change (quadMap reduction.map (show reduction.map.toFun (2:R9)=2 by decide)).toFun a.val.val.1.c=0
  rw [e,(quadMap _ _).map_mul,quadMap_lift,show reduction.map.toFun (3:R9)=0 by decide,
    Quad.lift_zero,Semiring.zero_mul]

theorem residual_two_characters :
    ∃ a d : Source → Quad (Fin 3) (2:Fin 3), Character G a ∧ Character G d ∧
      ∀ v,Quad.lift (reduction.map.toFun (T v))=a v+d v := by
  let a := fun v => (residualMatrix v).a
  let d := fun v => (residualMatrix v).d
  have ca : Character G a := by
    refine ⟨rfl,?_⟩
    intro x y
    have e := congrArg M2.a (residual_mul x y)
    change a (G.mul x y)=a x*a y+(residualMatrix x).b*(residualMatrix y).c at e
    rw [residual_lower_zero y,Semiring.mul_zero,Semiring.add_zero] at e
    exact e
  have cd : Character G d := by
    refine ⟨rfl,?_⟩
    intro x y
    have e := congrArg M2.d (residual_mul x y)
    change d (G.mul x y)=(residualMatrix x).c*(residualMatrix y).b+d x*d y at e
    rw [residual_lower_zero x,Semiring.zero_mul,zero_add'] at e
    exact e
  refine ⟨a,d,ca,cd,?_⟩
  intro v
  have e := congrArg (quadMap reduction.map (show reduction.map.toFun (2:R9)=2 by decide)).toFun
    (weighted_trace_base v)
  rw [quadMap_lift,(quadMap _ _).mapMatrix_trace] at e
  exact e.symm

end Obstruction
section WeightedMap
variable {R S : Type} [CommRing R] [CommRing S] {δ p : R} {ε q : S}
  (f : CoeffMap R S) (dc : f.toFun δ=ε) (pc : f.toFun p=q)

include pc in
theorem map_weightedForm (a b : Quad R δ) :
    (quadMap f dc).mapMatrix (weightedForm p a b)=
      weightedForm q ((quadMap f dc).toFun a) ((quadMap f dc).toFun b) := by
  unfold CoeffMap.mapMatrix weightedForm
  rw [(quadMap f dc).map_mul,quadMap_lift,pc,quadMap_bar,quadMap_bar]

include pc in
theorem map_weightedShape {M : M2 (Quad R δ)} (h : WeightedShape p M) :
    WeightedShape q ((quadMap f dc).mapMatrix M) := by
  unfold WeightedShape at *
  rw [h,map_weightedForm f dc pc]
  rfl

def weightedMap : Hom (weightedGroup p δ) (weightedGroup q ε) where
  toFun a :=
    let Q := quadMap f dc
    ⟨⟨(Q.mapMatrix a.val.val.1,Q.mapMatrix a.val.val.2),
      by rw [← Q.mapMatrix_mul,a.val.property.1,Q.mapMatrix_one],
      by rw [← Q.mapMatrix_mul,a.val.property.2,Q.mapMatrix_one]⟩,
      map_weightedShape f dc pc a.property.1,map_weightedShape f dc pc a.property.2⟩
  map_one := by
    apply Subtype.ext
    apply Subtype.ext
    apply Prod.ext <;> exact (quadMap f dc).mapMatrix_one
  map_mul a b := by
    apply Subtype.ext
    apply Subtype.ext
    apply Prod.ext <;> exact (quadMap f dc).mapMatrix_mul _ _

theorem weightedMap_trace (a : WeightedUnits p δ) :
    weightedTrace ((weightedMap f dc pc).toFun a)=f.toFun (weightedTrace a) := by
  change (M2.trace ((quadMap f dc).mapMatrix a.val.val.1)).re=_
  rw [← (quadMap f dc).mapMatrix_trace]
  rfl

end WeightedMap

section WeightedLimit
variable {R : Nat → Type} [∀ n,CommRing (R n)] (L : SquareZeroTower R)
  (δ p : ∀ n,R n)
  (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
  (pc : ∀ n,(L.step n).map.toFun (p (n+1))=p n)

def WeightedLimit :=
  {a : ∀ n,WeightedUnits (p n) (δ n) //
    ∀ n,(weightedMap (L.step n).map (dc n) (pc n)).toFun (a (n+1))=a n}

def weightedLimitGroup : Grp (WeightedLimit L δ p dc pc) where
  one := ⟨fun n => (weightedGroup (p n) (δ n)).one,
    fun n => (weightedMap (L.step n).map (dc n) (pc n)).map_one⟩
  mul a b := ⟨fun n => (weightedGroup (p n) (δ n)).mul (a.val n) (b.val n),fun n => by
    rw [(weightedMap (L.step n).map (dc n) (pc n)).map_mul,a.property n,b.property n]⟩
  inv a := ⟨fun n => (weightedGroup (p n) (δ n)).inv (a.val n),fun n => by
    -- Apply the homomorphism to the actual inverse equation.
    apply (weightedGroup (p n) (δ n)).inv_unique
    rw [← a.property n,← (weightedMap (L.step n).map (dc n) (pc n)).map_mul,
      (weightedGroup (p (n+1)) (δ (n+1))).inv_mul,
      (weightedMap (L.step n).map (dc n) (pc n)).map_one]⟩
  one_mul a := by apply Subtype.ext; funext n; exact (weightedGroup (p n) (δ n)).one_mul (a.val n)
  mul_one a := by apply Subtype.ext; funext n; exact (weightedGroup (p n) (δ n)).mul_one (a.val n)
  inv_mul a := by apply Subtype.ext; funext n; exact (weightedGroup (p n) (δ n)).inv_mul (a.val n)
  mul_assoc a b c := by apply Subtype.ext; funext n
                        exact (weightedGroup (p n) (δ n)).mul_assoc (a.val n) (b.val n) (c.val n)

def weightedLimitTrace (n : Nat) (a : WeightedLimit L δ p dc pc) : R n :=
  weightedTrace (a.val n)

theorem weightedLimitTrace_law (n : Nat) :
    Trace2 (weightedLimitGroup L δ p dc pc) (weightedLimitTrace L δ p dc pc n) := by
  have h := weighted_trace2 (p n) (δ n)
  exact ⟨h.one,fun a b => h.central (a.val n) (b.val n),
    fun a b c => h.procesi (a.val n) (b.val n) (c.val n)⟩

theorem weightedLimitTrace_compat (n : Nat) (a : WeightedLimit L δ p dc pc) :
    (L.step n).map.toFun (weightedLimitTrace L δ p dc pc (n+1) a)=weightedLimitTrace L δ p dc pc n a := by
  exact (weightedMap_trace (L.step n).map (dc n) (pc n) (a.val (n+1))).symm.trans
    (congrArg weightedTrace (a.property n))

end WeightedLimit

section WeightedAnchors
variable {K : Type} [CommRing K]
local notation "two" => ((1:K)+1)
local notation "three" => ((1:K)+1+1)
local notation "E" => Quad K two

theorem weighted_unit_form : weightedForm three (1:E) 0=M2.one :=
  (weighted_one (δ := two) three).symm

def weightedI (half : K) (hh : half+half=1) : WeightedUnits three two := by
  let a : E := ⟨0,1⟩
  let b : E := ⟨0,half⟩
  have e : a*b=1 := by
    apply Quad.ext'
    · change 0*0+two*1*half=1
      exact lin_comb (by ring_eq) (lc_add lc_zero 1 hh)
    · change 0*half+1*0=0
      ring_eq
  have mul1 : weightedForm three a 0 ⬝ weightedForm three b 0=M2.one := by
    rw [weighted_mul,e]
    simp only [Semiring.mul_zero,Semiring.zero_mul,Semiring.add_zero]
    exact weighted_unit_form
  have mul2 : weightedForm three b 0 ⬝ weightedForm three a 0=M2.one := by
    rw [weighted_mul,CommSemiring.mul_comm b a,e]
    simp only [Semiring.mul_zero,Semiring.zero_mul,Semiring.add_zero]
    exact weighted_unit_form
  exact ⟨⟨(weightedForm three a 0,weightedForm three b 0),mul1,mul2⟩,rfl,rfl⟩

def weightedJOne (half : K) (hh : half+half=1) : WeightedUnits three two := by
  let a : E := Quad.lift (-half)
  let b : E := Quad.lift half
  have e : a+Quad.lift three*b=1 := by
    rw [← Quad.lift_mul,← Quad.lift_add,← Quad.lift_one]
    apply congrArg Quad.lift
    exact lin_comb (by ring_eq) (lc_add lc_zero 1 hh)
  have z : b+a=0 := by rw [← Quad.lift_add,← Quad.lift_zero]; apply congrArg Quad.lift; ring_eq
  have mul1 : weightedForm three (1:E) 1 ⬝ weightedForm three a b=M2.one := by
    rw [weighted_mul,show b.bar=b from Quad.bar_lift _,show a.bar=a from Quad.bar_lift _]
    simp only [Semiring.one_mul,Semiring.mul_one,e,z]
    exact weighted_unit_form
  have mul2 : weightedForm three a b ⬝ weightedForm three (1:E) 1=M2.one := by
    rw [weighted_mul,show (1:E).bar=1 from Quad.bar_lift _]
    simp only [Semiring.mul_one]
    rw [e,Semiring.add_comm a b,z]
    exact weighted_unit_form
  exact ⟨⟨(weightedForm three (1:E) 1,weightedForm three a b),mul1,mul2⟩,rfl,rfl⟩

end WeightedAnchors

section HalfSequence
variable {R : Nat → Type} [∀ n,CommRing (R n)] (L : SquareZeroTower R)

structure HalfUnit (K : Type) [CommRing K] where
  val : K
  eq : val+val=1

def halfSequence (h₀ : HalfUnit (R 0)) : ∀ n,HalfUnit (R n)
  | 0 => h₀
  | n+1 =>
    let old := halfSequence h₀ n
    have e : (L.step n).map.toFun ((1:R (n+1))+1)*old.val=1 := by
      rw [(L.step n).map.map_add,(L.step n).map.map_one]
      exact lin_comb (by ring_eq) (lc_add lc_zero 1 old.eq)
    let h := (L.step n).inverseLift ((1:R (n+1))+1) old.val
    have hh : ((1:R (n+1))+1)*h=1 := (L.step n).inverseLift_correct e
    ⟨h,lin_comb (by ring_eq) (lc_add lc_zero 1 hh)⟩

theorem halfSequence_compat (h₀ : HalfUnit (R 0)) (n : Nat) :
    (L.step n).map.toFun (halfSequence L h₀ (n+1)).val=(halfSequence L h₀ n).val := by
  change (L.step n).map.toFun ((L.step n).inverseLift _ _)=_
  apply (L.step n).inverseLift_reduce
  rw [(L.step n).map.map_add,(L.step n).map.map_one]
  exact lin_comb (by ring_eq) (lc_add lc_zero 1 (halfSequence L h₀ n).eq)

end HalfSequence

section AdicObstruction
variable {R : Nat → Type} [∀ n,CommRing (R n)] (L : SquareZeroTower R)

def twos (n : Nat) : R n := 1+1
def threes (n : Nat) : R n := 1+1+1

theorem twos_compat (n : Nat) : (L.step n).map.toFun (twos (R := R) (n+1))=twos n := by
  simp only [twos,(L.step n).map.map_add,(L.step n).map.map_one]

theorem threes_compat (n : Nat) : (L.step n).map.toFun (threes (R := R) (n+1))=threes n := by
  simp only [threes,(L.step n).map.map_add,(L.step n).map.map_one]

abbrev WeightedAdic :=
  WeightedLimit L (twos (R := R)) (threes (R := R)) (twos_compat L) (threes_compat L)

def weightedAdicGroup : Grp (WeightedAdic L) :=
  weightedLimitGroup L _ _ (twos_compat L) (threes_compat L)

def adicI (h₀ : HalfUnit (R 0)) : WeightedAdic L :=
  ⟨fun n => weightedI (halfSequence L h₀ n).val (halfSequence L h₀ n).eq,fun n => by
    apply Subtype.ext
    apply Subtype.ext
    apply Prod.ext
    · change (quadMap (L.step n).map (twos_compat L n)).mapMatrix
        (weightedForm (threes (R := R) (n+1)) ⟨0,1⟩ 0)=weightedForm (threes n) ⟨0,1⟩ 0
      rw [map_weightedForm _ _ (threes_compat L n), (quadMap _ _).map_zero]
      unfold quadMap
      simp only [(L.step n).map.map_zero,(L.step n).map.map_one]
    · change (quadMap (L.step n).map (twos_compat L n)).mapMatrix
        (weightedForm (threes (R := R) (n+1)) ⟨0,(halfSequence L h₀ (n+1)).val⟩ 0)=
          weightedForm (threes n) ⟨0,(halfSequence L h₀ n).val⟩ 0
      rw [map_weightedForm _ _ (threes_compat L n),(quadMap _ _).map_zero]
      unfold quadMap
      simp only [(L.step n).map.map_zero,halfSequence_compat L h₀ n]⟩

def adicJOne (h₀ : HalfUnit (R 0)) : WeightedAdic L :=
  ⟨fun n => weightedJOne (halfSequence L h₀ n).val (halfSequence L h₀ n).eq,fun n => by
    apply Subtype.ext
    apply Subtype.ext
    apply Prod.ext
    · change (quadMap (L.step n).map (twos_compat L n)).mapMatrix
        (weightedForm (threes (R := R) (n+1)) 1 1)=weightedForm (threes n) 1 1
      rw [map_weightedForm _ _ (threes_compat L n),(quadMap _ _).map_one]
    · change (quadMap (L.step n).map (twos_compat L n)).mapMatrix
        (weightedForm (threes (R := R) (n+1)) (Quad.lift (-(halfSequence L h₀ (n+1)).val))
          (Quad.lift (halfSequence L h₀ (n+1)).val))=
        weightedForm (threes n) (Quad.lift (-(halfSequence L h₀ n).val)) (Quad.lift (halfSequence L h₀ n).val)
      rw [map_weightedForm _ _ (threes_compat L n),quadMap_lift,quadMap_lift,
        (L.step n).map.map_neg,halfSequence_compat L h₀ n]⟩

end AdicObstruction

namespace AdicCounterexample

abbrev R := ModPower 3
local instance rings : ∀ n,CommRing (R n) := modPowerRing 3 (by decide)
local instance dec (n : Nat) : DecidableEq (R n) := by
  unfold R ModPower
  infer_instance
def tower : SquareZeroTower R := modPowerTower 3 (by decide)
def baseHalf : HalfUnit (R 0) := ⟨2,by decide⟩
abbrev Source := WeightedAdic tower
def G : Grp Source := weightedAdicGroup tower
def T (n : Nat) : Source → R n :=
  weightedLimitTrace tower _ _ (twos_compat tower) (threes_compat tower) n
def i : Source := adicI tower baseHalf
def jOne : Source := adicJOne tower baseHalf

theorem compatible_trace : (∀ n,Trace2 G (T n)) ∧
    ∀ n a,(tower.step n).map.toFun (T (n+1) a)=T n a :=
  ⟨weightedLimitTrace_law tower _ _ (twos_compat tower) (threes_compat tower),
    weightedLimitTrace_compat tower _ _ (twos_compat tower) (threes_compat tower)⟩

theorem five_values :
    T 1 i=0 ∧ T 1 (G.mul i i)=4 ∧ T 1 jOne=2 ∧
      T 1 (G.mul jOne jOne)=8 ∧ T 1 (G.mul i jOne)=0 := by decide

/-- A literal compatible trace tower on one group of coherent sequences,
    whose residue has a two-character decomposition over F9, yet whose
    mod-9 trace has no base-ring realization. Hence no integral limit
    realization exists. -/
theorem no_compatible_realization :
    ¬∃ A : (n : Nat) → Source → M2 (R n),∀ n,TraceRep G (T n) (A n) := by
  intro ex
  obtain ⟨A,hA⟩ := ex
  exact Obstruction.five_values_obstruction i jOne five_values ⟨A 1,hA 1⟩

theorem residual_reducible :
    ∃ a d : Source → Quad (Fin 3) (2:Fin 3),Character G a ∧ Character G d ∧
      ∀ v,Quad.lift (δ := (2:Fin 3)) (T 0 v)=a v+d v := by
  let a := fun v : Source => (v.val 0).val.val.1.a
  let d := fun v : Source => (v.val 0).val.val.1.d
  have low (v : Source) : (v.val 0).val.val.1.c=0 := by
    have e := congrArg M2.c (v.val 0).property.1
    change (v.val 0).val.val.1.c=Quad.lift (threes (R := R) 0)*(v.val 0).val.val.1.b.bar at e
    have p : threes (R := R) 0=0 := by decide
    have hp : (Quad.lift (δ := twos (R := R) 0) (threes (R := R) 0))=0 :=
      (congrArg Quad.lift p).trans Quad.lift_zero
    rw [hp,Semiring.zero_mul] at e
    exact e
  have ca : Character G a := by
    refine ⟨rfl,?_⟩
    intro x y
    change a x*a y+(x.val 0).val.val.1.b*(y.val 0).val.val.1.c=a x*a y
    rw [low,Semiring.mul_zero,Semiring.add_zero]
  have cd : Character G d := by
    refine ⟨rfl,?_⟩
    intro x y
    change (x.val 0).val.val.1.c*(y.val 0).val.val.1.b+d x*d y=d x*d y
    rw [low,Semiring.zero_mul,zero_add']
  exact ⟨a,d,ca,cd,fun v => (weighted_trace_base (v.val 0)).symm⟩

end AdicCounterexample

end Oracles.PseudocharRep
