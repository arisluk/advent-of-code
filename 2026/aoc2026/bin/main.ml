open! Core

let () =
  let path = (Sys.get_argv ()).(1) in
  Day1.solve path
