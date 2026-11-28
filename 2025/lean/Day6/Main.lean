import Common.Io
import Common.Test
import Batteries.Data.List.Basic

open Common.Io
open Common.Test

def solve1 (lines : Array String) : List Nat :=
  let parsed := lines.toList.map fun line =>
    line.split Char.isWhitespace
      |>.filter (!·.isEmpty)
      |>.map (·.toString)
      |>.toList
  parsed.transpose.map fun tokens =>
    let op := tokens.getLast!
    let nums := tokens.dropLast.map (·.toNat!)
    match op with
      | "*" => nums.prod
      | "+" => nums.sum
      | _   => panic "unknown op"

def solve2 (lines : Array String) : List Nat := Id.run do
  let parsed := lines.toList
    |>.map (·.toList)
    |>.transpose
    |>.map String.ofList
  let groups := parsed.splitOnP (fun s => s.trimAscii.isEmpty)
    |>.filter (!·.isEmpty)
  return groups.map fun group =>
    let op := group.head!.toList.getLast!.toString
    let nums := group.map fun s =>
      (String.ofList s.toList.dropLast).trimAscii.toNat!
    match op with
      | "*" => nums.prod
      | "+" => nums.sum
      | _   => panic "unknown op"

def solve (part : Nat) (lines : Array String) : Nat :=
  ((if part = 1 then solve1 else solve2) lines).sum

def main : IO Unit := do
  test 4277556          (solve 1 (<- readLines "Day6/input-test1.txt"))
  test 4412382293768    (solve 1 (<- readLines "Day6/input.txt"))
  test 3263827          (solve 2 (<- readLines "Day6/input-test1.txt"))
  test 7858808482092    (solve 2 (<- readLines "Day6/input.txt"))
