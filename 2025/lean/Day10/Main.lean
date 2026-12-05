import Common.Io
import Common.Test
import Mathlib.Data.List.Sublists

open Common.Io
open Common.Test

abbrev Rule := Nat × (Array Nat) × (Array Nat)

def listMid {α : Type} (list : List α) : List α :=
  list.drop 1 |>.dropLast

def boolArrayToNat (arr : Array Bool) : Nat :=
  arr.foldl (fun acc b => (acc <<< 1) ||| b.toNat) 0

def boolArrayToNatLSB (arr : Array Bool) : Nat :=
  arr.foldr (fun b acc => (acc <<< 1) ||| b.toNat) 0

def natArrayToNat (arr : Array Nat) : Nat :=
  arr.foldl (fun acc x => acc ||| (1 <<< x)) 0

def natToIndices (mask : Nat) : Array Nat :=
  Array.range (mask.log2 + 1) |>.filter (fun i => (mask >>> i) &&& 1 == 1)


def parseRules (lines : Array String) : Array Rule := Id.run do
  let mut rules : Array Rule := #[]
  for line in lines do
    let parts : List String := line.splitOn " "
    let init : Nat := listMid parts[0]!.toList |>.map (· == '#') |>.toArray |> boolArrayToNatLSB
    let toggles : Array Nat :=
      (listMid parts).toArray.map fun s =>
        (String.ofList (listMid s.toList)).splitOn ","
          |>.map (·.toNat!)
          |>.toArray
          |> natArrayToNat
    let counts : Array Nat :=
      (String.ofList (listMid parts.getLast!.toList)).splitOn ","
        |>.toArray
        |>.map (·.toNat!)
    let rule : Rule := (init, toggles, counts)
    rules := rules.push rule
  return rules

def min_toggles (rule : Rule) : Nat := Id.run do
  let goal := rule.1
  let toggles := rule.2.1
  for r in 1...99 do
    for combo in toggles.toList.sublistsLen r do
      if combo.foldl (fun acc x => acc ^^^ x) 0 == goal then
        return r
  return 99

partial def min_counts (rule : Rule) : Nat := Id.run do
  let toggles := rule.2.1
  let counter := rule.2.2
  if counter.sum == 0 then return 0
  let goal := (counter.map fun x => x % 2 == 1) |> boolArrayToNatLSB
  let mut best := 1000000000
  for r in [0 : toggles.size + 1] do
    for combo in toggles.toList.sublistsLen r do
      if combo.foldl (fun acc x => acc ^^^ x) 0 == goal then
        let mut new_counter := counter
        let mut valid := true
        for x in combo do
          for i in natToIndices x do
            if new_counter[i]! == 0 then
              valid := false
            else
              new_counter := new_counter.modify i (· - 1)
        if valid then
          let halved := new_counter.map (· / 2)
          let sub := min_counts (rule.1, toggles, halved)
          best := min best (r + 2 * sub)
  return best


def solve (part : Nat) (lines : Array String) : Nat := Id.run do
  let mut rules : Array Rule := parseRules lines
  return rules.map (fun r => (
    (if part == 1 then min_toggles else min_counts) r
  )) |>.sum

def main : IO Unit := do
  test 7 (solve 1 (<- readLines "Day10/input-test1.txt"))
  test 505 (solve 1 (<- readLines "Day10/input.txt"))
  test 33 (solve 2 (<- readLines "Day10/input-test1.txt"))
  test 20002 (solve 2 (<- readLines "Day10/input.txt"))
