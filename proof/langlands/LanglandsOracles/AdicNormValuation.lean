import LanglandsOracles.NonunitPairing

/-! Constructive division and witnessed valuation in the literal modular
inverse limit, and coherent norm lifting independent of trace anchors. -/
namespace Oracles.PseudocharRep
open Lean.Grind RingNorm
attribute [local instance] Semiring.natCast
set_option linter.unusedSectionVars false

section CoherentNorm
variable {R : Nat → Type} [∀ n,CommRing (R n)] (L : SquareZeroTower R)
  (δ u : ∀ n,R n)
  (dc : ∀ n,(L.step n).map.toFun (δ (n+1))=δ n)
  (uc : ∀ n,(L.step n).map.toFun (u (n+1))=u n)

/-- Carry the inverse explicitly; no choice at successive levels. -/
def unitInverseSequence (v₀ : {v : R 0 // u 0*v=1}) :
    ∀ n,{v : R n // u n*v=1}
  | 0 => v₀
  | n+1 =>
    let old := unitInverseSequence v₀ n
    have e : (L.step n).map.toFun (u (n+1))*old.val=1 := by
      rw [uc n]; exact old.property
    ⟨(L.step n).inverseLift (u (n+1)) old.val,(L.step n).inverseLift_correct e⟩

theorem unitInverseSequence_compat (v₀ : {v : R 0 // u 0*v=1}) (n : Nat) :
    (L.step n).map.toFun (unitInverseSequence L u uc v₀ (n+1)).val=
      (unitInverseSequence L u uc v₀ n).val := by
  apply (L.step n).inverseLift_reduce
  rw [uc n]
  exact (unitInverseSequence L u uc v₀ n).property

/-- One residual norm witness and inverse suffice for every higher level. -/
def unitNormSequence (h₀ : HalfUnit (R 0)) (v₀ : {v : R 0 // u 0*v=1})
    (z₀ : {z : Quad (R 0) (δ 0) // z.norm=u 0}) :
    ∀ n,{z : Quad (R n) (δ n) // z.norm=u n}
  | 0 => z₀
  | n+1 =>
    let old := unitNormSequence h₀ v₀ z₀ n
    let inv := unitInverseSequence L u uc v₀ n
    let half := halfSequence L h₀ (n+1)
    have c : (L.step n).map.toFun (u (n+1))=old.val.norm := (uc n).trans old.property.symm
    have e : old.val.norm*inv.val=1 := by rw [old.property]; exact inv.property
    ⟨normLift (L.step n) (dc n) half.val (u (n+1)) old.val inv.val,
      normLift_correct (L.step n) (dc n) half.eq c e⟩

theorem unitNormSequence_compat (h₀ : HalfUnit (R 0))
    (v₀ : {v : R 0 // u 0*v=1})
    (z₀ : {z : Quad (R 0) (δ 0) // z.norm=u 0}) (n : Nat) :
    (quadMap (L.step n).map (dc n)).toFun (unitNormSequence L δ u dc uc h₀ v₀ z₀ (n+1)).val=
      (unitNormSequence L δ u dc uc h₀ v₀ z₀ n).val := by
  apply normLift_reduce
  exact (uc n).trans (unitNormSequence L δ u dc uc h₀ v₀ z₀ n).property.symm

end CoherentNorm

/-- Positive-divisor version proved without the classical axiom used
    by the library's unrestricted division/modulus interchange. -/
theorem div_mod_product_pos (m n k : Nat) (hn : 0<n) (hk : 0<k) :
    m%(k*n)/n=(m/n)%k := by
  let r := m%(k*n)
  let q := m/(k*n)
  have hsmall : r/n<k :=
    (Nat.div_lt_iff_lt_mul hn).2 (Nat.mod_lt _ (Nat.mul_pos hk hn))
  have e : m=r+n*(k*q) := by
    calc
      m = r+(k*n)*q := (Nat.mod_add_div m (k*n)).symm
      _ = r+n*(k*q) := by rw [Nat.mul_comm k n,Nat.mul_assoc]
  have d : m/n=r/n+k*q := by
    calc
      m/n = (r+n*(k*q))/n := congrArg (fun x : Nat => x/n) e
      _ = r/n+k*q := Nat.add_mul_div_left r (k*q) hn
  change r/n=(m/n)%k
  rw [d,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt hsmall]


section LiteralAdic
variable (ell : Nat) [NeZero ell]
local instance valuationPowerRings : ∀ n,CommRing (ModPower ell n) :=
  modPowerRing ell (Nat.pos_of_ne_zero (NeZero.ne ell))
local notation "Z" => AdicIntegers ell
local notation "C" => SquareZeroTower.coefficientTower (modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell)))
local notation "π" => CoefficientLimit.ofNat C ell

theorem adic_reduce_val (a : Z) (n : Nat) :
    (a.val (n+1)).val % ell^(n+1)=(a.val n).val := by
  exact congrArg Fin.val (a.property n)

theorem adic_residue_val (a : Z) (n : Nat) :
    (a.val n).val % ell=(a.val 0).val := by
  induction n with
  | zero =>
    exact Nat.mod_eq_of_lt (by simpa using (a.val 0).isLt)
  | succ n ih =>
    have d : ell∣ell^(n+1) := by
      rw [Nat.pow_succ]; exact Nat.dvd_mul_left _ _
    rw [← adic_reduce_val ell a n] at ih
    exact (Nat.mod_mod_of_dvd _ d).symm.trans ih

/-- Drop one base-ell digit using the next coordinate. This is total,
    including when the residue is nonzero. -/
def stripUniformizer (a : Z) : Z := by
  refine ⟨fun n => ⟨(a.val (n+1)).val / ell,?_⟩,?_⟩
  · apply (Nat.div_lt_iff_lt_mul (Nat.pos_of_ne_zero (NeZero.ne ell))).2
    rw [← Nat.pow_succ]
    exact (a.val (n+1)).isLt
  · intro n
    apply Fin.ext
    change ((a.val (n+2)).val / ell) % ell^(n+1) = (a.val (n+1)).val / ell
    rw [← div_mod_product_pos _ _ _ (Nat.pos_of_ne_zero (NeZero.ne ell))
      (Nat.pow_pos (Nat.pos_of_ne_zero (NeZero.ne ell))),← Nat.pow_succ,adic_reduce_val ell a (n+1)]

theorem strip_mul_uniformizer (a : Z) (h : (a.val 0).val=0) :
    π * stripUniformizer ell a=a := by
  apply CoefficientLimit.ext C
  intro n
  apply Fin.ext
  change ((ell % ell^(n+1))*((a.val (n+1)).val / ell)) % ell^(n+1)=(a.val n).val
  rw [Nat.mod_mul_mod, Nat.mul_div_self_eq_mod_sub_self,adic_residue_val ell a (n+1),h,Nat.sub_zero,
    adic_reduce_val ell a n]

theorem strip_nonzero_coordinate (a : Z) (h : (a.val 0).val=0) (n : Nat)
    (hn : (a.val (n+1)).val≠0) : ((stripUniformizer ell a).val n).val≠0 := by
  intro hz
  change (a.val (n+1)).val / ell=0 at hz
  have e := Nat.div_add_mod (a.val (n+1)).val ell
  rw [hz,Nat.mul_zero,adic_residue_val ell a (n+1),h,Nat.add_zero] at e
  exact hn e.symm

/-- Factor a scalar from a supplied finite nonzero coordinate, with
    no unbounded search or use of excluded middle for inverse-limit zero. -/
theorem witnessed_uniformizer_factor (a : Z) (n : Nat)
    (hn : (a.val n).val≠0) :
    ∃ k : Nat, k≤n ∧ ∃ u : Z,(u.val 0).val≠0 ∧ a=π^k*u := by
  induction n generalizing a with
  | zero =>
    refine ⟨0,Nat.le_refl _,a,hn,?_⟩
    rw [Semiring.pow_zero,Semiring.one_mul]
  | succ n ih =>
    by_cases h : (a.val 0).val=0
    · obtain ⟨k,hk,u,hu,e⟩ := ih (stripUniformizer ell a) (strip_nonzero_coordinate ell a h n hn)
      refine ⟨k+1,Nat.succ_le_succ hk,u,hu,?_⟩
      calc
        a = π * stripUniformizer ell a := (strip_mul_uniformizer ell a h).symm
        _ = π * (π^k*u) := congrArg (fun b : Z => π*b) e
        _ = π^(k+1)*u := by rw [Semiring.pow_succ]; ring_eq
    · refine ⟨0,Nat.zero_le _,a,h,?_⟩
      rw [Semiring.pow_zero,Semiring.one_mul]

/-- Multiplication by the uniformizer is injective in the literal limit. -/
theorem strip_uniformizer_mul (a : Z) : stripUniformizer ell (π*a)=a := by
  apply CoefficientLimit.ext C
  intro n
  apply Fin.ext
  change (((ell % ell^(n+2))*(a.val (n+1)).val) % ell^(n+2))/ell=(a.val n).val
  rw [Nat.mod_mul_mod]
  let x := (a.val (n+1)).val
  have pow : ell^(n+2)=ell*ell^(n+1) := Nat.pow_add_one'
  calc
    ell*x % ell^(n+2) / ell = ell*x % (ell*ell^(n+1)) / ell :=
      congrArg (fun m : Nat => ell*x % m / ell) pow
    _ = x % ell^(n+1) := by
      rw [Nat.mul_mod_mul_left,Nat.mul_div_cancel_left _ (Nat.pos_of_ne_zero (NeZero.ne ell))]
    _ = (a.val n).val := adic_reduce_val ell a n

theorem uniformizer_cancel {a b : Z} (e : π*a=π*b) : a=b := by
  have h := congrArg (stripUniformizer ell) e
  rw [strip_uniformizer_mul,strip_uniformizer_mul] at h
  exact h

theorem uniformizer_mul_residue (a : Z) : ((π*a).val 0).val=0 := by
  change ((ell % ell^(0+1))*(a.val 0).val) % ell^(0+1)=0
  simp

theorem uniformizer_pow_succ_mul (n : Nat) (u : Z) :
    π^(n+1)*u=π*(π^n*u) := by
  rw [Semiring.pow_succ]
  ring_eq

theorem witnessed_uniformizer_unique (k l : Nat) (u v : Z)
    (hu : (u.val 0).val≠0) (hv : (v.val 0).val≠0)
    (e : π^k*u=π^l*v) : k=l := by
  induction k generalizing l with
  | zero =>
    cases l with
    | zero => rfl
    | succ l =>
      rw [Semiring.pow_zero,Semiring.one_mul,uniformizer_pow_succ_mul] at e
      have z := congrArg (fun a : Z => (a.val 0).val) e
      rw [uniformizer_mul_residue] at z
      exact False.elim (hu z)
  | succ k ih =>
    cases l with
    | zero =>
      rw [Semiring.pow_zero,Semiring.one_mul,uniformizer_pow_succ_mul] at e
      have z := congrArg (fun a : Z => (a.val 0).val) e
      rw [uniformizer_mul_residue] at z
      exact False.elim (hv z.symm)
    | succ l =>
      rw [uniformizer_pow_succ_mul,uniformizer_pow_succ_mul] at e
      exact congrArg Nat.succ (ih l (uniformizer_cancel ell e))

theorem uniformizer_pow_nonzero (k : Nat) (u : Z) (hu : (u.val 0).val≠0) :
    ((π^k*u).val k).val≠0 := by
  induction k with
  | zero => rw [Semiring.pow_zero,Semiring.one_mul]; exact hu
  | succ k ih =>
    rw [uniformizer_pow_succ_mul]
    intro hz
    have h := congrArg (fun a : Z => (a.val k).val) (strip_uniformizer_mul ell (π^k*u))
    change ((π*(π^k*u)).val (k+1)).val / ell=((π^k*u).val k).val at h
    rw [hz,Nat.zero_div] at h
    exact ih h.symm

/-- The successor-level product has exactly the shifted lower digit
    representative, not just equality modulo an unspecified power. -/
theorem uniformizer_mul_succ_level (a : Z) (n : Nat) :
    ((π*a).val (n+1)).val=ell*(a.val n).val := by
  change ((ell % ell^(n+2))*(a.val (n+1)).val) % ell^(n+2)=_
  rw [Nat.mod_mul_mod]
  let x := (a.val (n+1)).val
  have pow : ell^(n+2)=ell*ell^(n+1) := Nat.pow_add_one'
  calc
    ell*x % ell^(n+2) = ell*x % (ell*ell^(n+1)) :=
      congrArg (fun m : Nat => ell*x % m) pow
    _ = ell*(x%ell^(n+1)) := Nat.mul_mod_mul_left _ _ _
    _ = ell*(a.val n).val := congrArg (fun y : Nat => ell*y) (adic_reduce_val ell a n)

theorem uniformizer_pow_lower_zero (k n : Nat) (u : Z) (h : n<k) :
    ((π^k*u).val n).val=0 := by
  induction k generalizing n with
  | zero => omega
  | succ k ih =>
    rw [uniformizer_pow_succ_mul]
    cases n with
    | zero => exact uniformizer_mul_residue ell _
    | succ n =>
      rw [uniformizer_mul_succ_level,ih n (by omega),Nat.mul_zero]

/-- The exponent has the intended first-nonzero-coordinate meaning. -/
theorem witnessed_uniformizer_first (a u : Z) (k : Nat)
    (hu : (u.val 0).val≠0) (e : a=π^k*u) :
    (a.val k).val≠0 ∧ ∀ n<k,(a.val n).val=0 := by
  rw [e]
  exact ⟨uniformizer_pow_nonzero ell k u hu,
    fun n h => uniformizer_pow_lower_zero ell k n u h⟩

/-- Simultaneously strip both coordinates; a witness in either gives
    a finite stopping bound for the shared exponent. -/
theorem witnessed_pair_factor (a b : Z) (n : Nat)
    (h : (a.val n).val≠0 ∨ (b.val n).val≠0) :
    ∃ k : Nat, k≤n ∧ ∃ u v : Z,
      ((u.val 0).val≠0 ∨ (v.val 0).val≠0) ∧ a=π^k*u ∧ b=π^k*v := by
  induction n generalizing a b with
  | zero =>
    refine ⟨0,Nat.le_refl _,a,b,h,?_,?_⟩ <;> rw [Semiring.pow_zero,Semiring.one_mul]
  | succ n ih =>
    by_cases ha : (a.val 0).val=0
    · by_cases hb : (b.val 0).val=0
      · have hh : ((stripUniformizer ell a).val n).val≠0 ∨
            ((stripUniformizer ell b).val n).val≠0 := by
          cases h with
          | inl h => exact Or.inl (strip_nonzero_coordinate ell a ha n h)
          | inr h => exact Or.inr (strip_nonzero_coordinate ell b hb n h)
        obtain ⟨k,hk,u,v,prim,ea,eb⟩ := ih _ _ hh
        refine ⟨k+1,Nat.succ_le_succ hk,u,v,prim,?_,?_⟩
        · calc
            a = π*stripUniformizer ell a := (strip_mul_uniformizer ell a ha).symm
            _ = π*(π^k*u) := congrArg (fun x : Z => π*x) ea
            _ = π^(k+1)*u := (uniformizer_pow_succ_mul ell k u).symm
        · calc
            b = π*stripUniformizer ell b := (strip_mul_uniformizer ell b hb).symm
            _ = π*(π^k*v) := congrArg (fun x : Z => π*x) eb
            _ = π^(k+1)*v := (uniformizer_pow_succ_mul ell k v).symm
      · refine ⟨0,Nat.zero_le _,a,b,Or.inr hb,?_,?_⟩ <;> rw [Semiring.pow_zero,Semiring.one_mul]
    · refine ⟨0,Nat.zero_le _,a,b,Or.inl ha,?_,?_⟩ <;> rw [Semiring.pow_zero,Semiring.one_mul]

local instance valuationFinEq (n : Nat) : DecidableEq (ModPower ell n) := by
  unfold ModPower
  infer_instance

/-- Surjectivity on elements with nonzero residue, by finite-field norm
    surjectivity followed by literal compatible Newton lifting. -/
theorem adic_unit_norm (δ u : Z) (F : FieldLaw (ModPower ell 0))
    (FC : FiniteCarrier (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (h₀ : HalfUnit (ModPower ell 0)) (hu : (u.val 0).val≠0) :
    ∃ z : Quad Z δ, z.norm=u := by
  have hd : δ.val 0≠0 := by
    intro e
    apply hn 0
    exact (Semiring.zero_mul (0 : ModPower ell 0)).trans e.symm
  have un : u.val 0≠0 := by
    intro e
    exact hu (congrArg Fin.val e)
  obtain ⟨v,hv⟩ := F.inv _ un
  obtain ⟨z,hz⟩ := finite_norm_surjective F FC hd (u.val 0)
  let L := modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell))
  let w := unitNormSequence L δ.val u.val δ.property u.property h₀ ⟨v,hv⟩ ⟨z,hz⟩
  have wc n := unitNormSequence_compat L δ.val u.val δ.property u.property h₀ ⟨v,hv⟩ ⟨z,hz⟩ n
  let a : Z := ⟨fun n => (w n).val.re,fun n => congrArg Quad.re (wc n)⟩
  let b : Z := ⟨fun n => (w n).val.im,fun n => congrArg Quad.im (wc n)⟩
  refine ⟨⟨a,b⟩,?_⟩
  apply CoefficientLimit.ext C
  intro n
  exact (w n).property

/-- The norm of a witnessed primitive pair has nonzero scalar residue. -/
theorem adic_primitive_norm_residue (δ : Z) (F : FieldLaw (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (w : Quad Z δ) (hw : (w.re.val 0).val≠0 ∨ (w.im.val 0).val≠0) :
    (w.norm.val 0).val≠0 := by
  let f := CoefficientLimit.eval C 0
  have nz : (quadMap f (show f.toFun δ=δ.val 0 from rfl)).toFun w≠0 := by
    intro e
    cases hw with
    | inl h =>
      exact h (congrArg (fun q : Quad (ModPower ell 0) (δ.val 0) => q.re.val) e)
    | inr h =>
      exact h (congrArg (fun q : Quad (ModPower ell 0) (δ.val 0) => q.im.val) e)
  have nr := primitive_norm_residue f rfl F hn w nz
  intro h
  apply nr
  apply Fin.ext
  exact h

theorem witnessed_norm_factor (δ : Z) (F : FieldLaw (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (z : Quad Z δ) (n : Nat) (hz : (z.norm.val n).val≠0) :
    ∃ k : Nat, k≤n ∧ ∃ u : Z,(u.val 0).val≠0 ∧ z.norm=π^(k+k)*u := by
  have hpair : (z.re.val n).val≠0 ∨ (z.im.val n).val≠0 := by
    by_cases ha : (z.re.val n).val=0
    · by_cases hb : (z.im.val n).val=0
      · exfalso
        apply hz
        have za : z.re.val n=0 := Fin.ext ha
        have zb : z.im.val n=0 := Fin.ext hb
        have e : z.norm.val n=0 := by
          change z.re.val n*z.re.val n-δ.val n*z.im.val n*z.im.val n=0
          rw [za,zb]
          ring_eq
        exact congrArg Fin.val e
      · exact Or.inr hb
    · exact Or.inl ha
  obtain ⟨k,hk,a,b,prim,ea,eb⟩ := witnessed_pair_factor ell z.re z.im n hpair
  let w : Quad Z δ := ⟨a,b⟩
  have eq : z=Quad.lift (π^k)*w := by
    apply Quad.ext'
    · rw [Quad.re_mul,Quad.re_lift,Quad.im_lift]
      change z.re=π^k*a+δ*0*b
      rw [ea]
      ring_eq
    · rw [Quad.im_mul,Quad.re_lift,Quad.im_lift]
      change z.im=π^k*b+0*a
      rw [eb]
      ring_eq
  refine ⟨k,hk,w.norm,adic_primitive_norm_residue ell δ F hn w prim,?_⟩
  rw [eq,scaled_norm,Semiring.pow_add]

/-- Exact norm-image criterion on a supplied finite nonzero coordinate.
    No decision procedure for zero in the unrestricted inverse limit
    is presumed. -/
theorem witnessed_adic_norm_iff (δ p : Z) (F : FieldLaw (ModPower ell 0))
    (FC : FiniteCarrier (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (h₀ : HalfUnit (ModPower ell 0))
    (n : Nat) (hp : (p.val n).val≠0) :
    (∃ z : Quad Z δ,z.norm=p) ↔
      ∃ k : Nat, ∃ u : Z,(u.val 0).val≠0 ∧ p=π^(k+k)*u := by
  constructor
  · rintro ⟨z,hz⟩
    have nz : (z.norm.val n).val≠0 := by rw [hz]; exact hp
    obtain ⟨k,_,u,hu,e⟩ := witnessed_norm_factor ell δ F hn z n nz
    exact ⟨k,u,hu,hz.symm.trans e⟩
  · rintro ⟨k,u,hu,e⟩
    obtain ⟨w,hw⟩ := adic_unit_norm ell δ u F FC hn h₀ hu
    refine ⟨Quad.lift (π^k)*w,?_⟩
    rw [scaled_norm,hw,e,Semiring.pow_add]

/-- A scalar with a supplied primitive factor has a norm witness exactly
    when its unique uniformizer exponent is even. -/
theorem adic_norm_valuation_iff (δ u : Z) (F : FieldLaw (ModPower ell 0))
    (FC : FiniteCarrier (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (h₀ : HalfUnit (ModPower ell 0))
    (k : Nat) (hu : (u.val 0).val≠0) :
    (∃ z : Quad Z δ,z.norm=π^k*u) ↔ k%2=0 := by
  rw [witnessed_adic_norm_iff ell δ (π^k*u) F FC hn h₀ k
    (uniformizer_pow_nonzero ell k u hu)]
  constructor
  · rintro ⟨j,v,hv,e⟩
    have eq := witnessed_uniformizer_unique ell k (j+j) u v hu hv e
    omega
  · intro he
    refine ⟨k/2,u,hu,?_⟩
    have e : k=k/2+k/2 := by omega
    exact congrArg (fun j : Nat => π^j*u) e

/-- Nonzero residue implies an actual two-sided scalar unit (the ring
    is commutative). The inverse family is the recursively lifted one. -/
theorem adic_residue_unit (u : Z) (F : FieldLaw (ModPower ell 0))
    (hu : (u.val 0).val≠0) : ∃ v : Z,u*v=1 := by
  have un : u.val 0≠0 := fun e => hu (congrArg Fin.val e)
  obtain ⟨v,hv⟩ := F.inv _ un
  let L := modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell))
  let a := unitInverseSequence L u.val u.property ⟨v,hv⟩
  refine ⟨⟨fun n => (a n).val,fun n => unitInverseSequence_compat L u.val u.property ⟨v,hv⟩ n⟩,?_⟩
  apply CoefficientLimit.ext C
  intro n
  exact (a n).property

theorem adic_zero_norm (δ : Z) : ∃ z : Quad Z δ,z.norm=0 := by
  refine ⟨⟨0,0⟩,?_⟩
  change (0:Z)*0-δ*0*0=0
  ring_eq

/-- Case-complete norm criterion whenever a zero/nonzero-coordinate
    decision is supplied. A bare negative equality in the infinite
    limit is not silently converted to positive finite evidence. -/
theorem adic_norm_zero_or_even (δ p : Z) (F : FieldLaw (ModPower ell 0))
    (FC : FiniteCarrier (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (h₀ : HalfUnit (ModPower ell 0))
    (d : p=0 ∨ ∃ n : Nat,(p.val n).val≠0) :
    (∃ z : Quad Z δ,z.norm=p) ↔
      p=0 ∨ ∃ k : Nat, ∃ u : Z,(u.val 0).val≠0 ∧ p=π^(k+k)*u := by
  cases d with
  | inl h =>
    rw [h]
    exact ⟨fun _ => Or.inl rfl,fun _ => adic_zero_norm ell δ⟩
  | inr h =>
    obtain ⟨n,hp⟩ := h
    have eq := witnessed_adic_norm_iff ell δ p F FC hn h₀ n hp
    constructor
    · intro hz
      exact Or.inr (eq.mp hz)
    · intro h
      cases h with
      | inl hz => rw [hz]; exact adic_zero_norm ell δ
      | inr he => exact eq.mpr he

/-- Direct realization over the actual inverse-limit ring. This is
    still a theorem about the specified weighted algebra. -/
theorem adic_even_weight_realization (δ u : Z) (F : FieldLaw (ModPower ell 0))
    (FC : FiniteCarrier (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (h₀ : HalfUnit (ModPower ell 0))
    (k : Nat) (hu : (u.val 0).val≠0) (he : k%2=0) :
    ∃ A : WeightedUnits (π^k*u) δ → M2 Z,
      TraceRep (weightedGroup (π^k*u) δ) weightedTrace A := by
  obtain ⟨z,hz⟩ := (adic_norm_valuation_iff ell δ u F FC hn h₀ k hu).mpr he
  exact ⟨weightedDescend z,weighted_norm_realization z hz⟩

/-- A normalized companion anchor cannot have an odd witnessed
    weight exponent in the nonsplit situation. -/
theorem adic_companion_weight_even (δ u : Z) (F : FieldLaw (ModPower ell 0))
    (FC : FiniteCarrier (ModPower ell 0))
    (hn : ∀ x : ModPower ell 0,x*x≠δ.val 0)
    (h₀ : HalfUnit (ModPower ell 0))
    (k : Nat) (hu : (u.val 0).val≠0)
    (Y : M2 Z) (tr : M2.trace Y=0)
    (orth : M2.trace (M2.mul (⟨0,δ,1,0⟩ : M2 Z) Y)=0)
    (det : determinant Y= -(π^k*u)) : k%2=0 :=
  (adic_norm_valuation_iff ell δ u F FC hn h₀ k hu).mp
    (companion_trace_norm_necessary Y tr orth det)

/-- A norm witness in the literal ring splits into compatible witnesses
    for the coherent weighted-unit group used by the earlier trace tower. -/
theorem adic_norm_weighted_limit_realization (δ p : Z) (z : Quad Z δ)
    (hz : z.norm=p) :
    ∃ A : WeightedLimit (modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell)))
        δ.val p.val δ.property p.property → M2 Z,
      TraceRep (weightedLimitGroup (modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell)))
        δ.val p.val δ.property p.property)
        (limitTrace C (weightedLimitTrace_compat
          (modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell)))
          δ.val p.val δ.property p.property)) A := by
  let L := modPowerTower ell (Nat.pos_of_ne_zero (NeZero.ne ell))
  let w (n : Nat) : Quad (ModPower ell n) (δ.val n) :=
    (quadMap (CoefficientLimit.eval C n) rfl).toFun z
  have nw (n : Nat) : (w n).norm=p.val n :=
    (quadMap_norm (CoefficientLimit.eval C n) rfl z).symm.trans
      (congrArg (fun a : Z => a.val n) hz)
  have wc (n : Nat) : (quadMap (L.step n).map (δ.property n)).toFun (w (n+1))=w n := by
    apply Quad.ext'
    · exact z.re.property n
    · exact z.im.property n
  exact weighted_adic_norm_realization L δ.val p.val δ.property p.property w nw wc

end LiteralAdic
end Oracles.PseudocharRep

namespace Oracles.PseudocharRep.AdicValuationControls
open Lean.Grind RingNorm
local instance powerRings3 : ∀ n,CommRing (ModPower 3 n) := modPowerRing 3 (by decide)
local notation "Z3" => AdicIntegers 3
local instance eqPower3 (n : Nat) : DecidableEq (ModPower 3 n) := by
  unfold ModPower
  infer_instance
def tower3 : SquareZeroTower (ModPower 3) := modPowerTower 3 (by decide)
local notation "C3" => SquareZeroTower.coefficientTower tower3
local notation "π3" => CoefficientLimit.ofNat C3 3

theorem field3 : FieldLaw (ModPower 3 0) :=
  ⟨by decide,by change ∀ a : Fin 3, a≠0 → ∃ b : Fin 3,a*b=1; decide +kernel⟩

def carrier3 : FiniteCarrier (ModPower 3 0) :=
  ⟨[0,1,2],by decide,by change ∀ x : Fin 3,x ∈ ([0,1,2] : List (Fin 3)); decide +kernel⟩

def half3 : HalfUnit (ModPower 3 0) := ⟨2,by decide⟩

theorem nonsquare3 : ∀ x : ModPower 3 0,x*x≠(2:Z3).val 0 := by
  change ∀ x : Fin 3,x*x≠2
  decide +kernel

theorem odd_weight_no_norm : ¬∃ z : Quad Z3 (2:Z3),z.norm=π3^1*(1:Z3) := by
  intro h
  have e := (adic_norm_valuation_iff 3 (2:Z3) (1:Z3) field3 carrier3 nonsquare3 half3
    1 (by decide)).mp h
  exact (by decide : 1%2≠0) e

theorem nonunit_weight_norm : ∃ z : Quad Z3 (2:Z3),z.norm=π3^2*(1:Z3) :=
  (adic_norm_valuation_iff 3 (2:Z3) (1:Z3) field3 carrier3 nonsquare3 half3
    2 (by decide)).mpr (by decide)

theorem nonunit_weight_realization : ∃ A : WeightedUnits (π3^2*(1:Z3)) (2:Z3) → M2 Z3,
    TraceRep (weightedGroup (π3^2*(1:Z3)) (2:Z3)) weightedTrace A :=
  adic_even_weight_realization 3 (2:Z3) (1:Z3) field3 carrier3 nonsquare3 half3
    2 (by decide) (by decide)

end Oracles.PseudocharRep.AdicValuationControls
