namespace Common

structure UnionFind where
  parent : Array Nat
  size   : Array Nat
  count  : Nat

namespace UnionFind

def init (n : Nat) : UnionFind :=
  { parent := Array.range n
    size   := Array.replicate n 1
    count  := n }

partial def find (uf : UnionFind) (x : Nat) : Nat × UnionFind := Id.run do
  let mut p := uf.parent
  let mut curr := x
  while p[curr]! != curr do
    curr := p[curr]!
  let root := curr
  curr := x
  while p[curr]! != root do
    let nxt := p[curr]!
    p := p.set! curr root
    curr := nxt
  return (root, { uf with parent := p })

def union (uf : UnionFind) (x y : Nat) : Bool × UnionFind :=
  let (rx, uf) := uf.find x
  let (ry, uf) := uf.find y
  if rx == ry then
    (false, uf)
  else
    let sx := uf.size[rx]!
    let sy := uf.size[ry]!
    let (big, small) := if sx >= sy then (rx, ry) else (ry, rx)
    let uf' : UnionFind := {
      parent := uf.parent.set! small big
      size   := uf.size.set! big (sx + sy)
      count  := uf.count - 1
    }
    (true, uf')

def componentSizes (uf : UnionFind) : Array Nat := Id.run do
  let mut res := #[]
  for i in [0:uf.parent.size] do
    if uf.parent[i]! == i then
      res := res.push uf.size[i]!
  return res

end UnionFind
end Common
