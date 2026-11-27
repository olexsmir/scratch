package main

main :: proc() {
  b := new_board()
  for has_moves(b) {
    sq, ok := best_move(b)
    assert(ok)
    b, ok = play(b, sq)
    assert(ok)
    fmt.println(board_to_string(b))
  }
  fmt.println(outcome(b))
}

import "core:fmt"
