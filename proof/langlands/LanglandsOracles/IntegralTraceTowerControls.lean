import LanglandsOracles.ModularTraceTower
import LanglandsOracles.ProfiniteTraceControls

namespace Oracles.PseudocharRep.Controls
open Lean.Grind

def modTrace (m : Nat) [NeZero m] (x : Fin 8) : Fin m :=
  if x=0 then 2 else if x=2 then -2 else 0

def reduction93 : SquareZeroReduction (Fin 9) (Fin 3) :=
  finSquareZero 3 9 (by decide) (by decide)

def reduction279 : SquareZeroReduction (Fin 27) (Fin 9) :=
  finSquareZero 9 27 (by decide) (by decide)

theorem modTrace3_law : Trace2 dihedral (modTrace 3) := ⟨by decide,by decide,by decide +kernel⟩
theorem modTrace9_law : Trace2 dihedral (modTrace 9) := ⟨by decide,by decide,by decide +kernel⟩
theorem modTrace27_law : Trace2 dihedral (modTrace 27) := ⟨by decide,by decide,by decide +kernel⟩

theorem trace93_compat : ∀ x : Fin 8,reduction93.map.toFun (modTrace 9 x)=modTrace 3 x :=
  by decide

theorem trace279_compat : ∀ x : Fin 8,reduction279.map.toFun (modTrace 27 x)=modTrace 9 x :=
  by decide

def residualWitness : SplitWitness dihedral (modTrace 3) 4 1 1 where
  half := 2
  lam := 1
  mu := 2
  kap := 2
  uinv := 2
  half_eq := by decide
  root_sum := by decide
  root_prod := by decide
  gap_inv := by decide
  pair_inv := by decide +kernel

def lift9Witness : reduction93.Lifted (T := modTrace 9) residualWitness :=
  reduction93.liftWitness residualWitness trace93_compat

def lift27Witness : reduction279.Lifted (T := modTrace 27) lift9Witness.witness :=
  reduction279.liftWitness lift9Witness.witness trace279_compat

theorem integral_lift9_rep : TraceRep dihedral (modTrace 9) lift9Witness.witness.matrix :=
  lift9Witness.witness.trace_rep modTrace9_law

theorem integral_lift27_rep : TraceRep dihedral (modTrace 27) lift27Witness.witness.matrix :=
  lift27Witness.witness.trace_rep modTrace27_law

/-- Exact matrices reduce, not merely conjugacy classes. The lifted
    witnesses themselves are computed by Newton correction. -/
theorem lifted_matrices_compatible :
    (∀ x : Fin 8,reduction93.map.mapMatrix (lift9Witness.witness.matrix x)=residualWitness.matrix x) ∧
    (∀ x : Fin 8,reduction279.map.mapMatrix (lift27Witness.witness.matrix x)=lift9Witness.witness.matrix x) :=
  by decide +kernel

/-- The nontrivial lifted negative eigenvalue, inverse gap and inverse
    pairing are not obtained by copying the least residual representatives. -/
theorem lifted_values :
    lift9Witness.witness.lam=1 ∧ lift9Witness.witness.mu=8 ∧
    lift9Witness.witness.kap=5 ∧ lift9Witness.witness.uinv=8 ∧
    lift27Witness.witness.mu=26 ∧ lift27Witness.witness.kap=14 ∧
    lift27Witness.witness.uinv=26 := by decide +kernel

/-- An arbitrary nonzero residue-ring element is not a unit. -/
theorem nonunit_control : ¬∃ a : Fin 9,(3 : Fin 9)*a=1 := by decide

/-- A kernel which is not square-zero cannot use the one-step Newton proof:
    going directly from 27 to 3 is invalid (3*3 is still nonzero). -/
theorem non_square_zero_control :
    finReduce 3 27 (3 : Fin 27)=0 ∧ (3 : Fin 27)*3≠0 := by decide

end Oracles.PseudocharRep.Controls
