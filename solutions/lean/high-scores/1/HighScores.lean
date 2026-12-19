namespace HighScores

def latestList (scores : List Nat) : Nat :=
  scores.getLast!

def latestArray (scores : Array Nat) : Nat :=
  let i := scores.size - 1
  scores[i]!

def personalBestList (scores : List Nat) : Nat :=
  let maybeBest := scores.max?
  maybeBest.get!

def personalBestArray (scores : Array Nat) : Nat :=
  let maybeBest := scores.max?
  maybeBest.get!

def personalTopThreeList (scores : List Nat) : List Nat :=
  scores.mergeSort (· ≥ ·) |> .take 3

def personalTopThreeArray (scores : Array Nat) : Array Nat :=
  let sorted := scores.insertionSort (· ≥ ·)
  sorted.take 3

end HighScores
