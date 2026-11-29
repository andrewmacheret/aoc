import Common.Io
import Common.Test
import Common.UnionFind
import Std.Data.HashSet

open Common.Io
open Common.Test
open Common
open Std

abbrev Pt := Nat × Nat × Nat

def connect1 (pairs : Nat) (coords : Array Pt) (distances_in : Array (Nat × Nat × Nat)) : Nat := Id.run do
  let mut distances := distances_in
  let mut circuits := UnionFind.init coords.size
  for _ in 0...pairs do
    let closest := distances.back!
    distances := distances.pop
    circuits := (circuits.union closest.2.1 closest.2.2).2
  let sizes := circuits.componentSizes.qsort
  let n := sizes.size

  return sizes[n-1]! * sizes[n-2]! * sizes[n-3]!

def connect2 (coords : Array Pt) (distances_in : Array (Nat × Nat × Nat)) : Nat := Id.run do
  let mut distances := distances_in
  let mut circuits := UnionFind.init coords.size
  let mut res := 0
  while circuits.count > 1 do
    let closest := distances.back!
    distances := distances.pop
    circuits := (circuits.union closest.2.1 closest.2.2).2
    res := coords[closest.2.1]!.1 * coords[closest.2.2]!.1
  return res

def parseCoords (lines : Array String) : Array Pt :=
  lines.map fun line =>
    line.splitOn "," |>.map (·.toNat!) |> fun a => (a[0]!, a[1]!, a[2]!)

def calcDistances (coords : Array Pt) : Array (Nat × Nat × Nat) := Id.run do
  let mut distances : Array (Nat × Nat × Nat) := #[]
  for i in 0...coords.size do
    let a : Pt := coords[i]!
    for j in (i + 1)...coords.size do
      let b : Pt := coords[j]!
      let dx := (a.1 : Int) - b.1
      let dy := (a.2.1 : Int) - b.2.1
      let dz := (a.2.2 : Int) - b.2.2
      let dist := (dx*dx + dy*dy + dz*dz).toNat
      distances := distances.push (dist, i, j)
  return distances.qsort fun a b => (a.1 > b.1)

def solve (pairs : Nat) (lines : Array String) : Nat := Id.run do
  let coords := parseCoords lines
  let distances := calcDistances coords
  return connect1 pairs coords distances

def solve2 (lines : Array String) : Nat := Id.run do
  let coords := parseCoords lines
  let distances := calcDistances coords
  return connect2 coords distances

def main : IO Unit := do
  test 40         (solve 10 (<- readLines "Day8/input-test1.txt"))
  test 72150      (solve 1000 (<- readLines "Day8/input.txt"))
  test 25272      (solve2 (<- readLines "Day8/input-test1.txt"))
  test 3926518899 (solve2 (<- readLines "Day8/input.txt"))
