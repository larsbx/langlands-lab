import LanglandsOracles.PseudocharRep

/-!
# Algebraic completion of the rank-two trace reconstruction

Core Lean has no field/group hierarchy. We use the existing commutative-ring
laws, a witnessed field property, and explicit group and matrix operations.
All proofs use the audited ring normalizer. In particular, simultaneous
diagonalization is not assumed merely from equality of traces.
-/
namespace Oracles.PseudocharRep

open Lean.Grind RingNorm

section Basics
variable {K : Type} [CommRing K]

/-- Field property stated constructively: every nonzero element is a unit. -/
structure FieldLaw (K : Type) [CommRing K] : Prop where
  one_ne_zero : (1 : K) ≠ 0
  inv : ∀ a : K, a ≠ 0 → ∃ b : K, a * b = 1

theorem FieldLaw.cancel_zero (F : FieldLaw K) {a b : K} (ha : a ≠ 0)
    (h : a * b = 0) : b = 0 := by
  obtain ⟨u, hu⟩ := F.inv a ha
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero u h) (-b) hu)

theorem FieldLaw.mul_ne_zero (F : FieldLaw K) {a b : K} (ha : a ≠ 0) (hb : b ≠ 0) :
    a * b ≠ 0 := fun h => hb (F.cancel_zero ha h)

theorem FieldLaw.ne_zero_of_unit (F : FieldLaw K) {a b : K} (h : a * b = 1) :
    a ≠ 0 := by
  intro ha
  rw [ha, Semiring.zero_mul] at h
  exact F.one_ne_zero h.symm

/-- A commutative ring supplies the earlier semiring interface. -/
theorem csrOfRing : IsCSR K where
  add_assoc := Semiring.add_assoc
  add_comm := Semiring.add_comm
  zero_add := zero_add'
  mul_assoc := Semiring.mul_assoc
  mul_comm := CommSemiring.mul_comm
  one_mul := Semiring.one_mul
  zero_mul := Semiring.zero_mul
  mul_add := Semiring.left_distrib

/-- Diagonal matrix, and its determinant over the ambient ring. -/
def diag (a d : K) : M2 K := ⟨a, 0, 0, d⟩
def determinant (A : M2 K) : K := A.a * A.d - A.b * A.c

theorem det_trace_sq (A : M2 K) :
    determinant A + determinant A = M2.trace A * M2.trace A - M2.trace (M2.mul A A) := by
  simp only [determinant, M2.trace, M2.mul]
  ring_eq

/-- A determinant unit gives a two-sided inverse, explicitly by the adjugate. -/
theorem matrix_inverse (A : M2 K) (u : K) (hu : determinant A * u = 1) :
    ∃ B : M2 K, M2.mul A B = M2.one ∧ M2.mul B A = M2.one := by
  refine ⟨⟨u * A.d, -(u * A.b), -(u * A.c), u * A.a⟩, ?_, ?_⟩ <;>
    simp only [M2.mul, M2.one, M2.mk.injEq] <;>
    refine ⟨?_, ?_, ?_, ?_⟩
  all_goals first | ring_eq | exact lin_comb (by simp only [determinant]; ring_eq) (lc_add lc_zero 1 hu)

theorem matrix_inverse_of_det (F : FieldLaw K) (A : M2 K) (h : determinant A ≠ 0) :
    ∃ B : M2 K, M2.mul A B = M2.one ∧ M2.mul B A = M2.one := by
  obtain ⟨u, hu⟩ := F.inv _ h
  exact matrix_inverse A u hu

end Basics

section TraceData
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K}

/-- Exact hypotheses for a two-dimensional trace pseudocharacter. -/
structure Trace2 (G : Grp Γ) (T : Γ → K) : Prop where
  one : T G.one = 1 + 1
  central : ∀ x y, T (G.mul x y) = T (G.mul y x)
  procesi : ∀ x y z, T x * T y * T z + T (G.mul (G.mul x y) z) + T (G.mul (G.mul x z) y)
    = T (G.mul x y) * T z + T (G.mul x z) * T y + T (G.mul y z) * T x

/-- A matrix representation and its specified trace. A group inverse supplies
    the inverse of each represented matrix by multiplicativity and the unit law. -/
structure TraceRep (G : Grp Γ) (T : Γ → K) (A : Γ → M2 K) : Prop where
  one : A G.one = M2.one
  mul : ∀ x y, A (G.mul x y) = M2.mul (A x) (A y)
  trace : ∀ x, M2.trace (A x) = T x

/-- The group inverse supplies both matrix inverse equations. -/
theorem TraceRep.inv_witness {A : Γ → M2 K} (hA : TraceRep G T A) (x : Γ) :
    M2.mul (A x) (A (G.inv x)) = M2.one ∧
    M2.mul (A (G.inv x)) (A x) = M2.one := by
  constructor
  · rw [← hA.mul,G.mul_inv,hA.one]
  · rw [← hA.mul,G.inv_mul,hA.one]

/-- The explicit matrix representation is literally GL₂-valued in the
    repository's witnessed-inverse group, not merely a matrix monoid map. -/
def TraceRep.toGL2 {A : Γ → M2 K} (hA : TraceRep G T A) (x : Γ) : GL2 K :=
  ⟨(A x,A (G.inv x)),hA.inv_witness x⟩

theorem TraceRep.toGL2_one {A : Γ → M2 K} (hA : TraceRep G T A) :
    hA.toGL2 G.one=(grpGL2 csrOfRing).one := by
  apply Subtype.ext
  apply Prod.ext
  · exact hA.one
  · rw [show (hA.toGL2 G.one).val.2=A (G.inv G.one) from rfl,G.inv_one,hA.one]
    rfl

