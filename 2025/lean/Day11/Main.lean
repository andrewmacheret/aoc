import Common.Io
import Common.Test
import Std.Data.HashMap
import Std.Data.HashSet

open Common.Io
open Common.Test
open Std

def parse_deps (lines : Array String) : HashMap String (Array String) := Id.run do
  let mut map : HashMap String (Array String) := {}
  for line in lines do
    let parts := line.splitOn " "
    let input := (parts[0]!.dropEnd 1).copy
    let outputs := parts.drop 1
    for output in outputs do
      map := map.alter input fun
        | none     => some #[output]
        | some arr => some (arr.push output)
  return map

partial def count_ways
    (deps : HashMap String (Array String))
    (start goal : String)
    (included : Array String) : Nat :=
  let targetMask : Nat := (1 <<< included.size) - 1

  let updateMask (node : String) (mask : Nat) : Nat :=
    Id.run do
      let mut m := mask
      for i in [:included.size] do
        if included[i]! == node then
          m := m ||| (1 <<< i)
      return m

  let rec dfs (curr : String) (mask : Nat) (memo : HashMap (String × Nat) Nat) : Nat × HashMap (String × Nat) Nat :=
    let mask := updateMask curr mask
    if curr == goal then
      (if mask == targetMask then 1 else 0, memo)
    else if let some cached := memo[(curr, mask)]? then
      (cached, memo)
    else
      let (total, memo) := (deps.getD curr #[]).foldl (init := (0, memo)) fun (acc, m) nxt =>
        let (res, m') := dfs nxt mask m
        (acc + res, m')
      (total, memo.insert (curr, mask) total)

  (dfs start 0 {}).1


def solve (part : Nat) (lines : Array String) : Nat :=
  let deps := parse_deps lines
  if part == 1 then
    count_ways deps "you" "out" #[]
  else
    count_ways deps "svr" "out" #["dac", "fft"]

def main : IO Unit := do
  test 5 (solve 1 (<- readLines "Day11/input-test1.txt"))
  test 506 (solve 1 (<- readLines "Day11/input.txt"))
  test 2 (solve 2 (<- readLines "Day11/input-test2.txt"))
  test 385912350172800 (solve 2 (<- readLines "Day11/input.txt"))
