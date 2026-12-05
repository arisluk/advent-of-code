open! Core

let read_input path =
  In_channel.read_lines path |> List.map ~f:(fun line -> String.to_list line)

let is_wildcard char = Char.equal char '?'

let get_chunk input ~pos ~len =
  let length = List.length input in
  let available = length - pos in
  List.sub input ~pos ~len:(min len available)
  @ List.init (max 0 (len - available)) ~f:(fun _ -> '?')

let solve input =
  Sequence.init (List.length input) ~f:(fun i -> i + 1)
  |> Sequence.iter_until
       ~f:(fun len ->
         let substring = ref (List.sub input ~pos:0 ~len) in
         let iterations = (List.length input / len) + 1 in
         let res =
           Sequence.init iterations ~f:(fun i -> i * len)
           |> Sequence.for_all ~f:(fun pos ->
                  let curr_chunk = get_chunk input ~pos ~len in
                  substring :=
                    List.map2_exn !substring curr_chunk ~f:(fun a b ->
                        match (is_wildcard a, is_wildcard b) with
                        | true, false -> b
                        | _, _ -> a);
                  List.for_all2_exn !substring curr_chunk ~f:(fun a b ->
                      is_wildcard a || is_wildcard b || Char.equal a b))
         in
         if res then Stop (Some len) else Continue ())
       ~finish:(fun _ -> None)

let run path =
  let input = read_input path in
  let res =
    List.fold input ~init:0 ~f:(fun sum barcode ->
        sum + (solve barcode |> Option.value ~default:0))
  in
  print_s [%message (res : int)]
