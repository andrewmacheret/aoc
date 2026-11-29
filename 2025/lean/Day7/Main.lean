import Common.Io
import Common.Test
import Std.Data.HashSet
import Std.Data.HashMap

open Common.Io
open Common.Test
open Std

def charIndices (s : String) (target : Char) : List Nat :=
  s.toList.zipIdx.filter (·.1 == target) |>.map (·.2)

def countAll (start : Int) (splitters : Array (HashSet Nat)) : Array Nat := Id.run do
  let mut positions : HashMap Int Nat := {}
  positions := positions.insert start 1
  let mut countSplitters := 0
  let mut countWorlds := 1
  for set in splitters do
    let mut next : HashMap Int Nat := {}
    for p in positions do
      if set.contains p.1.toNat then
        for x in [p.1 - 1, p.1 + 1] do
          next := next.insert x (next.getD x 0 + p.2)
        countSplitters := countSplitters + 1
        countWorlds := countWorlds + p.2
      else
        next := next.insert p.1 (next.getD p.1 0 + p.2)
    positions := next
  return #[0, countSplitters, countWorlds]

def solve (part : Nat) (lines : Array String) : Nat := Id.run do
  let start := lines[0]!.toList.idxOf 'S' |> Int.ofNat
  let splitters := lines.zipIdx.filterMap fun (line, i) =>
    if i % 2 == 0 && i > 1 then
      some (Std.HashSet.ofList (charIndices line '^'))
    else none
  return (countAll start splitters)[part]!

def main : IO Unit := do
  test 21              (solve 1 (<- readLines "Day7/input-test1.txt"))
  test 1672            (solve 1 (<- readLines "Day7/input.txt"))
  test 40              (solve 2 (<- readLines "Day7/input-test1.txt"))
  test 231229866702355 (solve 2 (<- readLines "Day7/input.txt"))
