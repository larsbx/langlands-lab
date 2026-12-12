"""Independent arithmetic controls; no evaluation of Lean terms."""
from itertools import product


def norm(a, b, m):
    return (a*a - 2*b*b) % m


def valuation(a, p, k):
    if a == 0:
        return k
    v = 0
    while a % p == 0:
        v += 1
        a //= p
    return v


def test_unramified_norm_image():
    for k in range(1, 5):
        m = 3**k
        image = {norm(a, b, m) for a, b in product(range(m), repeat=2)}
        expected = {0} | {a for a in range(1, m) if valuation(a, 3, k) % 2 == 0}
        assert image == expected
    assert 3 not in {norm(a, b, 9) for a, b in product(range(9), repeat=2)}
    assert norm(3, 0, 27) == 9


def matmul(x, y, m):
    a,b,c,d = x
    e,f,g,h = y
    return tuple(v % m for v in (a*e+b*g,a*f+b*h,c*e+d*g,c*f+d*h))


def test_companion_necessity_exhaustive():
    for m in (3, 9, 27):
        x = (0, 2, 1, 0)
        outputs = set()
        for a,b,c,d in product(range(m), repeat=4):
            y = (a,b,c,d)
            if (a+d) % m or (b+2*c) % m:
                continue
            p = (b*c-a*d) % m
            assert p == norm(a,c,m)
            assert matmul(y,y,m) == (p,0,0,p)
            assert matmul(x,y,m) == tuple(-v % m for v in matmul(y,x,m))
            outputs.add(p)
        assert outputs == {norm(a,b,m) for a,b in product(range(m), repeat=2)}


def test_nonunit_positive_and_bad_weight():
    for m in (9,27,81):
        # A concrete weighted unit h=1+j with weight 9 and its inverse.
        x = (0,2,1,0)
        y = (3 % m,0,0,-3 % m)
        h = (4 % m,0,0,-2 % m)
        hinv = (pow(4,-1,m),0,0,pow(-2,-1,m))
        assert matmul(h,hinv,m) == (1,0,0,1)
        assert matmul(y,y,m) == (9 % m,0,0,9 % m)
        assert matmul(x,y,m) == tuple(-v % m for v in matmul(y,x,m))
        assert matmul(y,y,m) != (3,0,0,3)
