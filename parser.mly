%{
  open Ast
  open Ast.Syntax
%}

%token <int> Lint
%token Lend
%token <bool> Lbool
%token <string> Lvar
%token <Ast.base_t> Ldecl
%token Ladd Lfpar
%token Lsub
%token Ldiv
%token Loacc
%token Lmul
%token Lmod
%token Loacc
%token Lfacc
%token Lopar
%token Lfpar
%token Lvr

%token Lprint_int Lprint_bool Lread
%token Lwhile
%token Land Lor Lnot
%token Linf Lsup
%token Lreturn Lif Lelse Lassign Lvr Lend

%left Ladd Lsub
%left Lmul Ldiv Lmod
%left Lnot Land Lor
%left Lsup Linf
%left Lprint_int Lprint_bool

%start prog

%type <Ast.Syntax.block> prog

%%

prog:
  | block Lend { $1 }
;

expr:
  | Lint { 
      Int { value = $1 ; pos = Parsing.rhs_start_pos 1 } 
    }
  | Lbool { 
      Bool { value = $1 ; pos = Parsing.rhs_start_pos 1 } 
    }
  | Lvar { 
      Var { name = $1 ; pos = Parsing.rhs_start_pos 1 } 
    }
  | Lopar expr Lfpar { $2 }

  | expr Ladd expr { 
      Call { func = "_add"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | expr Lsub expr { 
      Call { func = "_sub"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | expr Lmul expr { 
      Call { func = "_mul"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | expr Ldiv expr { 
      Call { func = "_div"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | expr Lmod expr { 
      Call { func = "_mod"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | expr Land expr { 
      Call { func = "_and"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | expr Lor expr { 
      Call { func = "_or"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | Lnot expr { 
      Call { func = "_not"; args = [$2]; pos = Parsing.rhs_start_pos 1 } 
    }
  | expr Linf expr { 
      Call { func = "_inf"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | expr Lsup expr { 
      Call { func = "_sup"; args = [$1; $3]; pos = Parsing.rhs_start_pos 2 } 
    }
  | Lprint_int expr { 
      Call { func = "_print_int"; args = [$2]; pos = Parsing.rhs_start_pos 1 } 
    }
  | Lprint_bool expr { 
      Call { func = "_print_bool"; args = [$2]; pos = Parsing.rhs_start_pos 1 } 
    }
  | Lread { 
      Call { func = "_read"; args = []; pos = Parsing.rhs_start_pos 1 } 
    }
;

block:
  | instr block { $1 :: $2 }
  | { [] }
;

instr:
  | Lreturn expr Lvr { 
      Return { expr = $2 ; pos = Parsing.rhs_start_pos 1 } 
    }
  | Ldecl Lvar Lvr { 
      Decl { name = $2; base_t = $1; pos = Parsing.rhs_start_pos 1 }
    }
  | Lvar Lassign expr Lvr { 
      Assign { var = $1; expr = $3; pos = Parsing.rhs_start_pos 2 } 
    }
  | Lif expr Loacc block Lfacc Lelse Loacc block Lfacc { 
      Condi { expr = $2; b1 = $4; b2 = $8; pos = Parsing.rhs_start_pos 1 }
    }
  | Lwhile expr Loacc block Lfacc { 
      While { cond = $2; body = $4; pos = Parsing.rhs_start_pos 1 }
    }
;