theorem TraceRep.toGL2_mul {A : Γ → M2 K} (hA : TraceRep G T A) (x y : Γ) :
    hA.toGL2 (G.mul x y)=(grpGL2 csrOfRing).mul (hA.toGL2 x) (hA.toGL2 y) := by
  apply Subtype.ext
  apply Prod.ext
  · exact hA.mul x y
  · change A (G.inv (G.mul x y))=M2.mul (A (G.inv y)) (A (G.inv x))
    rw [G.inv_mul_rev,hA.mul]

theorem TraceRep.toGL2_trace {A : Γ → M2 K} (hA : TraceRep G T A) (x : Γ) :
    traceGL2 (hA.toGL2 x)=T x := hA.trace x

/-- One-dimensional group representation (its values are units). -/
structure Character (G : Grp Γ) (a : Γ → K) : Prop where
  one : a G.one = 1
  mul : ∀ x y, a (G.mul x y) = a x * a y

theorem diag_rep {a d : Γ → K} (ha : Character G a) (hd : Character G d)
    (ht : ∀ x, a x + d x = T x) : TraceRep G T (fun x => diag (a x) (d x)) := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [diag, M2.one, ha.one, hd.one]
  · intro x y
    simp only [diag, M2.mul, ha.mul, hd.mul, M2.mk.injEq]
    refine ⟨?_, ?_, ?_, ?_⟩ <;> ring_eq
  · exact ht

def detOf (G : Grp Γ) (T : Γ → K) (half : K) (x : Γ) : K :=
  half * (T x * T x - T (G.mul x x))

def chiOf (T : Γ → K) (half : K) (x : Γ) : K := half * T x

/-- Cayley–Hamilton against an arbitrary group element, derived solely from
    centrality and the Procesi identity for (x,x,y). -/
theorem trace_ch (h : Trace2 G T) {half : K} (hh : half + half = 1) (x y : Γ) :
    T (G.mul (G.mul x x) y) = T x * T (G.mul x y) - detOf G T half x * T y := by
  have p := h.procesi x x y
  have c : T (G.mul (G.mul x y) x) = T (G.mul (G.mul x x) y) := by
    rw [h.central (G.mul x y) x, ← G.mul_assoc]
  rw [c] at p
  unfold detOf
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero half p)
    (-(T (G.mul (G.mul x x) y) - T x * T (G.mul x y))) hh)

theorem trace_ch_right (h : Trace2 G T) {half : K} (hh : half + half = 1) (x y : Γ) :
    T (G.mul x (G.mul y y)) = T y * T (G.mul x y) - detOf G T half y * T x := by
  rw [h.central x (G.mul y y), trace_ch h hh, h.central y x]

theorem trace_eq_two_chi {half : K} (hh : half + half = 1) (x : Γ) :
    T x = chiOf T half x + chiOf T half x := by
  unfold chiOf
  exact lin_comb (by ring_eq) (lc_add lc_zero (-T x) hh)

theorem chi_one (h : Trace2 G T) {half : K} (hh : half + half = 1) :
    chiOf T half G.one = 1 := by
  unfold chiOf
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero half h.one) 1 hh)

end TraceData

section SplitReducible
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K}
  (h : Trace2 G T) {g : Γ} {lam mu κ half : K}
  (hsum : lam + mu = T g)
  (hprod : lam * mu + lam * mu = T g * T g - T (G.mul g g))
  (hh : half + half = 1) (hk : κ * (lam - mu) = 1)
include h hsum hprod hh hk

/-- The multiplicative defect of the first diagonal term is exactly B, without
    assuming B has a unit witness. This is the missing reducible branch. -/
theorem entry_a_defect (x y : Γ) :
    aF G T g mu κ (G.mul x y) =
      aF G T g mu κ x * aF G T g mu κ y + BF G T g lam mu κ x y := by
  let e := idem G κ mu g
  let f := idem G (-κ) lam g
  calc aF G T g mu κ (G.mul x y) = tr T (pr G [e, sing x, sing y]) :=
         (merge_at h.central [e] x y []).symm
    _ = tr T (pr G [e, sing x, e ++ f, sing y]) := ins_ef h.central hk [e, sing x] [sing y]
    _ = tr T (pr G [e, sing x, e, sing y]) + tr T (pr G [e, sing x, f, sing y]) :=
      split_at h.central [e, sing x] e f [sing y]
    _ = _ := congrArg (· + tr T (pr G [e, sing x, f, sing y]))
      (qe_pr h.central h.procesi hsum hprod hh κ [sing x] [sing y])

/-- The complementary diagonal term has the opposite pairing as its defect. -/
theorem entry_d_defect (x y : Γ) :
    T (G.mul x y) - aF G T g mu κ (G.mul x y) =
      (T x - aF G T g mu κ x) * (T y - aF G T g mu κ y) + BF G T g lam mu κ y x := by
  let e := idem G κ mu g
  let f := idem G (-κ) lam g
  have hmain : T (G.mul x y) - aF G T g mu κ (G.mul x y) =
      tr T (pr G [f, sing x, e, sing y]) + tr T (pr G [f, sing x]) * tr T (pr G [f, sing y]) :=
    calc T (G.mul x y) - aF G T g mu κ (G.mul x y) = tr T (pr G [f, sing (G.mul x y)]) :=
      (d_eq h.one h.central h.procesi hsum hprod hh hk _).symm
      _ = tr T (pr G [f, sing x, sing y]) := (merge_at h.central [f] x y []).symm
      _ = tr T (pr G [f, sing x, e ++ f, sing y]) := ins_ef h.central hk [f, sing x] [sing y]
      _ = tr T (pr G [f, sing x, e, sing y]) + tr T (pr G [f, sing x, f, sing y]) :=
        split_at h.central [f, sing x] e f [sing y]
      _ = _ := congrArg (tr T (pr G [f, sing x, e, sing y]) + ·)
        (qf_pr h.central h.procesi hsum hprod hh [sing x] [sing y])
  have rot : tr T (pr G [f, sing x, e, sing y]) = BF G T g lam mu κ y x :=
    tr_rot h.central [f, sing x] [e, sing y]
  rw [rot, d_eq h.one h.central h.procesi hsum hprod hh hk x,
    d_eq h.one h.central h.procesi hsum hprod hh hk y] at hmain
  rw [hmain]
  ring_eq

