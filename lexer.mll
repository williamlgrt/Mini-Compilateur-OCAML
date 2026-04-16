{
  open Lexing
  open Parser

  exception Error of char
}

let num = ['0'-'9']
let alpha = ['a'-'z' 'A'-'Z']
let identifier = alpha (alpha | num | '-' | '_')*

rule token = parse
| eof              { Lend }
| [ ' ' '\t' ]     { token lexbuf }
| '\n'             { Lexing.new_line lexbuf; token lexbuf }
| num+ as n        { Lint (int_of_string n) }

| '+'              { Ladd }
| '-'              { Lsub }
| '*'              { Lmul }
| '/'              { Ldiv }
| ';'              { Lvr }
| '('              { Lopar }
| ')'              { Lfpar }
| '{'              { Loacc }
| '}'              { Lfacc }
| "true"           { Lbool (true)}
| "false"          { Lbool (false)}
| '%'              { Lmod }
| "&&"             { Land }
| "||"             { Lor }
| '!'              { Lnot }
| '<'              { Linf }
| '>'              { Lsup }
| "return"         { Lreturn }
| "int"            { Ldecl (Int_t)}
| "bool"           { Ldecl (Bool_t)}
| '='              { Lassign }
| "if"             { Lif }
| "else"           { Lelse }
| "while"          { Lwhile }
| "print_int"      { Lprint_int }
| "print_bool"     { Lprint_bool }
| "scann"          { Lread }

| identifier as v  { Lvar (v)}
| _ as c           { raise (Error c) }