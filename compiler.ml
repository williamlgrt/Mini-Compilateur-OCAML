open Ast.IR
open Mips

module Env = Map.Make(String)

let push reg = [ Addi (SP, SP, -4); 
               Sw (reg, Mem (SP, 0)) ]
let pop  reg = [ Lw (reg, Mem (SP, 0)); 
                 Addi (SP, SP, 4) ]

let rec compile_expr e env =
  match e with
  | Int n   -> [ Li (V0, n) ]
  | Bool b  -> [ Li (V0, if b then 1 else 0) ]
  | Var v   -> [ Lw (V0, Env.find v env)]
  | Call (f, args) ->
     (match f, args with
      | "_add", [e1; e2] ->
           compile_expr e1 env
           @ push V0
           @ compile_expr e2 env
           @ pop T0
           @ [ Add (V0, T0, V0) ]
      | "_sub", [e1; e2] ->
           compile_expr e1 env @ push V0 @ compile_expr e2 env @ pop T0
           @ [ Sub (V0, T0, V0) ]
      | "_mul", [e1; e2] ->
           compile_expr e1 env @ push V0 @ compile_expr e2 env @ pop T0
           @ [ Mul (V0, T0, V0) ]
      | "_div", [e1; e2] ->
           compile_expr e1 env @ push V0 @ compile_expr e2 env @ pop T0
           @ [ Div (V0, T0, V0) ]
      | _ ->
         let ca = List.map (fun a ->
                       compile_expr a env
                       @ [ Addi (SP, SP, -4)
                         ; Sw (V0, Mem (SP, 0)) ])
                    args in
         List.flatten ca
         @ [ Jal f
           ; Addi (SP, SP, 4 * (List.length args)) ]
     )

let rec compile_instr i (code, env, fpo, counter) =
  match i with
    | Decl v ->
      (code,
       Env.add v (Mem (FP, -fpo)) env,
       fpo + 4,
       counter)
    | Assign (v, e) ->
      (code
       @ compile_expr e env
       @ [Sw (V0, Env.find v env)],
       env,
       fpo,
       counter)
    | Return e -> 
      (code
       @ compile_expr e env,
       env,
       fpo,
       counter)
    | Condi (c, t, e) ->
      let id = string_of_int counter in
      let (ct_code, _, _, ct_counter) = compile_block t ([], env, fpo, counter + 1) in
      let (ce_code, _, _, ce_counter) = compile_block e ([], env, fpo, ct_counter + 1) in
      (code
       @ compile_expr c env
       @ [ Beqz (V0, "else" ^ id) ]
       @ ct_code
       @ [ B ("endif" ^ id)
         ; Label ("else" ^ id) ]
       @ ce_code
       @ [ Label ("endif" ^ id) ],
       env,
       fpo,
       ce_counter)
    | While (cond, body) ->
      let id = string_of_int counter in
      let (body_code, _, _, body_counter) = compile_block body ([], env, fpo, counter + 1) in
      (code
       @ [ Label ("loop" ^ id) ]       
       @ compile_expr cond env         
       @ [ Beqz (V0, "endloop" ^ id) ] 
       @ body_code                     
       @ [ B ("loop" ^ id)             
         ; Label ("endloop" ^ id) ],   
       env,
       fpo,
       body_counter)

and compile_block b (code, env, fpo, counter) =
  match b with
    | [] -> (code, env, fpo, counter)
    | i :: r ->
      compile_block r (compile_instr i (code, env, fpo, counter))

let compile prog =
  let (code, _, fpo, _) = compile_block prog ([], Env.empty, 8, 1) in

  { text = Baselib.builtins
  @ [ Label "main"
    ; Addi (SP, SP, -fpo)      
    ; Sw (RA, Mem (SP, fpo - 4)) 
    ; Sw (FP, Mem (SP, fpo - 8)) 
    ; Addi (FP, SP, fpo - 4) ]   
  @ code                     
  @ [ Lw (RA, Mem (FP, 0))    
    ; Lw (FP, Mem (FP, -4))      
    ; Addi (SP, SP, fpo)  
    ; Jr (RA) ]
    ; data = [] }