/-- Zero pairing yields two characters, not an inverse-of-zero construction. -/
theorem pseudochar_rep_reducible (hz : ∀ x y, BF G T g lam mu κ x y = 0) :
    Character G (aF G T g mu κ) ∧ Character G (fun x => T x - aF G T g mu κ x) ∧
    TraceRep G T (fun x => diag (aF G T g mu κ x) (T x - aF G T g mu κ x)) := by
  have a1 : aF G T g mu κ G.one = 1 :=
    (unit_at h.central [idem G κ mu g] []).trans (tr_e h.one hsum hk)
  have ha : Character G (aF G T g mu κ) := ⟨a1, by
    intro x y
    rw [entry_a_defect h hsum hprod hh hk, hz, Semiring.add_zero]⟩
  have hd : Character G (fun x => T x - aF G T g mu κ x) := ⟨by
    rw [h.one, a1]; ring_eq, by
    intro x y
    exact (entry_d_defect h hsum hprod hh hk x y).trans (by rw [hz, Semiring.add_zero])⟩
  exact ⟨ha, hd, diag_rep ha hd (by intro x; ring_eq)⟩

end SplitReducible

section RepeatedRoot

variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K}
  (h : Trace2 G T) {half : K} (hh : half + half = 1)

local notation "χ" => chiOf T half
local notation "D" => detOf G T half
local infixl:70 " ⋆ " => G.mul

include hh in
/-- Discriminant zero is expressed as D(x) = (T(x)/2)^2; no root extractor is
    required, even over an extension. -/
theorem repeated_discriminant (x : Γ) :
    D x = χ x * χ x ↔ T x * T x = D x + D x + D x + D x := by
  constructor
  · intro e
    have t := trace_eq_two_chi (T := T) hh x
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-(1+1+1+1)) e) (T x + χ x + χ x) t)
  · intro e
    have t := trace_eq_two_chi (T := T) hh x
    exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add lc_zero (-(half*half)) e)
      (half*half*(T x + χ x + χ x)) t) (-(D x - χ x * χ x)*(half+half+1)) hh)

variable (hr : ∀ x : Γ, detOf G T half x = chiOf T half x * chiOf T half x)

include hh hr in
theorem chi_square (x : Γ) : χ (x ⋆ x) = χ x * χ x := by
  have e := hr x
  unfold detOf chiOf at e
  unfold chiOf
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) e) (-(half*T x*T x)) hh)

include h hh hr in
theorem chi_ch (x y : Γ) :
    χ (x ⋆ x ⋆ y) = χ x * χ (x ⋆ y) + χ x * χ (x ⋆ y) - χ x * χ x * χ y := by
  change half * T (x ⋆ x ⋆ y) = _
  rw [trace_ch h hh, hr x]
  unfold chiOf
  exact lin_comb (by ring_eq) (lc_add lc_zero (-(half*T x*T (x ⋆ y))) hh)

include h hh hr in
theorem chi_ch_right (x y : Γ) :
    χ (x ⋆ (y ⋆ y)) = χ y * χ (x ⋆ y) + χ y * χ (x ⋆ y) - χ y * χ y * χ x := by
  have cc (a b : Γ) : χ (a ⋆ b) = χ (b ⋆ a) := congrArg (half * ·) (h.central a b)
  rw [cc x (y ⋆ y), chi_ch h hh hr, cc y x]

include h hh in
theorem chi_procesi (x y z : Γ) :
    (1+1+1+1) * χ x * χ y * χ z + χ (x ⋆ y ⋆ z) + χ (x ⋆ z ⋆ y)
      = (1+1) * (χ (x ⋆ y) * χ z + χ (x ⋆ z) * χ y + χ (y ⋆ z) * χ x) := by
  unfold chiOf
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero half (h.procesi x y z))
    (half * ((half+half+1)*T x*T y*T z -
      (T (x ⋆ y)*T z + T (x ⋆ z)*T y + T (y ⋆ z)*T x))) hh)

include h hh hr in
/-- The square of the half-trace is multiplicative. This alone would not
    distinguish the two signs; the next theorem uses the second recurrence. -/
theorem chi_mul_square (x y : Γ) :
    χ (x ⋆ y) * χ (x ⋆ y) = χ x * χ x * (χ y * χ y) := by
  have p := chi_procesi h hh x y (x ⋆ y)
  have e1 : x ⋆ (x ⋆ y) ⋆ y = x ⋆ x ⋆ (y ⋆ y) := by
    rw [← G.mul_assoc x x y, G.mul_assoc (x ⋆ x) y y]
  have e2 : x ⋆ (x ⋆ y) = x ⋆ x ⋆ y := (G.mul_assoc _ _ _).symm
  have e3 : χ (y ⋆ (x ⋆ y)) = χ (x ⋆ (y ⋆ y)) := by
    unfold chiOf
    rw [h.central y (x ⋆ y), G.mul_assoc]
  rw [chi_square hh hr (x ⋆ y), e1, e2, e3, chi_ch h hh hr x (y ⋆ y),
    chi_ch h hh hr x y, chi_ch_right h hh hr x y, chi_square hh hr y] at p
  exact lin_comb (by ring_eq) (lc_add lc_zero (-1) p)

