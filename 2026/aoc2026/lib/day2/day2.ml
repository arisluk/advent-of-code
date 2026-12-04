open! Core

let read_input path = In_channel.read_all path |> String.to_list

let waypoints =
  List.mapi [ 'r'; 'o'; 'y'; 'g'; 'b'; 'v' ] ~f:(fun i v -> (v, i))
  |> Char.Map.of_alist_exn

let get_distance input =
  let length = Map.length waypoints in
  List.folding_map input ~init:0 ~f:(fun curr_pos next ->
      let next_pos = Map.find_exn waypoints next in
      let jump_dist =
        match next_pos > curr_pos with
        | true -> next_pos - curr_pos
        | false -> length - curr_pos + next_pos
      in
      (next_pos, jump_dist))
  |> List.sum (module Int) ~f:Fn.id

let rearrange input =
  let freq_map =
    List.fold input ~init:Char.Map.empty ~f:(fun map char ->
        Map.update map char ~f:(Option.value_map ~default:1 ~f:succ))
  in
  let order = [ 'r'; 'v'; 'b'; 'g'; 'y'; 'o' ] in
  List.concat_map order ~f:(fun char ->
      Map.find freq_map char
      |> Option.value_map ~default:[] ~f:(fun v ->
             List.init v ~f:(fun _ -> char)))

let solve input = rearrange input |> get_distance

let run path =
  let input = read_input path in
  let res = solve input in
  print_s [%message (res : int)]
