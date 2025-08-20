%{
#include "calc.tab.h"
#include <stdlib.h>
%}

%%

[ \t\r]+        ;  /* Ignore whitespace */

"sqrt"      return SQRT;
"log"       return LOG;
"sin"       return SIN;
"cos"       return COS;
"tan"       return TAN;
"square"    return SQUARE;
"fact"      return FACT;

"CADD"      return CADD;
"CSUB"      return CSUB;
"CMUL"      return CMUL;
"CMOD"      return CMOD;

[0-9]+(\.[0-9]+)?  { yylval.fval = atof(yytext); return FLOAT; }

[+\-*/^(),]    return yytext[0];  /* Single-character tokens */
\n          return EOL;
.           { printf("Invalid character: %s\n", yytext); }

%%

int yywrap() { return 1; }