include h hh hr in
theorem chi_ne_zero (F : FieldLaw K) (x : Γ) : χ x ≠ 0 := by
  intro z
  have p := chi_mul_square h hh hr x (G.inv x)
  rw [G.mul_inv, chi_one h hh, z] at p
  exact F.one_ne_zero (lin_comb (by ring_eq) (lc_add lc_zero 1 p))

include h hh hr in
/-- Repeated-root pseudocharacters are exactly twice a character over an odd
    field. The square comparison at (x*x,y) rules out the spurious sign. -/
theorem repeated_character (F : FieldLaw K) : Character G χ := by
  refine ⟨chi_one h hh, ?_⟩
  intro x y
  have p1 := chi_mul_square h hh hr x y
  have p2 := chi_mul_square h hh hr (x ⋆ x) y
  rw [chi_ch h hh hr x y, chi_square hh hr x] at p2
  have two : (1+1 : K) * half = 1 := lin_comb (by ring_eq) (lc_add lc_zero 1 hh)
  have ntwo := F.ne_zero_of_unit two
  have nx := chi_ne_zero h hh hr F x
  have ny := chi_ne_zero h hh hr F y
  have nz : (1+1)*(1+1)*χ x*χ x*χ x*χ y ≠ 0 :=
    F.mul_ne_zero (F.mul_ne_zero (F.mul_ne_zero (F.mul_ne_zero (F.mul_ne_zero ntwo ntwo) nx) nx) nx) ny
  have z : ((1+1)*(1+1)*χ x*χ x*χ x*χ y) * (χ (x ⋆ y) - χ x*χ y) = 0 :=
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) p2) ((1+1)*(1+1)*χ x*χ x) p1)
  exact lin_comb (by ring_eq) (lc_add lc_zero 1 (F.cancel_zero nz z))

include h hh hr in
theorem pseudochar_rep_repeated (F : FieldLaw K) :
    TraceRep G T (fun x => diag (χ x) (χ x)) :=
  diag_rep (repeated_character h hh hr F) (repeated_character h hh hr F)
    (fun x => (trace_eq_two_chi (T := T) hh x).symm)

end RepeatedRoot

section MatrixBasis
variable {K : Type} [CommRing K]
local infixl:70 " ⬝ " => M2.mul

/-- Actual simultaneous conjugacy by an invertible matrix, not just trace
    equality. Inverses are carried as witnesses. -/
def Conjugate {Γ : Type} (A B : Γ → M2 K) : Prop :=
  ∃ P Q : M2 K, P ⬝ Q = M2.one ∧ Q ⬝ P = M2.one ∧ ∀ x, A x ⬝ P = P ⬝ B x

theorem conjugate_trans {Γ : Type} {A B C : Γ → M2 K}
    (hAB : Conjugate A B) (hBC : Conjugate B C) : Conjugate A C := by
  obtain ⟨P,Q,hPQ,hQP,hA⟩ := hAB
  obtain ⟨U,V,hUV,hVU,hB⟩ := hBC
  refine ⟨P ⬝ U, V ⬝ Q, GL2.mul_inv_witness csrOfRing hPQ hUV,
    GL2.mul_inv_witness csrOfRing hVU hQP, ?_⟩
  intro x
  rw [← M2.mul_assoc csrOfRing, hA, M2.mul_assoc csrOfRing, hB, ← M2.mul_assoc csrOfRing]

theorem conjugate_symm {Γ : Type} {A B : Γ → M2 K}
    (hAB : Conjugate A B) : Conjugate B A := by
  obtain ⟨P,Q,hPQ,hQP,hA⟩ := hAB
  refine ⟨Q,P,hQP,hPQ,?_⟩
  intro x
  have e := congrArg (fun M => (Q ⬝ M) ⬝ Q) (hA x)
  rw [← M2.mul_assoc csrOfRing Q P (B x), hQP, M2.one_mul csrOfRing,
      M2.mul_assoc csrOfRing Q (A x ⬝ P) Q,
      M2.mul_assoc csrOfRing (A x) P Q, hPQ, M2.mul_one csrOfRing] at e
  exact e.symm

/-- Change-of-basis matrix inverse on the left. -/
def inBasis {Γ : Type} (A : Γ → M2 K) (P Q : M2 K) (x : Γ) : M2 K :=
  Q ⬝ (A x ⬝ P)

theorem basis_conjugate {Γ : Type} (A : Γ → M2 K) (P Q : M2 K)
    (hPQ : P ⬝ Q = M2.one) (hQP : Q ⬝ P = M2.one) :
    Conjugate A (inBasis A P Q) := by
  refine ⟨P,Q,hPQ,hQP,?_⟩
  intro x
  unfold inBasis
  rw [← M2.mul_assoc csrOfRing, hPQ, M2.one_mul csrOfRing]

theorem inBasis_rep {Γ : Type} {G : Grp Γ} {T : Γ → K} {A : Γ → M2 K}
    (hA : TraceRep G T A) (P Q : M2 K)
    (hPQ : P ⬝ Q = M2.one) (hQP : Q ⬝ P = M2.one) :
    TraceRep G T (inBasis A P Q) := by
  refine ⟨?_, ?_, ?_⟩
  · unfold inBasis
    rw [hA.one, M2.one_mul csrOfRing, hQP]
  · intro x y
    unfold inBasis
    rw [hA.mul, M2.mul_assoc csrOfRing (A x) (A y) P]
    symm
    calc (Q ⬝ (A x ⬝ P)) ⬝ (Q ⬝ (A y ⬝ P))
      = Q ⬝ ((A x ⬝ P) ⬝ (Q ⬝ (A y ⬝ P))) := M2.mul_assoc csrOfRing _ _ _
      _ = Q ⬝ (A x ⬝ (P ⬝ (Q ⬝ (A y ⬝ P)))) := by rw [M2.mul_assoc csrOfRing (A x)]
      _ = Q ⬝ (A x ⬝ (A y ⬝ P)) := by
        rw [← M2.mul_assoc csrOfRing P Q, hPQ, M2.one_mul csrOfRing]
  · intro x
    unfold inBasis
    rw [M2.trace_mul_comm csrOfRing Q, M2.mul_assoc csrOfRing, hPQ, M2.mul_one csrOfRing, hA.trace]

