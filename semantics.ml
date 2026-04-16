open Ast
open Ast.IR
open Baselib

exception Error of string * Lexing.position

let expr_pos expr =
  match expr with
  | Syntax.Int i  -> i.pos
  | Syntax.Bool b  -> b.pos
  | Syntax.Var v -> v.pos
  | Syntax.Call c -> c.pos

let errt expected given pos =
  raise (Error (Printf.sprintf "expected %s but got %s"
                  (string_of_t expected)
                  (string_of_t given),
                pos))

let rec analyze_expr expr env =
  match expr with
  | Syntax.Int n -> Int n.value, Int_t
  | Syntax.Bool b -> Bool b.value, Bool_t
  | Syntax.Var v ->
     if Env.mem v.name env then
       Var v.name, Env.find v.name env
     else
       raise (Error (Printf.sprintf "variable '%s' not found" v.name,
                     v.pos))
  | Syntax.Call c ->
    match Env.find_opt c.func env with
    | Some (Func_t (rt, ats)) ->
       if List.length ats != List.length c.args then
         raise (Error (Printf.sprintf "expected %d args but got %d"
                         (List.length ats) (List.length c.args), c.pos)) ;

       let args = List.map2 (fun eat a -> let aa, ats = analyze_expr a env in 
                                          if ats = eat then aa
                                          else errt eat ats (expr_pos a)) ats c.args in
       Call (c.func, args), rt
    | Some _ -> raise (Error (Printf.sprintf "'%s' is not a function" c.func,
                              c.pos))
    | None -> raise (Error (Printf.sprintf "function '%s' not defined" c.func,
                            c.pos))

let rec analyze_instr env instr =
  match instr with
    | Syntax.Decl d ->
      let nenv = Env.add d.name d.base_t env in Decl d.name, nenv
    | Syntax.Assign a ->
      (match Env.find_opt a.var env with
      | None -> raise (Error (Printf.sprintf "variable '%s' not found" a.var, a.pos))
      | Some t -> let ae, et = analyze_expr a.expr env in
        if et = t then Assign (a.var, ae), env
        else errt t et (expr_pos a.expr))
    | Syntax.Condi c ->
      let condi, condi_type = analyze_expr c.expr env in
        if condi_type <> Bool_t then
          raise (Error ("condition must be a boolean", expr_pos c.expr));
      let if_block = analyze_block c.b1 env in
      let then_block = analyze_block c.b2 env in 
      Condi (condi, if_block, then_block), env
    
    | Syntax.While w ->
      let ae, et = analyze_expr w.cond env in
      if et <> Bool_t then 
        raise (Error ("Condition loop must be boolean", w.pos));
      let body_block = analyze_block w.body env in
      While (ae, body_block), env

    | Syntax.Return r -> 
      let ae, _ = analyze_expr r.expr env in
      Return ae, env
and analyze_block block env =
  match block with
    | [] -> []
    | instr :: rest ->
      let ai, new_env = analyze_instr env instr in
      ai :: (analyze_block rest new_env)

let analyze parsed =
  analyze_block parsed Baselib._types_