"""Independent exact controls for the literal adic norm valuation proofs."""
from itertools import product


def _coordinates(a, ell, depth):
    return [a % ell**(n + 1) for n in range(depth)]


def _v(a, ell, depth):
    for k in range(depth):
        if a % ell**(k + 1):
            return k
    return depth


def test_digit_shift_and_first_nonzero():
    """Compute coherent residues and compare shifted digits with exact division.

    Finite instances of strip_mul_uniformizer, strip_uniformizer_mul,
    witnessed_uniformizer_first, and uniformizer_pow_lower_zero; no infinite
    zero-decision claim follows from the truncated data.
    """
    for ell in (3, 5, 7):
        depth = 4
        m = ell**depth
        for a in range(m):
            coords = _coordinates(a, ell, depth)
            shifted = [v // ell for v in coords[1:]]
            assert shifted == _coordinates(a // ell, ell, depth - 1)
            if coords[0] == 0:
                assert [(ell * v) % ell**(n + 1)
                        for n, v in enumerate(shifted)] == coords[:-1]
            # Injectivity in the inverse limit uses the NEXT coordinate.
            multiple = _coordinates(ell * a, ell, depth + 1)
            assert [v // ell for v in multiple[1:]] == coords
            if a:
                k = _v(a, ell, depth)
                assert coords[k] != 0 and all(v == 0 for v in coords[:k])
                assert a == ell**k * (a // ell**k)
                assert (a // ell**k) % ell != 0
        # At a single terminal level, multiplication by ell is NOT injective.
        assert (ell * ell**(depth - 1)) % m == 0
        assert ell**(depth - 1) != 0
        # Same-level division loses the high digit.
        assert ell % ell // ell == 0
        assert (ell % ell**2) // ell == 1


def test_nonsplit_norm_valuation():
    """Enumerate pair coordinates and compare norm valuation to twice the minimum.

    Bounded instances of adic_primitive_norm_residue and witnessed_norm_factor
    for nonsquare residual parameters. The zero output is treated as truncated
    valuation, not an infinite zero assertion.
    """
    for ell, delta in ((3, 2), (5, 2), (7, 3)):
        assert delta not in {a*a % ell for a in range(ell)}
        depth = 3
        m = ell**depth
        for a, b in product(range(m), repeat=2):
            norm = (a*a - delta*b*b) % m
            k = min(_v(a, ell, depth), _v(b, ell, depth))
            assert _v(norm, ell, depth) == min(2*k, depth)
            if k < depth:
                x, y = a // ell**k, b // ell**k
                assert (x*x - delta*y*y) % ell != 0
                assert norm == ell**(2*k) * (x*x - delta*y*y) % m
    # Split residual parameter: primitive factors can have odd-valued norm.
    assert (2*2 - 1*1) % 9 == 3


def test_coherent_unit_norm_and_scaled_realizations():
    """Compute Newton witnesses and compare with the target norm at each level.

    Finite instances of unitInverseSequence, unitNormSequence,
    unitNormSequence_compat and adic_norm_valuation_iff, including nontrivial
    higher digits and nonunit scaling; the general result is in Lean.
    """
    for ell, delta in ((3, 2), (5, 2), (7, 3)):
        residual = {}
        for a, b in product(range(ell), repeat=2):
            residual.setdefault((a*a-delta*b*b) % ell, (a, b))
        assert set(residual) == set(range(ell))
        depth = 4
        for target in range(1, ell**depth):
            if target % ell == 0:
                continue
            a, b = residual[target % ell]
            inv = pow(target, -1, ell)
            for n in range(1, depth):
                m = ell**(n + 1)
                smaller = ell**n
                old_a, old_b, old_inv = a, b, inv
                norm = (a*a - delta*b*b) % m
                norm_inv = (2*inv - norm*inv*inv) % m
                assert norm*norm_inv % m == 1
                half = pow(2, -1, m)
                correction = (1 + half*(target-norm)*norm_inv) % m
                a, b = (correction*a) % m, (correction*b) % m
                inv = (2*inv-target*inv*inv) % m
                assert (a % smaller, b % smaller) == (old_a, old_b)
                assert inv % smaller == old_inv and target*inv % m == 1
                assert (a*a-delta*b*b) % m == target % m
            # The nonunit factor is not inverted.
            m = ell**depth
            assert ((ell*a)**2-delta*(ell*b)**2) % m == ell**2*target % m
            assert (ell**2*target) % ell == 0
    assert 0*0 - 2*0*0 == 0