theorem determinant_rep {Γ : Type} {G : Grp Γ} {T : Γ → K} {A : Γ → M2 K}
    (hA : TraceRep G T A) {half : K} (hh : half + half = 1) (x : Γ) :
    determinant (A x) = detOf G T half x := by
  have d := det_trace_sq (A x)
  rw [hA.trace, ← hA.mul, hA.trace] at d
  unfold detOf
  exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero half d) (-(determinant (A x))) hh)

theorem diff_ne_zero (_F : FieldLaw K) {a b : K} (hn : a ≠ b) : a - b ≠ 0 := by
  intro h
  exact hn (lin_comb (by ring_eq) (lc_add lc_zero 1 h))

theorem eq_of_diff_zero {a b : K} (h : a - b = 0) : a = b :=
  lin_comb (by ring_eq) (lc_add lc_zero 1 h)

/-- Diagonalize one matrix whose characteristic polynomial has distinct roots
    in the field. Both non-diagonal cases use explicit eigenvector columns;
    the diagonal case needs only a possible swap. -/
theorem diagonalize [DecidableEq K] (F : FieldLaw K) (A : M2 K) {lam mu : K}
    (hs : lam + mu = M2.trace A) (hp : determinant A = lam * mu) (hn : lam ≠ mu) :
    ∃ P Q : M2 K, P ⬝ Q = M2.one ∧ Q ⬝ P = M2.one ∧
      A ⬝ P = P ⬝ diag lam mu := by
  have hm := diff_ne_zero F (Ne.symm hn)
  have hl := diff_ne_zero F hn
  have hs' : lam + mu = A.a + A.d := hs
  have hp' : A.a * A.d - A.b * A.c = lam * mu := hp
  by_cases hb : A.b = 0
  · by_cases hc : A.c = 0
    · have root : (A.a - lam)*(A.a - mu) = 0 := by
        exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add (lc_add lc_zero (-1) hp')
          (-A.a) hs') (-A.c) hb) 0 hc)
      by_cases ha : A.a = lam
      · have hd : A.d = mu := lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) hs') (-1) ha)
        have e : A = diag lam mu := by
          cases A
          simp only [diag, M2.mk.injEq]
          exact ⟨ha,hb,hc,hd⟩
        refine ⟨M2.one,M2.one,M2.one_mul csrOfRing _,M2.one_mul csrOfRing _,?_⟩
        rw [e, M2.mul_one csrOfRing, M2.one_mul csrOfRing]
      · have ha' := eq_of_diff_zero (F.cancel_zero (diff_ne_zero F ha) root)
        have hd : A.d = lam := lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) hs') (-1) ha')
        let P : M2 K := ⟨0,1,1,0⟩
        have inv : P ⬝ P = M2.one := by
          simp only [P,M2.mul,M2.one,M2.mk.injEq]
          refine ⟨?_,?_,?_,?_⟩ <;> ring_eq
        refine ⟨P,P,inv,inv,?_⟩
        simp only [P, M2.mul, diag, M2.mk.injEq, ha', hb, hc, hd]
        refine ⟨?_,?_,?_,?_⟩ <;> ring_eq
    · let P : M2 K := ⟨lam-A.d,mu-A.d,A.c,A.c⟩
      have detP : determinant P = A.c*(lam-mu) := by
        simp only [P,determinant]; ring_eq
      obtain ⟨Q,hPQ,hQP⟩ := matrix_inverse_of_det F P (by rw [detP]; exact F.mul_ne_zero hc hl)
      refine ⟨P,Q,hPQ,hQP,?_⟩
      simp only [P, M2.mul, diag, M2.mk.injEq]
      refine ⟨?_,?_,?_,?_⟩
      · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) hp') (-lam) hs')
      · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) hp') (-mu) hs')
      · ring_eq
      · ring_eq
  · let P : M2 K := ⟨A.b,A.b,lam-A.a,mu-A.a⟩
    have detP : determinant P = A.b*(mu-lam) := by
      simp only [P,determinant]; ring_eq
    obtain ⟨Q,hPQ,hQP⟩ := matrix_inverse_of_det F P (by rw [detP]; exact F.mul_ne_zero hb hm)
    refine ⟨P,Q,hPQ,hQP,?_⟩
    simp only [P, M2.mul, diag, M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩
    · ring_eq
    · ring_eq
    · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) hp') (-lam) hs')
    · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) hp') (-mu) hs')

end MatrixBasis

section SplitUniqueness
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K}
  {g : Γ} {lam mu κ half : K}
local infixl:70 " ⬝ " => M2.mul

theorem split_distinct (F : FieldLaw K) (hk : κ * (lam - mu) = 1) : lam ≠ mu := by
  intro e
  have z : (1 : K) = 0 := lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) hk) κ e)
  exact F.one_ne_zero z

theorem rep_diagonalize [DecidableEq K] (F : FieldLaw K) {A : Γ → M2 K}
    (hA : TraceRep G T A) (hs : lam + mu = T g)
    (hp : lam*mu + lam*mu = T g*T g - T (G.mul g g)) (hh : half+half=1)
    (hk : κ*(lam-mu)=1) :
    ∃ P Q : M2 K, P ⬝ Q = M2.one ∧ Q ⬝ P = M2.one ∧
      inBasis A P Q g = diag lam mu := by
  have det : determinant (A g) = lam*mu := by
    rw [determinant_rep hA hh, detOf]
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-half) hp) (lam*mu) hh)
  have sum : lam+mu = M2.trace (A g) := hs.trans (hA.trace g).symm
  obtain ⟨P,Q,hPQ,hQP,hg⟩ := diagonalize F (A g) sum det (split_distinct F hk)
  refine ⟨P,Q,hPQ,hQP,?_⟩
  unfold inBasis
  rw [hg, ← M2.mul_assoc csrOfRing, hQP, M2.one_mul csrOfRing]

