import LanglandsOracles.FinitePseudochar

/-! Small, exact controls for all reconstruction branches. The general
    theorem is applied to the certified trace, not replaced by a search. -/
namespace Oracles.PseudocharRep.Controls
open Lean.Grind RingNorm
open Oracles.PseudocharRep

private theorem finRange_nodup (n : Nat) : (List.finRange n).Nodup := by
  induction n with
  | zero => exact List.nodup_nil
  | succ n ih =>
    rw [List.finRange_succ]
    refine List.nodup_cons.mpr ⟨?_,nodup_map_injective Fin.succ (fun a b e => Fin.succ_inj.mp e) ih⟩
    intro h
    obtain ⟨a,_,eq⟩ := List.mem_map.mp h
    have v := congrArg Fin.val eq
    change a.val+1=0 at v
    omega

def finCarrier (n : Nat) : FiniteCarrier (Fin n) :=
  ⟨List.finRange n,finRange_nodup n,List.mem_finRange⟩

theorem field3 : FieldLaw (Fin 3) := ⟨by decide,fin3_inverses⟩

def cyclic (n : Nat) [NeZero n] : Grp (Fin n) where
  mul := (·+·)
  one := 0
  inv x := -x
  mul_assoc := Semiring.add_assoc
  one_mul := zero_add'
  mul_one := Semiring.add_zero
  inv_mul := Ring.neg_add_cancel

def splitTrace (i : Fin 2) : Fin 3 := if i=0 then 2 else 0
def scalarTrace (_ : Fin 3) : Fin 3 := 2
def nonsplitTrace (i : Fin 4) : Fin 3 := if i=0 then 2 else if i=2 then 1 else 0

theorem splitTrace2 : Trace2 (cyclic 2) splitTrace := ⟨by decide,by decide,by decide⟩
theorem scalarTrace2 : Trace2 (cyclic 3) scalarTrace := ⟨by decide,by decide,by decide⟩
theorem nonsplitTrace2 : Trace2 (cyclic 4) nonsplitTrace := ⟨by decide,by decide,by decide +kernel⟩

/-- D8 (twist 0) and Q8 (twist 2), represented by i^a j^b, 0≤a<4,
    0≤b<2, with j i j⁻¹=i⁻¹ and j²=i^twist. -/
def eightMul (twist : Nat) (x y : Fin 8) : Fin 8 :=
  let a := (x.val%4 + (if x.val<4 then y.val%4 else (4-y.val%4)%4) +
    (if x.val≥4 ∧ y.val≥4 then twist else 0))%4
  let b := ((x.val/4+y.val/4)%2)*4
  ⟨(a+b)%8,Nat.mod_lt _ (by decide)⟩

def eightInv (twist : Nat) (x : Fin 8) : Fin 8 :=
  let a := if x.val<4 then (4-x.val)%4 else (x.val%4+twist)%4+4
  ⟨a%8,Nat.mod_lt _ (by decide)⟩

def dihedral : Grp (Fin 8) where
  mul := eightMul 0
  one := 0
  inv := eightInv 0
  mul_assoc := by decide +kernel
  one_mul := by decide
  mul_one := by decide
  inv_mul := by decide

def quaternion : Grp (Fin 8) where
  mul := eightMul 2
  one := 0
  inv := eightInv 2
  mul_assoc := by decide +kernel
  one_mul := by decide
  mul_one := by decide
  inv_mul := by decide

def eightTrace (x : Fin 8) : Fin 3 := if x=0 then 2 else if x=2 then 1 else 0

theorem dihedralTrace2 : Trace2 dihedral eightTrace := ⟨by decide,by decide,by decide +kernel⟩
theorem quaternionTrace2 : Trace2 quaternion eightTrace := ⟨by decide,by decide,by decide +kernel⟩

abbrev F9 := Quad (Fin 3) (2 : Fin 3)
def lift9 (x : Fin 3) : F9 := Quad.lift x
def θ : F9 := ⟨0,1⟩

theorem nonsquare2 : ∀ x : Fin 3, x*x≠2 := by decide
theorem field9 : FieldLaw F9 := Quad.fieldLaw field3 nonsquare2

def elems9 : List F9 := (List.finRange 3).flatMap fun a => (List.finRange 3).map fun b => ⟨a,b⟩

def carrier9 : FiniteCarrier F9 where
  elems := elems9
  nodup := by decide +kernel
  complete := by
    intro x
    cases x with
    | mk a b =>
      have h : ∀ a b : Fin 3, (⟨a,b⟩ : F9)∈elems9 := by decide +kernel
      exact h a b

/-- Five branch controls: the discriminant and pairing are distinguished
    explicitly, including the nonsplit absolutely irreducible example. -/
theorem split_zero_control :
    discr (cyclic 2) splitTrace (2 : Fin 3) 1 = 1 ∧
    ∀ x y : Fin 2, BF (cyclic 2) splitTrace 1 1 2 2 x y=0 := by decide +kernel

