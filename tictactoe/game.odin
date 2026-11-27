package main

Board :: struct {o, x: u16}
new_board :: proc() -> Board {return Board{}}

play :: proc(b: Board, sq: uint) -> (Board, bool) {
  bit := u16(1) << sq
  if sq > 8 || (b.x | b.o) & bit != 0 do return b, false

  nb := b
  if is_x_to_move(b) {nb.x |= bit} else {nb.o |= bit}
  return nb, true
}

Outcome :: enum {Ongoing, Draw, X_Won, O_Won}
outcome :: proc(b: Board) -> Outcome {
  if is_won(b.x) do return .X_Won
  if is_won(b.o) do return .O_Won
  if (b.x | b.o) == 0x1FF do return .Draw
  return .Ongoing
}

WIN_COMBINATIONS := [?]u16{0b000000111, 0b000111000, 0b111000000,
                           0b001001001, 0b010010010, 0b100100100,
                           0b100010001, 0b001010100}
is_won :: proc(b: u16) -> bool {
  for w in WIN_COMBINATIONS {
    if b & w == w do return true
  }
  return false
}


is_x_to_move :: proc(b: Board) -> bool {
  return bits.count_ones(b.x) == bits.count_ones(b.o)
}

has_moves :: proc(b: Board) -> bool {
  return outcome(b) == .Ongoing
}

free_squares :: proc(b: Board) -> u16 {
  return ~(b.x | b.o) & 0x1FF
}

score :: proc(b: Board, depth: int) -> int {
  #partial switch outcome(b) {
  case .X_Won: return 10 - depth
  case .O_Won: return depth - 10
  case: return 0
  }
}

minimax :: proc(b: Board, depth := 0) -> int {
  if !has_moves(b) do return score(b, depth)

  x_turn := is_x_to_move(b)
  best := min(int) if x_turn else max(int)
  sqs := free_squares(b)
  for sqs != 0 {
    sq :=uint(bits.count_trailing_zeros(sqs))
    sqs &= sqs - 1

    nb, ok := play(b, sq)
    assert(ok) // FIXME:

    scr := minimax(nb, depth + 1)
    best = max(best, scr) if x_turn else min(best, scr)
  }
  return best
}


best_move :: proc(b: Board) -> (square: uint, ok: bool) {
  if !has_moves(b) do return 0, false

  x_turn := is_x_to_move(b)
  best := min(int) if is_x_to_move(b) else max(int)
  sqs := free_squares(b)
  for sqs != 0 {
    sq := uint(bits.count_trailing_zeros(sqs))
    sqs &= sqs - 1

    nb, bok := play(b, sq)
    assert(bok) // FIXME:

    scr := minimax(nb, 1)
    if !ok || (x_turn && scr > best) || (!x_turn && scr < best) {
      best, square, ok = scr, sq, true
    }
  }
  return
}

board_to_string :: proc(b: Board) -> string {
  s := strings.builder_make(context.temp_allocator)
  strings.write_string(&s, "┌───┬───┬───┐\n")
  for row in 0..<3 {
    strings.write_string(&s, "│")
    for col in 0..<3 {
      sq := uint(row * 3 + col)
      bit := u16(1) << sq
      switch {
      case b.x & bit != 0: strings.write_string(&s, " X │")
      case b.o & bit != 0: strings.write_string(&s, " O │")
      case:
        strings.write_string(&s, " ")
        strings.write_uint(&s, sq)
        strings.write_string(&s, " │")
      }
    }
    strings.write_string(&s, "\n")
    if row < 2 do strings.write_string(&s, "├───┼───┼───┤\n")
  }
  strings.write_string(&s, "└───┴───┴───┘\n")
  return strings.to_string(s)
}

import "core:fmt"
import "core:math/bits"
import "core:strings"
