open! Core

let read_input path = In_channel.read_all path |> String.split ~on:' '

module Action = struct
  type t =
    | Append of int
    | Multiply of int
    | Divide of int
    | Replace of (int * int)
    | Oct
    | Bksp
  [@@deriving sexp_of]

  let create str =
    let str =
      String.strip
        ~drop:(fun char ->
          if Char.(char = '[' || char = ']') then true else false)
        str
    in
    match String.to_list str with
    | [ '*'; n ] -> Multiply (Char.get_digit_exn n) |> Ok
    | [ '/'; n ] -> Divide (Char.get_digit_exn n) |> Ok
    | [ 'o'; 'c'; 't' ] -> Oct |> Ok
    | [ 'b'; 'k'; 's'; 'p' ] -> Bksp |> Ok
    | [ n ] when Char.is_digit n -> Append (Char.get_digit_exn n) |> Ok
    | [ n; '-'; '>'; m ] ->
        Replace (Char.get_digit_exn n, Char.get_digit_exn m) |> Ok
    | _ -> error_s [%message "invalid action"]

  let apply t ~init =
    let applied =
      match t with
      | Append n -> if init = 0 then n else (init * 10) + n
      | Multiply n -> init * n
      | Divide n -> init / n
      | Replace (n, m) ->
          Int.to_string init
          |> String.substr_replace_all ~pattern:(Int.to_string n)
               ~with_:(Int.to_string m)
          |> Int.of_string
      | Oct -> sprintf "%o" init |> Int.of_string
      | Bksp -> init / 10
    in
    if Int.to_string applied |> String.length > 4 then None else Some applied
end

let solve commands =
  let sums = ref Int.Set.empty in
  let rec loop curr =
    List.iter commands ~f:(fun action ->
        let curr = Action.apply action ~init:curr in
        match curr with
        | Some curr ->
            if Set.exists !sums ~f:(fun x -> curr = x) then ()
            else (
              sums := Set.add !sums curr;
              loop curr)
        | None -> ())
  in
  loop 0;
  !sums

let run path =
  let input = read_input path in
  let commands =
    match
      List.map input ~f:(fun button -> Action.create button) |> Or_error.all
    with
    | Ok commands -> commands
    | Error err -> raise_s (Error.sexp_of_t err)
  in
  let res = solve commands |> Set.sum (module Int) ~f:Fn.id in
  print_s [%message (res : int)]
