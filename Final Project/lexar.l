%{
	#include <stdio.h>
	#include "barser.tab.h"	
	extern char* strdup(const char*);
	#include <string.h>
%}


%%

"int"													{return(INT);}
"if" 													{return (IF);}
"elif"  											{return (ELIF);}
"else"  											{return (ELSE);}
"end"  												{return (END);}
"for"													{return (FOR);}
[a-zA-z][a-zA-z0-9_]*					{yylval.stringValue = strdup(yytext); return(ID);}
[0-9][0-9]*   								{yylval.val = atoi(yytext); return(NUM);}
"+"     											{return(PLUS);}
"-"     											{return(MINUS);}
"*"     											{return(MUL);}
"/"     											{return(DIV);}
"=="    											{return(EQ);}
"!="    											{return(NOTEQUAL);}
">"     											{return(GT);}
">="    											{return(GE);}
"<"     											{return(LT);}
"<="    											{return(LE);}
"||".*   											{printf("single line cmnt found\n");}
[,:;{}=()~]										{ yylval.stringValue = strdup(yytext); return *yytext;}
[ \n\t]+ 											{;}
.															{ printf("\nunknown character"); }
%%

int yywrap(void) {
	return 1;
}
