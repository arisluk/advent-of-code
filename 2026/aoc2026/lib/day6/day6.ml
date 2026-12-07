open! Core

let read_input path = In_channel.read_lines path

let create_map input =
  let pairs =
    List.concat_map input ~f:(fun instruction ->
      match String.split ~on:'-' instruction with
      | [ n; rest ] ->
        let rest = String.split ~on:',' rest in
        List.map rest ~f:(fun m ->
          [ Int.of_string n, Int.of_string m; Int.of_string m, Int.of_string n ])
        |> List.concat
      | _ -> raise_s [%message "invalid input"])
  in
  Map.of_alist_multi (module Int) pairs
;;

(* BFS to find minimum distance from target light to an edge light (a light with < 4
   connections) *)
let bfs (target : int) map : int =
  let q = Queue.init 1 ~f:(fun _ -> target, 0) in
  let seen = ref Int.Set.empty in
  let min_depth = ref None in
  while not (Queue.is_empty q) do
    let curr, depth = Queue.dequeue_exn q in
    match Set.mem !seen curr with
    | true -> ()
    | false ->
      seen := Set.add !seen curr;
      let connections = Map.find_exn map curr in
      (match List.length connections < 4 with
       | true ->
         min_depth
         := (match !min_depth with
              | None -> Some depth
              | Some min_depth -> Some (min min_depth depth))
       | false ->
         connections |> List.map ~f:(fun node -> node, depth + 1) |> Queue.enqueue_all q)
  done;
  !min_depth |> Option.value_exn
;;

let solve map =
  Map.keys map
  |> List.map ~f:(fun key -> key, bfs key map)
  |> List.max_elt ~compare:(Comparable.lift Int.compare ~f:snd)
  |> Option.value_exn
;;

let run path =
  let input = read_input path in
  let res = create_map input |> solve in
  print_s [%message "" ~light:(fst res : int) ~depth:(snd res : int)]
;;
