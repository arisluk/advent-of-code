open! Core

let command =
  Command.basic_or_error
    ~summary:"Run AoC 2026 solutions"
    (let%map_open.Command day =
       flag [%var_dash_name] (required int) ~doc:"N day solution to run"
     and path = flag [%var_dash_name] (required string) ~doc:"PATH to input" in
     fun () ->
       match day with
       | 1 -> Day1.run path |> Ok
       | 2 -> Day2.run path |> Ok
       | 3 -> Day3.run path |> Ok
       | 4 -> Day4.run path |> Ok
       | 5 -> Day5.run path |> Ok
       | 6 -> Day6.run path |> Ok
       | _ as day -> error_s [%message "invalid day" (day : int)])
;;

let () = Command_unix.run command
