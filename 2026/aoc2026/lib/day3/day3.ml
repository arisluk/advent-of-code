open! Core

let read_input path =
  In_channel.read_lines path |> List.to_array
  |> Array.map ~f:(fun line -> String.to_array line)

let find_squares (grid : char array array) ~row ~col =
  let width = Array.length grid.(0) in
  let height = Array.length grid in
  let is_hash char = Char.equal char '#' in
  Sequence.range 1 (min (width - col) (height - row))
  |> Sequence.sum (module Int) ~f:(fun i ->
         Sequence.range 0 i
         |> Sequence.count ~f:(fun shift ->
                is_hash grid.(row).(col + shift)
                && is_hash grid.(row + i - shift).(col)
                && is_hash grid.(row + i).(col + i - shift)
                && is_hash grid.(row + shift).(col + i)))

let solve grid =
  Array.foldi grid ~init:0 ~f:(fun y acc row ->
      acc
      + Array.foldi row ~init:0 ~f:(fun x acc _ ->
            acc + find_squares grid ~row:y ~col:x))

let run path =
  let grid = read_input path in
  let res = solve grid in
  print_s [%message (res : int)]