/-- The trace-defined coordinate is literally the first diagonal entry once
    the represented splitting element is diagonal. -/
theorem aF_of_diagonal {A : Γ → M2 K} (hA : TraceRep G T A)
    (h : Trace2 G T) (hsum : lam+mu=T g)
    (hprod : lam*mu+lam*mu=T g*T g-T (G.mul g g)) (hh : half+half=1)
    (hk : κ*(lam-mu)=1) (hg : A g = diag lam mu) (x : Γ) :
    aF G T g mu κ x = (A x).a := by
  rw [aF_eq h.one h.central h.procesi hsum hprod hh hk,
    ← hA.trace (G.mul g x), hA.mul, hg, ← hA.trace x]
  simp only [M2.trace, M2.mul, diag]
  exact lin_comb (by ring_eq) (lc_add lc_zero (A x).a hk)

/-- The trace pairing in that basis is exactly the product of the two
    off-diagonal entries. -/
theorem BF_of_diagonal {A : Γ → M2 K} (hA : TraceRep G T A)
    (hk : κ*(lam-mu)=1) (hg : A g = diag lam mu) (x y : Γ) :
    BF G T g lam mu κ x y = (A x).b * (A y).c := by
  simp only [BF, pr, fmul, smulL, idem, sing, List.nil_append, List.cons_append,
    List.append_nil, tr, G.one_mul, G.mul_one, ← hA.trace, hA.mul, hg,
    M2.trace, M2.mul, diag]
  exact lin_comb (by ring_eq) (lc_add lc_zero ((κ*(lam-mu)+1)*(A x).b*(A y).c) hk)

theorem rho_unique_normalized [DecidableEq K] (F : FieldLaw K)
    {A : Γ → M2 K} (hA : TraceRep G T A) (h : Trace2 G T)
    (hs : lam+mu=T g) (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1)
    (hg : A g = diag lam mu)
    {x₀ y₀ : Γ} {uinv : K} (hu : BF G T g lam mu κ x₀ y₀ * uinv = 1) :
    Conjugate A (rho G T g x₀ y₀ lam mu κ uinv) := by
  have a x := aF_of_diagonal hA h hs hp hh hk hg x
  have b x y := BF_of_diagonal hA hk hg x y
  have unit : (A x₀).b * (A y₀).c * uinv = 1 := (congrArg (· * uinv) (b x₀ y₀)).symm.trans hu
  have nz : (A y₀).c ≠ 0 := by
    intro z
    rw [z, Semiring.mul_zero, Semiring.zero_mul] at unit
    exact F.one_ne_zero unit.symm
  obtain ⟨s, hsu⟩ := F.inv _ nz
  let P := diag (1 : K) (A y₀).c
  let Q := diag (1 : K) s
  have inv1 : P ⬝ Q = M2.one := by
    simp only [P,Q,diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 hsu)
  have inv2 : Q ⬝ P = M2.one := by
    simp only [P,Q,diag,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> first | ring_eq | exact lin_comb (by ring_eq) (lc_add lc_zero 1 hsu)
  refine ⟨P,Q,inv1,inv2,?_⟩
  intro x
  simp only [P,diag,M2.mul,M2.mk.injEq,rho,a,b,← hA.trace x,M2.trace]
  refine ⟨?_,?_,?_,?_⟩
  · ring_eq
  · ring_eq
  · exact lin_comb (by ring_eq) (lc_add lc_zero (-(A x).c) unit)
  · ring_eq

/-- Uniqueness without a semisimplicity assumption in the split nonzero
    pairing branch: every representation of the given trace is conjugate to
    the explicit reconstruction. -/
theorem pseudochar_rep_unique [DecidableEq K] (F : FieldLaw K)
    {A : Γ → M2 K} (hA : TraceRep G T A) (h : Trace2 G T)
    (hs : lam+mu=T g) (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1)
    {x₀ y₀ : Γ} {uinv : K} (hu : BF G T g lam mu κ x₀ y₀ * uinv = 1) :
    Conjugate A (rho G T g x₀ y₀ lam mu κ uinv) := by
  obtain ⟨P,Q,hPQ,hQP,hg⟩ := rep_diagonalize F hA hs hp hh hk
  exact conjugate_trans (basis_conjugate A P Q hPQ hQP)
    (rho_unique_normalized F (inBasis_rep hA P Q hPQ hQP) h hs hp hh hk hg hu)

end SplitUniqueness

section Semisimplicity
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K} {A : Γ → M2 K}
local infixl:70 " ⬝ " => M2.mul

/-- In dimension two, irreducible means no basis exhibits an invariant line.
    An upper or lower triangular family exhibits such a line. -/
def Irreducible2 (A : Γ → M2 K) : Prop :=
  ∀ P Q : M2 K, P ⬝ Q = M2.one → Q ⬝ P = M2.one →
    (¬ ∀ x, (inBasis A P Q x).b = 0) ∧ (¬ ∀ x, (inBasis A P Q x).c = 0)

/-- Semisimple in dimension two: irreducible over the coefficient field, or
    conjugate to a direct sum of two one-dimensional representations. -/
def Semisimple2 (G : Grp Γ) (A : Γ → M2 K) : Prop :=
  Irreducible2 A ∨ ∃ a d : Γ → K, Character G a ∧ Character G d ∧
    Conjugate A (fun x => diag (a x) (d x))

