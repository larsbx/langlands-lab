"""Independent exact controls for integral trace lifting and descent.

The Python side uses modular arithmetic, literal matrix products and finite
search, not evaluated Lean terms. These bounded computations instantiate
the general Lean lifting, norm, uniqueness and obstruction theorems.
"""
from itertools import product

import pytest

from langlands.pseudochar import det, mat_mul, trace


def mm(x, y, m):
    return mat_mul(x, y, m)


def one(m):
    return (1 % m, 0, 0, 1 % m)


@pytest.mark.parametrize("ell", (3, 5, 7))
def test_square_zero_inverse_and_simple_root(ell):
    """COMPUTED: compare Newton correction against independent root/unit searches."""
    for n in (1, 2):
        lower, upper = ell**n, ell**(n + 1)
        # Every lift of a unit and every simple root in a specified residue class.
        for a in range(upper):
            if a % ell:
                old_inv = pow(a, -1, lower)
                lifted = (2 * old_inv - a * old_inv**2) % upper
                assert lifted == pow(a, -1, upper)
        # Deliberately perturb the second root and the leading root independently.
        for r, s, lift_r, lift_s in product(range(ell), range(ell), range(ell), range(ell)):
            if r == s:
                continue
            actual_r, actual_s = r + lower * lift_r, s + lower * lift_s
            t, d = (actual_r + actual_s) % upper, actual_r * actual_s % upper
            inv = pow((2 * r - t) % lower, -1, lower)
            lifted = (r - inv * (r*r - t*r + d)) % upper
            exhaustive = [x for x in range(r, upper, lower) if (x*x - t*x + d) % upper == 0]
            assert exhaustive == [lifted] == [actual_r % upper]


def qa(a, b, m):
    return tuple((x+y) % m for x, y in zip(a, b))


def qn(a, m):
    return tuple(-x % m for x in a)


def qm(a, b, m):
    return ((a[0]*b[0]+2*a[1]*b[1]) % m, (a[0]*b[1]+a[1]*b[0]) % m)


def bar(a, m):
    return (a[0], -a[1] % m)


def norm(a, m):
    return (a[0]**2 - 2*a[1]**2) % m


def qinv(a, m):
    inv = pow(norm(a, m), -1, m)
    return tuple(inv*x % m for x in bar(a, m))


def descend(a, b, m):
    return ((a[0]+b[0]) % m, 2*(a[1]-b[1]) % m,
            (a[1]+b[1]) % m, (a[0]-b[0]) % m)


def q8_mul(a, b):
    i, j = a % 4, a // 4
    k, l = b % 4, b // 4
    return (i + (-1 if j else 1)*k + 2*j*l) % 4 + 4*((j+l) % 2)


def test_nonsplit_norm_lifting_and_q8_descent():
    """COMPUTED: search each simple root and norm lift then verify Q8 over 3,9,27."""
    old_m, old_r, old_z = 3, 1, (1, 2)
    previous = None
    corrected = False
    for m in (3, 9, 27):
        # theta²=2 in the fixed quadratic algebra; find r with (r theta)²=-1.
        candidates = [r for r in range(m) if r % old_m == old_r and (2*r*r+1) % m == 0]
        assert len(candidates) == 1
        r = candidates[0]
        # Norm correction preserving the specified previous residue, checked by search.
        z_candidates = [(a, b) for a in range(m) for b in range(m)
                        if (a % old_m, b % old_m) == old_z and norm((a, b), m) == m-1]
        assert z_candidates
        if m == 3:
            z = old_z
        else:
            # The scalar square-zero correction must appear in the independent solution set.
            c = (1 + pow(2, -1, m) * (m-1-norm(old_z, m))
                 * pow(norm(old_z, m), -1, m)) % m
            z = tuple(c*x % m for x in old_z)
            assert z in z_candidates
            corrected |= z != old_z
        # The normalized hermitian action has eigenvalue r*theta and off-diagonal
        # z^{-1}*(-1); check its literal matrix representation, independently.
        i = descend((0, r), (0, 0), m)
        j = descend((0, 0), qn(qinv(z, m), m), m)
        ipowers = [one(m)]
        for _ in range(3):
            ipowers.append(mm(ipowers[-1], i, m))
        rep = [mm(ipowers[x % 4], j if x >= 4 else one(m), m) for x in range(8)]
        assert all(det(a, m) % 3 for a in rep)
        assert all(mm(rep[x], rep[y], m) == rep[q8_mul(x, y)] for x, y in product(range(8), repeat=2))
        assert [trace(a, m) for a in rep] == [2, 0, (-2) % m, 0, 0, 0, 0, 0]
        if previous is not None:
            assert [tuple(c % old_m for c in a) for a in rep] == previous
        previous, old_m, old_r, old_z = rep, m, r, z
    assert corrected


