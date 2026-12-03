open! Core

let () =
  let path = (Sys.get_argv ()).(1) in
  Day2.solve path