theorem scalar_diag_self_basis (A : Γ → M2 K) (x : Γ) :
    inBasis A M2.one M2.one x = A x := by
  unfold inBasis
  rw [M2.mul_one csrOfRing, M2.one_mul csrOfRing]

theorem conjugate_trace {B : Γ → M2 K} (hAB : Conjugate A B) (x : Γ) :
    M2.trace (A x) = M2.trace (B x) := by
  obtain ⟨P,Q,hPQ,hQP,hx⟩ := hAB
  have e : Q ⬝ (A x ⬝ P) = B x := by
    rw [hx, ← M2.mul_assoc csrOfRing, hQP, M2.one_mul csrOfRing]
  have t := congrArg M2.trace e
  rw [M2.trace_mul_comm csrOfRing Q, M2.mul_assoc csrOfRing, hPQ, M2.mul_one csrOfRing] at t
  exact t

theorem conjugate_diag_swap (a d : Γ → K) :
    Conjugate (fun x => diag (a x) (d x)) (fun x => diag (d x) (a x)) := by
  let P : M2 K := ⟨0,1,1,0⟩
  have inv : P ⬝ P = M2.one := by
    simp only [P,M2.mul,M2.one,M2.mk.injEq]
    refine ⟨?_,?_,?_,?_⟩ <;> ring_eq
  refine ⟨P,P,inv,inv,?_⟩
  intro x
  simp only [P,M2.mul,diag,M2.mk.injEq]
  refine ⟨?_,?_,?_,?_⟩ <;> ring_eq

theorem conjugate_refl (A : Γ → M2 K) : Conjugate A A := by
  refine ⟨M2.one,M2.one,M2.one_mul csrOfRing _,M2.one_mul csrOfRing _,?_⟩
  intro x
  rw [M2.mul_one csrOfRing,M2.one_mul csrOfRing]

theorem conj_of_eq {B : Γ → M2 K} (h : ∀ x, A x = B x) : Conjugate A B := by
  have e : A = B := funext h
  rw [e]
  exact conjugate_refl B

variable {g : Γ} {lam mu κ half : K}

/-- The zero pairing excludes irreducibility, constructively, even for an
    infinite group. No decidability of an existential over Γ is assumed. -/
theorem split_zero_not_irreducible [DecidableEq K] (F : FieldLaw K)
    (hA : TraceRep G T A) (hs : lam+mu=T g)
    (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g)) (hh : half+half=1)
    (hk : κ*(lam-mu)=1) (hz : ∀ x y, BF G T g lam mu κ x y = 0) :
    ¬ Irreducible2 A := by
  intro irr
  obtain ⟨P,Q,hPQ,hQP,hg⟩ := rep_diagonalize F hA hs hp hh hk
  let B := inBasis A P Q
  have hB : TraceRep G T B := inBasis_rep hA P Q hPQ hQP
  have prod (x y : Γ) : (B x).b*(B y).c=0 := (BF_of_diagonal hB hk hg x y).symm.trans (hz x y)
  have ni := irr P Q hPQ hQP
  apply ni.1
  intro x
  by_cases hx : (B x).b = 0
  · exact hx
  · exact False.elim (ni.2 (fun y => F.cancel_zero hx (prod x y)))

theorem diag_sum_normalize [DecidableEq K] (F : FieldLaw K) {a d : Γ → K}
    (ha : Character G a) (hd : Character G d) (ht : ∀ x, a x+d x=T x)
    (hs : lam+mu=T g) (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g))
    (hh : half+half=1) :
    (a g = lam ∧ d g = mu) ∨ (a g = mu ∧ d g = lam) := by
  have hR := diag_rep ha hd ht
  have det := determinant_rep hR hh g
  have e : a g*d g = lam*mu := by
    have ad : determinant (diag (a g) (d g)) = a g*d g := by
      simp only [determinant,diag]; ring_eq
    change determinant (diag (a g) (d g)) = detOf G T half g at det
    rw [ad, detOf] at det
    exact lin_comb (by ring_eq) (lc_add (lc_add (lc_add lc_zero 1 det) (-half) hp) (lam*mu) hh)
  have sum : a g+d g=lam+mu := (ht g).trans hs.symm
  have root : (a g-lam)*(a g-mu)=0 :=
    lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) e) (a g) sum)
  by_cases eq : a g=lam
  · exact Or.inl ⟨eq, lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 sum) (-1) eq)⟩
  · have eq' := eq_of_diff_zero (F.cancel_zero (diff_ne_zero F eq) root)
    exact Or.inr ⟨eq', lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 sum) (-1) eq')⟩

theorem diag_sum_unique_split_ordered {a d : Γ → K}
    (ha : Character G a) (hd : Character G d) (ht : ∀ x, a x+d x=T x)
    (h : Trace2 G T) (hs : lam+mu=T g)
    (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1) (hla : a g=lam) (hmd : d g=mu) :
    ∀ x, diag (a x) (d x) = diag (aF G T g mu κ x) (T x-aF G T g mu κ x) := by
  have hg : diag (a g) (d g) = diag lam mu := by rw [hla,hmd]
  intro x
  have e : aF G T g mu κ x = a x := aF_of_diagonal (diag_rep ha hd ht) h hs hp hh hk hg x
  rw [e, ← ht x]
  simp only [diag,M2.mk.injEq]
  refine ⟨True.intro,True.intro,True.intro,?_⟩
  ring_eq

