%{
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

void yyerror(const char *s) { fprintf(stderr, "Error: %s\n", s); }
int yylex(void);

typedef struct { double r, i; } Complex;

Complex c_add(Complex a, Complex b) { return (Complex){a.r+b.r, a.i+b.i}; }
Complex c_sub(Complex a, Complex b) { return (Complex){a.r-b.r, a.i-b.i}; }
Complex c_mul(Complex a, Complex b) {
    return (Complex){a.r*b.r - a.i*b.i, a.r*b.i + a.i*b.r};
}
double c_mod(Complex a) { return sqrt(a.r*a.r + a.i*a.i); }

double factorial(double n) {
    if (n < 0) return -1;
    double r = 1;
    for (int i = 1; i <= (int)n; i++) r *= i;
    return r;
}
%}

%union { double fval; }

%token <fval> FLOAT
%token SQRT LOG SIN COS TAN SQUARE FACT
%token CADD CSUB CMUL CMOD EOL

%type <fval> expr real_part
%left '+' '-'
%left '*' '/'
%right '^'
%right UMINUS

%%

input: /* empty */ | input line;

line:
    expr EOL      { printf("= %.4f\n\n", $1); }
  | complex_op EOL
  | EOL          { printf(">> "); }
;

expr:
    FLOAT                          { $$ = $1; }
  | expr '+' expr                  { $$ = $1 + $3; }
  | expr '-' expr                  { $$ = $1 - $3; }
  | expr '*' expr                  { $$ = $1 * $3; }
  | expr '/' expr                  { $$ = $3 == 0 ? (yyerror("Division by zero"), 0) : $1/$3; }
  | expr '^' expr                  { $$ = pow($1, $3); }
  | '-' expr %prec UMINUS          { $$ = -$2; }
  | '(' expr ')'                   { $$ = $2; }
  | SQRT '(' expr ')'              { $$ = $3 < 0 ? (yyerror("sqrt of negative"), 0) : sqrt($3); }
  | LOG '(' expr ')'               { $$ = $3 <= 0 ? (yyerror("log of non-positive"), 0) : log($3); }
  | SIN '(' expr ')'               { $$ = sin($3 * M_PI/180); }
  | COS '(' expr ')'               { $$ = cos($3 * M_PI/180); }
  | TAN '(' expr ')'               { $$ = tan($3 * M_PI/180); }
  | SQUARE '(' expr ')'            { $$ = $3 * $3; }
  | FACT '(' expr ')'              {
        double r = factorial($3);
        $$ = r < 0 ? (yyerror("factorial of negative"), 0) : r;
    }
;

complex_op:
    CADD '(' real_part ',' real_part ',' real_part ',' real_part ')' {
        Complex a = { $3, $5 }, b = { $7, $9 };
        Complex r = c_add(a, b);
        printf("= %.4f + %.4fi\n\n", r.r, r.i);
    }
  | CSUB '(' real_part ',' real_part ',' real_part ',' real_part ')' {
        Complex a = { $3, $5 }, b = { $7, $9 };
        Complex r = c_sub(a, b);
        printf("= %.4f + %.4fi\n\n", r.r, r.i);
    }
  | CMUL '(' real_part ',' real_part ',' real_part ',' real_part ')' {
        Complex a = { $3, $5 }, b = { $7, $9 };
        Complex r = c_mul(a, b);
        printf("= %.4f + %.4fi\n\n", r.r, r.i);
    }
  | CMOD '(' real_part ',' real_part ')' {
        Complex a = { $3, $5 };
        printf("= %.4f\n\n", c_mod(a));
    }
;

real_part: FLOAT { $$ = $1; };

%%

int main(void) {
    printf("\n");
    printf("|---------------------------------------------------\n");
    printf("|             ADVANCED CALCULATOR                  |\n");
    printf("|--------------------------------------------------|\n");
    printf("| Features:                                        |\n");
    printf("| - Basic: +, -, *, /, ^                           |\n");
    printf("| - Scientific: sqrt(), log(), sin(), cos(), tan() |\n");
    printf("| - Advanced: square(), fact()                     |\n");
    printf("| - Complex Numbers:                               |\n");
    printf("|   - CADD(a,b,c,d) : Complex Addition             |\n");
    printf("|   - CSUB(a,b,c,d) : Complex Subtraction          |\n");
    printf("|   - CMUL(a,b,c,d) : Complex Multiplication       |\n");
    printf("|   - CMOD(a,b)     : Complex Modulus              |\n");
    printf("|---------------------------------------------------\n");
    printf("\n");
    printf("Example: CADD(3,4,1,2) ||| (3+4i) + (1+2i) = 4+6i\n\n");
    printf(">> ");

    yyparse();
    return 0;
}
