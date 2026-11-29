import Common.Io
import Common.Test

open Common.Io
open Common.Test

def solve (_part : Nat) (lines : Array String) : Nat :=
  lines.size

def main : IO Unit := do
  test 0 (solve 1 (<- readLines "Day9/input-test1.txt"))
  -- test 0 (solve 1 (<- readLines "Day9/input.txt"))
  -- test 0 (solve 2 (<- readLines "Day9/input-test1.txt"))
  -- test 0 (solve 2 (<- readLines "Day9/input.txt"))