theorem split_reducible_unique [DecidableEq K] (F : FieldLaw K)
    (hA : TraceRep G T A) (hS : Semisimple2 G A) (h : Trace2 G T)
    (hs : lam+mu=T g) (hp : lam*mu+lam*mu=T g*T g-T (G.mul g g))
    (hh : half+half=1) (hk : κ*(lam-mu)=1) (hz : ∀ x y, BF G T g lam mu κ x y=0) :
    Conjugate A (fun x => diag (aF G T g mu κ x) (T x-aF G T g mu κ x)) := by
  cases hS with
  | inl irr => exact False.elim (split_zero_not_irreducible F hA hs hp hh hk hz irr)
  | inr red =>
    obtain ⟨a,d,ha,hd,hAD⟩ := red
    have ht (x : Γ) : a x+d x=T x := (conjugate_trace hAD x).symm.trans (hA.trace x)
    cases diag_sum_normalize F ha hd ht hs hp hh with
    | inl normal =>
      exact conjugate_trans hAD (conj_of_eq (diag_sum_unique_split_ordered ha hd ht h hs hp hh hk normal.1 normal.2))
    | inr swapped =>
      have ht' (x : Γ) : d x+a x=T x := (Semiring.add_comm _ _).trans (ht x)
      exact conjugate_trans (conjugate_trans hAD (conjugate_diag_swap a d))
        (conj_of_eq (diag_sum_unique_split_ordered hd ha ht' h hs hp hh hk swapped.2 swapped.1))

end Semisimplicity

section RepeatedUniqueness
variable {Γ K : Type} [CommRing K] {G : Grp Γ} {T : Γ → K} {A : Γ → M2 K}
  (h : Trace2 G T) {half : K} (hh : half+half=1)
  (hr : ∀ x, detOf G T half x = chiOf T half x * chiOf T half x)
local notation "χ" => chiOf T half
local infixl:70 " ⬝ " => M2.mul

include h hh hr in
/-- In the repeated-root case a nonzero upper-right entry gives an explicit
    Jordan basis. The trace of its product with each other element forces the
    opposite off-diagonal entry to vanish. Thus irreducibility is impossible. -/
theorem repeated_not_irreducible [DecidableEq K] (F : FieldLaw K) (hA : TraceRep G T A) :
    ¬ Irreducible2 A := by
  intro irr
  have ch := repeated_character h hh hr F
  have ii := irr M2.one M2.one (M2.one_mul csrOfRing _) (M2.one_mul csrOfRing _)
  apply ii.1
  intro g
  rw [scalar_diag_self_basis]
  by_cases hb : (A g).b = 0
  · exact hb
  · let P : M2 K := ⟨(A g).b,0,χ g-(A g).a,1⟩
    let J : M2 K := ⟨χ g,1,0,χ g⟩
    have detP : determinant P = (A g).b := by
      simp only [P,determinant]; ring_eq
    obtain ⟨Q,hPQ,hQP⟩ := matrix_inverse_of_det F P (by rw [detP]; exact hb)
    have t : (A g).a+(A g).d=χ g+χ g :=
      (hA.trace g).trans (trace_eq_two_chi (T := T) hh g)
    have d : (A g).a*(A g).d-(A g).b*(A g).c=χ g*χ g :=
      (determinant_rep hA hh g).trans (hr g)
    have j : A g ⬝ P = P ⬝ J := by
      simp only [P,J,M2.mul,M2.mk.injEq]
      refine ⟨?_,?_,?_,?_⟩
      · ring_eq
      · ring_eq
      · exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) d) (χ g) t)
      · exact lin_comb (by ring_eq) (lc_add lc_zero 1 t)
    let B := inBasis A P Q
    have hB := inBasis_rep hA P Q hPQ hQP
    have hg : B g = J := by
      unfold B inBasis
      rw [j, ← M2.mul_assoc csrOfRing, hQP, M2.one_mul csrOfRing]
    exfalso
    apply (irr P Q hPQ hQP).2
    intro x
    change (B x).c = 0
    have p : M2.trace (B g ⬝ B x) = T (G.mul g x) :=
      (congrArg M2.trace (hB.mul g x)).symm.trans (hB.trace _)
    rw [hg, trace_eq_two_chi (T := T) hh (G.mul g x), ch.mul] at p
    have t' : (B x).a+(B x).d=χ x+χ x :=
      (hB.trace x).trans (trace_eq_two_chi (T := T) hh x)
    simp only [J,M2.mul,M2.trace] at p
    exact lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 p) (-χ g) t')

include h hh hr in
theorem repeated_unique [DecidableEq K] (F : FieldLaw K) (hA : TraceRep G T A)
    (hS : Semisimple2 G A) : Conjugate A (fun x => diag (χ x) (χ x)) := by
  cases hS with
  | inl irr => exact False.elim (repeated_not_irreducible h hh hr F hA irr)
  | inr red =>
    obtain ⟨a,d,ha,hd,hAD⟩ := red
    have ht (x : Γ) : a x+d x=T x := (conjugate_trace hAD x).symm.trans (hA.trace x)
    have hD := diag_rep ha hd ht
    apply conjugate_trans hAD
    apply conj_of_eq
    intro x
    have sum : a x+d x=χ x+χ x := (ht x).trans (trace_eq_two_chi (T := T) hh x)
    have det : a x*d x=χ x*χ x := by
      have t := (determinant_rep hD hh x).trans (hr x)
      change determinant (diag (a x) (d x)) = _ at t
      simp only [determinant,diag] at t
      exact lin_comb (by ring_eq) (lc_add lc_zero 1 t)
    have sq : (a x-χ x)*(a x-χ x)=0 :=
      lin_comb (by ring_eq) (lc_add (lc_add lc_zero (-1) det) (a x) sum)
    have ae : a x=χ x := by
      by_cases eq : a x=χ x
      · exact eq
      · exact eq_of_diff_zero (F.cancel_zero (diff_ne_zero F eq) sq)
    have de : d x=χ x :=
      lin_comb (by ring_eq) (lc_add (lc_add lc_zero 1 sum) (-1) ae)
    rw [ae,de]

end RepeatedUniqueness

end Oracles.PseudocharRep