theorem split_nonzero_control :
    discr dihedral eightTrace (2 : Fin 3) 4=1 ∧
    BF dihedral eightTrace 4 1 2 2 1 1≠0 := by decide +kernel

theorem repeated_control : ∀ x : Fin 3, discr (cyclic 3) scalarTrace (2 : Fin 3) x=0 := by
  decide +kernel

theorem nonsplit_zero_control :
    discr (cyclic 4) nonsplitTrace (2 : Fin 3) 1=2 ∧
    ∀ x y : Fin 4, BF (cyclic 4) (fun x => lift9 (nonsplitTrace x)) 1 θ (-θ) θ x y=0 := by
  decide +kernel

theorem nonsplit_nonzero_control :
    (∀ x : Fin 8, discr quaternion eightTrace (2 : Fin 3) x=0 ∨
      discr quaternion eightTrace (2 : Fin 3) x=2) ∧
    discr quaternion eightTrace (2 : Fin 3) 1=2 ∧
    BF quaternion (fun x => lift9 (eightTrace x)) 1 θ (-θ) θ 4 4≠0 := by decide +kernel

theorem split_zero_instance : UniqueRealization (cyclic 2) splitTrace :=
  pseudochar_finite_group_field field3 (finCarrier 3) (finCarrier 2) splitTrace2 (by decide : (2 : Fin 3)+2=1)
theorem split_nonzero_instance : UniqueRealization dihedral eightTrace :=
  pseudochar_finite_group_field field3 (finCarrier 3) (finCarrier 8) dihedralTrace2 (by decide : (2 : Fin 3)+2=1)
theorem repeated_instance : UniqueRealization (cyclic 3) scalarTrace :=
  pseudochar_finite_group_field field3 (finCarrier 3) (finCarrier 3) scalarTrace2 (by decide : (2 : Fin 3)+2=1)
theorem nonsplit_zero_instance : UniqueRealization (cyclic 4) nonsplitTrace :=
  pseudochar_finite_group_field field3 (finCarrier 3) (finCarrier 4) nonsplitTrace2 (by decide : (2 : Fin 3)+2=1)
theorem nonsplit_nonzero_instance : UniqueRealization quaternion eightTrace :=
  pseudochar_finite_group_field field3 (finCarrier 3) (finCarrier 8) quaternionTrace2 (by decide : (2 : Fin 3)+2=1)

/-- The top-level theorem is not restricted to prime fields. Base-change the
    same trace to F9, and use actual enumeration of F9. -/
theorem nonprime_field_instance :
    UniqueRealization (cyclic 4) (fun x => lift9 (nonsplitTrace x)) :=
  pseudochar_finite_group_field field9 carrier9 (finCarrier 4) (lift_trace nonsplitTrace2)
    (lift_half (δ := (2 : Fin 3)) (by decide : (2 : Fin 3)+2=1))

/-- The repeated-root hypothesis cannot imply uniqueness of *all*
    representations. On C3 the nontrivial unipotent extension has exactly
    the same trace as the trivial sum, but is not conjugate to it. -/
def scalarRep (_ : Fin 3) : M2 (Fin 3) := M2.one
def unipotentRep (x : Fin 3) : M2 (Fin 3) := ⟨1,x,0,1⟩

theorem scalar_same_trace : TraceRep (cyclic 3) scalarTrace scalarRep :=
  ⟨by decide,by decide,by decide⟩
theorem unipotent_same_trace : TraceRep (cyclic 3) scalarTrace unipotentRep :=
  ⟨by decide,by decide,by decide⟩

theorem nonsemisimple_same_trace_control : ¬Conjugate unipotentRep scalarRep := by
  intro h
  obtain ⟨P,Q,hPQ,hQP,inter⟩ := h
  have e := inter (1 : Fin 3)
  change M2.mul (unipotentRep 1) P=M2.mul P M2.one at e
  rw [M2.mul_one csrOfRing] at e
  have t := congrArg (fun a => M2.mul a Q) e
  rw [M2.mul_assoc csrOfRing,hPQ,M2.mul_one csrOfRing] at t
  have no : unipotentRep (1 : Fin 3) ≠ M2.one := by decide
  exact no t

theorem unipotent_not_semisimple : ¬Semisimple2 (cyclic 3) unipotentRep := by
  intro h
  have hh : (2 : Fin 3)+2=1 := by decide
  have hr : ∀ x, detOf (cyclic 3) scalarTrace (2 : Fin 3) x =
    chiOf scalarTrace (2 : Fin 3) x*chiOf scalarTrace (2 : Fin 3) x := by decide +kernel
  have v := repeated_unique scalarTrace2 hh hr field3 unipotent_same_trace h
  have eq : ∀ x : Fin 3, diag (chiOf scalarTrace (2 : Fin 3) x) (chiOf scalarTrace (2 : Fin 3) x)=scalarRep x := by decide
  exact nonsemisimple_same_trace_control (conjugate_trans v (conj_of_eq eq))

end Oracles.PseudocharRep.Controls
