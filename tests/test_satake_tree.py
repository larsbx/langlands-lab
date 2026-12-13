"""Independent finite ball BFS; no use of the Lean enumeration."""
from collections import Counter, deque
import unittest

def adj(v,q):
    return ([v[:-1]] if v else []) + [v+(i,) for i in range(q if v else q+1)]

def ball(q,r):
    levels={():0}; queue=deque([()])
    while queue:
        v=queue.popleft()
        if levels[v]==r: continue
        for w in adj(v,q):
            if w not in levels:
                levels[w]=levels[v]+1; queue.append(w)
    return levels

def distance(v,w):
    common=0
    for a,b in zip(v,w):
        if a!=b: break
        common+=1
    return len(v)+len(w)-2*common

def height(v):
    return 2*next((i for i,x in enumerate(v) if x!=0),len(v))-len(v)

def expected(q,n,j):
    if j==0:return 1
    if j==n:return q**n
    return (q-1)*q**(j-1)

class TestTree(unittest.TestCase):
    def test_bfs_profiles_and_hecke(self):
        for q in (1,2,3,5):
            levels=ball(q,6)
            for n in range(6):
                c=Counter(height(v) for v,d in levels.items() if d==n)
                self.assertEqual(c,Counter({n-2*j:expected(q,n,j) for j in range(n+1)}))
            for v,d in levels.items():
                for n in range(1,6):
                    actual=sum(distance(w,v)==n for w in adj((),q))
                    want=int(d==n+1)+(q+1 if n==1 else q)*int(d==n-1)
                    self.assertEqual(actual,want)
    def test_adversarial(self):
        q=3
        self.assertNotEqual(sum(distance(w,())==1 for w in adj((),q)),q)
        c=Counter(height(v) for v,d in ball(q,3).items() if d==3)
        self.assertEqual(c[1],q-1)
        self.assertNotEqual(c[1],q)
        # Endpoint of a down/up walk is the starting vertex, not on radius two.
        self.assertEqual(distance((),(1,)[:-1]),0)
        # Triangle has a same-distance neighbor; the tree Hecke law fails.
        triangle={0:[1,2],1:[0,2],2:[0,1]}
        actual=sum(w!=1 for w in triangle[0]) # d(w,1)=1 for w != 1
        self.assertNotEqual(actual,0) # d(0,1)=1, so tree A1*A1 vanishes here

if __name__=='__main__':unittest.main()
