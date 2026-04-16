type base_t =
  | Int_t
  | Bool_t
  | Func_t of base_t * base_t list

  let rec string_of_t = function
  | Int_t -> "int"
  | Bool_t -> "bool"
  | Func_t (rt, ats) ->
    Printf.sprintf "(%s) -> %s"
      (String.concat ", " (List.map string_of_t ats))
      (string_of_t rt)

module Syntax = struct
  type expr =
  | Int of { value: int 
           ; pos: Lexing.position }
  | Bool of { value: bool
           ; pos: Lexing.position }
  | Var  of { name: string
           ; pos: Lexing.position }
  | Call of { func: string; args: expr list
           ; pos: Lexing.position }

  type instr =
  | Decl   of { name: string; base_t: base_t
              ; pos: Lexing.position }
  | Assign of { var: string; expr: expr
              ; pos: Lexing.position }
  | Condi of { expr : expr; b1: block; b2: block
             ; pos: Lexing.position }
  | While  of { cond: expr; body: block
             ; pos: Lexing.position }
  | Return of { expr: expr
              ; pos: Lexing.position }

  and block = instr list
end

module IR = struct
  type expr =
    | Int of int
    | Bool of bool
    | Var  of string
    | Call of string * expr list
  type instr =
    | Decl   of string
    | Assign of string * expr
    | Condi of expr * block * block
    | While  of expr * block
    | Return of expr
  and block = instr list
  type def =
    | Func of string * string list * block
end
