#ifndef YYTOKENTYPE
# define YYTOKENTYPE
   enum yytokentype {
     INT = 258,
     NUM = 259,
     ID = 260,
     PLUS = 261,
     MINUS = 262,
     MUL = 263,
     DIV = 264,
     IF = 265,
     ELIF = 266,
     ELSE = 267,
     END = 268,
     FOR = 269,
     EQ = 270,
     NOTEQUAL = 271,
     GT = 272,
     GE = 273,
     LT = 274,
     LE = 275
   };
#endif



#if ! defined YYSTYPE && ! defined YYSTYPE_IS_DECLARED
typedef union YYSTYPE
{

#line 1 ".\\barser.y"

   long val;
   char* stringValue;



#line 79 "barser.tab.h"
} YYSTYPE;
# define YYSTYPE_IS_TRIVIAL 1
# define yystype YYSTYPE 
# define YYSTYPE_IS_DECLARED 1
#endif

extern YYSTYPE yylval;
