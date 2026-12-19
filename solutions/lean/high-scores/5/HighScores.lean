namespace HighScores

def latestList (scores : List Nat) : Nat :=
  scores.getLast!

def latestArray (scores : Array Nat) : Nat :=
  scores.back!

def personalBestList (scores : List Nat) : Nat :=
  let maybeBest := scores.max?
  maybeBest.get!

def personalBestArray (scores : Array Nat) : Nat :=
  let maybeBest := scores.max?
  maybeBest.get!

def personalTopThreeList (scores : List Nat) : List Nat :=
  scores.mergeSort (· ≥ ·) |> .take 3

def personalTopThreeArray (scores : Array Nat) : Array Nat :=
  let sorted := scores.qsort (· > ·)
  sorted.take 3


theorem topThree_length_le (s : List Nat) : (personalTopThreeList s).length ≤ 3 := by
  unfold personalTopThreeList
  rw [List.length_take, List.length_mergeSort]
  omega

theorem latest_append (s : List Nat) (x : Nat) : latestList (s ++ [x]) = x := by
  unfold latestList
  simp

end HighScores
