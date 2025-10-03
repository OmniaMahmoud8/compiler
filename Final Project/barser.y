%union {
    long val;
    char* stringValue;
}

%token INT NUM ID PLUS MINUS MUL DIV IF ELIF ELSE END FOR EQ NOTEQUAL GT GE LT LE
%type <val> e f t bool_expression expression TYPE NUM
%type <stringValue> ID1 ID
%left PLUS MINUS
%left MUL DIV
%start program

%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    #include <math.h>  

    int yylex(void);
    void yyerror(char *); 
    extern FILE *yyin;
    extern FILE *yyout;
    FILE *yyError;

    int no_of_var = 0;

    struct variable_struct {
        char var_id[30];
        int var_type;
        int ival;
    } variable[500];

    // دالة للبحث عن المتغير باستخدام اسم المتغير
    int search_id(char X[30]) {
        for (int i = 0; i < no_of_var; i++) {
            if (!strcmp(variable[i].var_id, X)) {
                return 1;
            }
        }
        return 0;
    }

    // دالة لتحديد نوع المتغير
    void set_type_id(int x, char X[30]) {
        for (int i = 0; i < no_of_var; i++) {
            if (variable[i].var_type == -1) {
                variable[i].var_type = x;
                strcpy(variable[i].var_id, X);
            }
        }
    }

    // دالة للحصول على فهرس المتغير
    int get_id_index(char X[30]) {
        for (int i = 0; i < no_of_var; i++) {
            if (!strcmp(variable[i].var_id, X)) {
                return i;
            }
        }
        return -1;
    }

%}

%%

program:
    code {
        fprintf(yyout, "\n----- Valid code -----\n");
        fprintf(yyout, "\nVariables counter: %d\n", no_of_var);

        for (int i = 0; i < no_of_var; i++) {
            fprintf(yyout, "%s  : type --> ", variable[i].var_id);
            if (variable[i].var_type == 1) {
                fprintf(yyout, "integer   value --> %d", variable[i].ival);
            }
            fprintf(yyout, "\n");
        }
    }
    ;

code:
    defintion code { ; }
    | assignment code { ; }
    | condition code { ; }
    | for_loop code { ; }
    | { ; }
    ;

condition: 
    IF '(' bool_expression ')' ':' code else_if else END {
        fprintf(yyout, "\nif block found\n");
        if ($3 == 1) {
            fprintf(yyout, "\nif condition is TRUE\n");
        } else {
            fprintf(yyout, "\nif condition is FALSE\n");
        }
    }
    ;

else_if:
    ELIF '(' bool_expression ')' ':' code else_if {
        fprintf(yyout, "\nelif block found\n");
        if ($3 == 1) {
            fprintf(yyout, "\nelif condition is TRUE\n");
        } else {
            fprintf(yyout, "\nelif condition is FALSE\n");
        }
    }
    | 
    ;

else:
    ELSE ':' code {
        fprintf(yyout, "\nelse block is found\n");
    }
    |
    ;

for_loop:
    FOR '(' assignment bool_expression ';' expression ';' ')' '{' code '}' {
        fprintf(yyout, "\nfor loop block found\n");
    }
    | FOR '(' defintion bool_expression ';' expression ';' ')' '{' code '}' {
        fprintf(yyout, "\nfor loop block found\n");
    }
    ;

bool_expression:
    expression EQ expression {
        $$ = ($1 == $3) ? 1 : 0;
    }
    | expression NOTEQUAL expression {
        $$ = ($1 != $3) ? 1 : 0;
    }
    | expression GT expression {
        $$ = ($1 > $3) ? 1 : 0;
    }
    | expression GE expression {
        $$ = ($1 >= $3) ? 1 : 0;
    }
    | expression LT expression {
        $$ = ($1 < $3) ? 1 : 0;
    }
    | expression LE expression {
        $$ = ($1 <= $3) ? 1 : 0;
    }
    ;

defintion:
    TYPE ID1 '=' expression ';' {
        set_type_id($1, $2);
        int i = get_id_index($2);
        if (variable[i].var_type == 1) {
            variable[i].ival = $4;
            fprintf(yyout, "with value: %d ", variable[i].ival);
        }
        fprintf(yyout, "defined successfully.\n");
    }
    | TYPE ID1 ';' {
        set_type_id($1, $2);
        int i = get_id_index($2);
        if (variable[i].var_type == 1) {
            variable[i].ival = 0;
            fprintf(yyout, "with value: %d ", variable[i].ival);
        }
        fprintf(yyout, "defined successfully.\n");
    }
    ;

TYPE: 
    INT {
        $$ = 1;
        fprintf(yyout, "\nvariable type: int, ");
    }
    ;

ID1:
    ID1 ',' ID {
        if (search_id($3) == 0) {
            fprintf(yyout, "name: %s, ", $3);
            strcpy(variable[no_of_var].var_id, $3);
            variable[no_of_var].var_type = -1;
            no_of_var++;
        } else {
            fprintf(yyout, "\nvariable is already defined\n");
        }
    }
    | ID {
        if (search_id($1) == 0) {
            fprintf(yyout, "name: %s, ", $1);
            strcpy(variable[no_of_var].var_id, $1);
            variable[no_of_var].var_type = -1;
            no_of_var++;
        } else {
            fprintf(yyout, "\nvariable is already defined\n");
        }
        strcpy($$, $1);
    }
    ;

assignment:
    ID '=' expression ';' {
        if (search_id($1) == 1) {
            int i = get_id_index($1);
            fprintf(yyout, "\nAssigned in %s: ", variable[i].var_id);
            if (variable[i].var_type == 1) {
                variable[i].ival = $3;
                fprintf(yyout, "integer value: %d \n", variable[i].ival);
            }
        } else {
            yyerror("variable is not defined\n");
        }
    }
    ;

expression:
    e {
        $$ = $1;
    }
    ;

e:
    e PLUS f {
        $$ = $1 + $3;
    }
    | e MINUS f {
        $$ = $1 - $3;
    }
    | f {
        $$ = $1;
    }
    | e PLUS PLUS {
        $$ = $1 + 1;
    }
    | e MINUS MINUS {
        $$ = $1 - 1;
    }
    | PLUS PLUS e {
        $$ = $3 + 1;
    }
    | MINUS MINUS e {
        $$ = $3 - 1;
    }
    ;

f:
    f MUL t {
        $$ = $1 * $3;
    }
    | f DIV t {
        if ($3 != 0) {
            $$ = $1 / $3;
        }
    }
    | t {
        $$ = $1;
    }
    ;

t:
    '(' e ')' {
        $$ = $2;
    }
    | ID {
        int id_index = get_id_index($1);
        if (id_index == -1) {
            yyerror("variable is not defined");
        } else {
            if (variable[id_index].var_type == 1) {
                $$ = variable[id_index].ival;
            }
        }
    }
    | NUM {
        $$ = $1;
    }
    ;

%%

void yyerror(char *s) {
    fprintf(yyError, "%s\r\n", s);
}

int main(void) {
    yyin = fopen("input.txt", "r");
    yyout = fopen("out.txt", "w");
    yyError = fopen("outError.txt", "w");
    yyparse();
    fclose(yyin);
    fclose(yyout);
    fclose(yyError);
    return 0;
}
