open! Core

let read_input path =
  In_channel.read_lines path |> List.map ~f:(fun line -> Int.of_string line)

let solve path =
  let nums = read_input path in
  let freq =
    List.fold nums ~init:Int.Map.empty ~f:(fun map num ->
        Map.update map num ~f:(fun v ->
            match v with
            | None -> 1
            | Some v -> v + 1))
  in
  let _most =
    Map.to_alist freq
    |> List.sort ~compare:(fun a b -> Int.compare (snd b) (snd a))
    |> List.take _ 3
    |> List.map ~f:fst
  in
  let least =
    Map.to_alist freq
    |> List.sort ~compare:(fun a b -> Int.compare (snd a) (snd b))
    |> List.take _ 3
    |> List.map ~f:fst
  in
  let res = List.fold least ~init:1 ~f:(fun acc ele -> acc * ele) in
  print_s [%message (res : int)]