def test_weighted_quaternion_obstruction():
    """COMPUTED: five actual extension trace values and exhaustive residual anisotropy."""
    m = 9
    # Weighted [[a,b],[3 bar(b),bar(a)]]; i=theta, h=1+j.
    zero, one_q, theta = (0, 0), (1, 0), (0, 1)

    def form(a, b):
        return (a, b, qm((3, 0), bar(b, m), m), bar(a, m))

    def mul(x, y):
        a, b, c, d = x
        e, f, g, h = y
        return tuple(qa(qm(u, v, m), qm(w, z, m), m)
                     for u, v, w, z in [(a,e,b,g),(a,f,b,h),(c,e,d,g),(c,f,d,h)])

    def tr(x):
        a, _, _, d = x
        val = qa(a, d, m)
        assert val[1] == 0
        return val[0]

    i, h = form(theta, zero), form(one_q, one_q)
    assert (tr(i), tr(mul(i, i)), tr(h), tr(mul(h, h)), tr(mul(i, h))) == (0, 4, 2, 8, 0)
    assert mul(i, form((0, 5), zero)) == form(one_q, zero)
    assert mul(h, form((4, 0), (5, 0))) == form(one_q, zero)
    # Over F3 an orthogonal traceless nilpotent Y is forced to be zero.
    matrices = list(product(range(3), repeat=4))
    nonsplit = [x for x in matrices if trace(x, 3) == 0 and det(x, 3) == 1]
    nilpotent = [y for y in matrices if trace(y, 3) == 0 and det(y, 3) == 0]
    assert nonsplit
    for x in nonsplit:
        assert [y for y in nilpotent if trace(mm(x, y, 3), 3) == 0] == [(0, 0, 0, 0)]
    # A base mod-9 Y would reduce to zero, hence every entry multiple of
    # three; then Y²=0, contradicting the required Y²=3 I.
    for y in product((0, 3, 6), repeat=4):
        assert mm(y, y, 9) == (0, 0, 0, 0)
    assert (3, 0, 0, 3) != (0, 0, 0, 0)


def test_split_conjugator_lift_and_reducible_controls():
    """COMPUTED: change basis invisibly mod 3, require an actual invertible lift."""
    m = 9
    i, j = (0, 1, 8, 0), (1, 0, 0, 8)
    p, q = (1, 3, 0, 1), (1, 6, 0, 1)
    reps = [one(m), i, mm(i, i, m), mm(mm(i, i, m), i, m)]
    reps += [mm(a, j, m) for a in reps]
    shifted = [mm(q, mm(a, p, m), m) for a in reps]
    assert shifted != reps
    assert mm(p, q, m) == mm(q, p, m) == one(m)
    assert all(mm(a, q, m) == mm(q, b, m) for a, b in zip(shifted, reps))
    assert tuple(x % 3 for x in q) == one(3)
    assert [tuple(x % 3 for x in a) for a in shifted] == [tuple(x % 3 for x in a) for a in reps]
    # Split zero pairing: genuine integral direct sum, generator of C2.
    assert mm((1, 0, 0, 8), (1, 0, 0, 8), m) == one(m)
    # Nonsplit exchanged characters: multiplication by a square root of -1.
    r = next(r for r in range(m) if r % 3 == 1 and (2*r*r+1) % m == 0)
    c4 = descend((0, r), (0, 0), m)
    assert mm(c4, c4, m) == (8, 0, 0, 8)
    assert trace(c4, m) == 0
    # A nonzero nonunit and a non-square-zero skipped transition are rejected.
    assert not any(3*x % 9 == 1 for x in range(9))
    assert 3 % 3 == 0 and 3*3 % 27 != 0
