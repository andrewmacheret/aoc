import Common.Io
import Common.Test
import Std.Data.HashMap
import Std.Data.HashSet

open Common.Io
open Common.Test
open Std

abbrev Pt := Nat × Nat

def parseCoords (lines : Array String) : Array Pt :=
  lines.map fun line =>
    line.splitOn "," |>.map (·.toNat!) |> fun a => (a[0]!, a[1]!)

def findInside (coords : Array Pt) (i j : Nat) : Bool := Id.run do
  let (a, b) := (coords[i]!, coords[j]!)
  let (minX, maxX) := ([a.1, b.1].min?.getD 0, [a.1, b.1].max?.getD 0)
  let (minY, maxY) := ([a.2, b.2].min?.getD 0, [a.2, b.2].max?.getD 0)
  for k in 0...coords.size do
    if k != i && k != j then
      let c : Pt := coords[k]!
      if minX < c.1 && c.1 < maxX && minY < c.2 && c.2 < maxY then
        return true
      let l := (k + 1) % coords.size
      if l != i && l != j then
        let d : Pt := coords[l]!
        if c.2 = d.2 then
          let y := c.2
          if minY < y && y < maxY && max (min c.1 d.1) minX < min (max c.1 d.1) maxX then
            return true
        else
          let x := c.1
          if minX < x && x < maxX && max (min c.2 d.2) minY < min (max c.2 d.2) maxY then
            return true
  return false

def solve (part : Nat) (lines : Array String) : Nat := Id.run do
  let coords : Array Pt := parseCoords lines
  let mut best := 0
  for i in 0...coords.size do
    let a : Pt := coords[i]!
    for j in i+1...coords.size do
      let b : Pt := coords[j]!
      if part == 1 || !findInside coords i j then
        let dx := ((a.1 : Int) - b.1).natAbs + 1
        let dy := ((a.2 : Int) - b.2).natAbs + 1
        best := max best (dx * dy)
  return best

def main : IO Unit := do
  test 50         (solve 1 (<- readLines "Day9/input-test1.txt"))
  test 4773451098 (solve 1 (<- readLines "Day9/input.txt"))
  test 24         (solve 2 (<- readLines "Day9/input-test1.txt"))
  test 1429075575 (solve 2 (<- readLines "Day9/input.txt"))
