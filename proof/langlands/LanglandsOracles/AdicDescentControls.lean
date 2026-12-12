import LanglandsOracles.AdicCoefficientLimit
import LanglandsOracles.IntegralTraceTowerControls

namespace Oracles.PseudocharRep.Controls
open Lean.Grind

theorem qTrace3 : Trace2 quaternion (modTrace 3) := ⟨by decide,by decide,by decide +kernel⟩
theorem qTrace9 : Trace2 quaternion (modTrace 9) := ⟨by decide,by decide,by decide +kernel⟩
theorem qTrace27 : Trace2 quaternion (modTrace 27) := ⟨by decide,by decide,by decide +kernel⟩

def nonsplitResidualWitness : NonsplitWitness quaternion (modTrace 3) (2:Fin 3) 1 4 where
  half := 2
  half_eq := by decide
  split := ⟨Quad.lift 2,θ,-θ,θ,Quad.lift 2,by decide,by decide,by decide,by decide,by decide +kernel⟩
  conjugateRoots := by decide
  z := ⟨1,2⟩
  zinv := ⟨2,2⟩
  norm_eq := by decide +kernel
  z_unit := by decide

def nonsplit9 : NonsplitWitness.Lifted (T := modTrace 9) reduction93
    (show reduction93.map.toFun (2:Fin 9)=2 by decide) nonsplitResidualWitness :=
  nonsplitResidualWitness.liftWitness reduction93 (by decide) qTrace9 trace93_compat

def nonsplit27 : NonsplitWitness.Lifted (T := modTrace 27) reduction279
    (show reduction279.map.toFun (2:Fin 27)=2 by decide) nonsplit9.witness :=
  nonsplit9.witness.liftWitness reduction279 (by decide) qTrace27 trace279_compat

theorem nonsplit_integral9 : TraceRep quaternion (modTrace 9) nonsplit9.witness.matrix :=
  nonsplit9.witness.trace_rep qTrace9

theorem nonsplit_integral27 : TraceRep quaternion (modTrace 27) nonsplit27.witness.matrix :=
  nonsplit27.witness.trace_rep qTrace27

/-- An actual norm correction and base matrix descent across two adjacent
    modular levels, with no independent conjugacy choice. -/
theorem nonsplit_compatible_matrices :
    (∀ x : Fin 8,reduction93.map.mapMatrix (nonsplit9.witness.matrix x)=nonsplitResidualWitness.matrix x) ∧
    (∀ x : Fin 8,reduction279.map.mapMatrix (nonsplit27.witness.matrix x)=nonsplit9.witness.matrix x) :=
  by decide +kernel

theorem norm_lift_is_nontrivial :
    (nonsplit9.witness.z.re,nonsplit9.witness.z.im)≠((1:Fin 9),2) := by decide +kernel

/-- The normalized integral uniqueness proof works on a changed basis
    that is the identity modulo the residue field. -/
def perturb9 : M2 (Fin 9) := ⟨1,3,0,1⟩
def perturb9Inv : M2 (Fin 9) := ⟨1,6,0,1⟩
def shiftedRep9 := inBasis lift9Witness.witness.matrix perturb9 perturb9Inv
theorem shiftedRep9_law : TraceRep dihedral (modTrace 9) shiftedRep9 :=
  inBasis_rep integral_lift9_rep perturb9 perturb9Inv (by decide) (by decide)
theorem shiftedRep9_compat : ∀ x : Fin 8,reduction93.map.mapMatrix (shiftedRep9 x)=residualWitness.matrix x :=
  by decide +kernel

def identityConjugator : IntegralConjugator residualWitness.matrix residualWitness.matrix :=
  ⟨M2.one,M2.one,by decide,by decide,fun x => by
    rw [M2.mul_one csrOfRing,M2.one_mul csrOfRing]⟩

def shiftedConjugator : reduction93.ConjugatorLift (A := shiftedRep9) lift9Witness identityConjugator :=
  reduction93.liftConjugator lift9Witness modTrace9_law modTrace3_law shiftedRep9_law shiftedRep9_compat
    identityConjugator

theorem lifted_conjugator_control :
    Conjugate shiftedRep9 lift9Witness.witness.matrix ∧
    reduction93.map.mapMatrix shiftedConjugator.conj.p=M2.one ∧
    reduction93.map.mapMatrix shiftedConjugator.conj.q=M2.one :=
  ⟨shiftedConjugator.conj.conjugate,shiftedConjugator.pCompat,shiftedConjugator.qCompat⟩

def splitTraceMod9 (x : Fin 2) : Fin 9 := if x=0 then 2 else 0

def splitGap3 : GapWitness (cyclic 2) splitTrace 1 :=
  ⟨2,1,2,2,by decide,by decide,by decide,by decide⟩

def splitGap9 : GapWitness.Lifted (T := splitTraceMod9) reduction93 splitGap3 :=
  splitGap3.liftWitness reduction93 (by decide)

theorem split_zero_integral_control :
    TraceRep (cyclic 2) splitTraceMod9 splitGap9.witness.diagonal ∧
    splitGap9.witness.diagonal 1=diag 1 8 := by
  refine ⟨?_,by decide +kernel⟩
  exact (splitGap9.witness.zero_pairing_characters ⟨by decide,by decide,by decide⟩ (by decide +kernel)).2.2

def nonsplitTraceMod9 (x : Fin 4) : Fin 9 :=
  if x=0 then 2 else if x=2 then -2 else 0

def nonsplitGap3 : GapWitness (cyclic 4) (fun v => lift9 (nonsplitTrace v)) 1 :=
  ⟨Quad.lift 2,θ,-θ,θ,by decide,by decide,by decide,by decide⟩

def quad93 : SquareZeroReduction (Quad (Fin 9) (2:Fin 9)) F9 :=
  quadSquareZero reduction93 (by decide)

def nonsplitGap9 : GapWitness.Lifted (T := fun v => Quad.lift (δ := (2:Fin 9)) (nonsplitTraceMod9 v)) quad93 nonsplitGap3 :=
  nonsplitGap3.liftWitness quad93 (by decide)

theorem nonsplit_zero_integral_control :
    TraceRep (cyclic 4) nonsplitTraceMod9 nonsplitGap9.witness.descended :=
  nonsplitGap9.witness.descended_rep ⟨by decide,by decide,by decide +kernel⟩
    (by decide) (by decide +kernel)

end Oracles.PseudocharRep.Controls
