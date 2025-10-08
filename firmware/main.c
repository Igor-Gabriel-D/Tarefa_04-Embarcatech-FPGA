#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <irq.h>
#include <uart.h>
#include <console.h>
#include <generated/csr.h>

#define N_ELEMENTS 8

static int64_t dotproduct_sw(int32_t *a, int32_t *b, int n);
static void dotproduct_hw(int32_t *a, int32_t *b, int64_t *result_hw);
static void test_dotproduct(void);

static char *readstr(void)
{
    char c[2];
    static char s[64];
    static int ptr = 0;

    if(readchar_nonblock()) {
        c[0] = readchar();
        c[1] = 0;
        switch(c[0]) {
            case 0x7f:
            case 0x08:
                if(ptr > 0) {
                    ptr--;
                    putsnonl("\x08 \x08");
                }
                break;
            case 0x07:
                break;
            case '\r':
            case '\n':
                s[ptr] = 0x00;
                putsnonl("\n");
                ptr = 0;
                return s;
            default:
                if(ptr >= (sizeof(s) - 1))
                    break;
                putsnonl(c);
                s[ptr++] = c[0];
                break;
        }
    }
    return NULL;
}

static char *get_token(char **str)
{
    char *c, *d;
    c = strchr(*str, ' ');
    if(c == NULL) {
        d = *str;
        *str += strlen(*str);
        return d;
    }
    *c = 0;
    d = *str;
    *str = c + 1;
    return d;
}

static void prompt(void)
{
    printf("RUNTIME>");
}

static void help(void)
{
    puts("Available commands:");
    puts("help         - this command");
    puts("reboot       - reboot CPU");
    puts("led          - led test");
    puts("dot      - run dot product");
}

static void reboot(void)
{
    ctrl_reset_write(1);
}

static void toggle_led(void)
{
    int i;
    printf("invertendo led...\n");
    i = leds_out_read();
    leds_out_write(!i);
}

static int64_t dotproduct_sw(int32_t *a, int32_t *b, int n)
{
    int64_t acc = 0;
    for (int i = 0; i < n; i++)
        acc += (int64_t)a[i] * b[i];
    return acc;
}

static void dotproduct_hw(int32_t *a, int32_t *b, int64_t *result_hw)
{
    // Escrita nos registradores A
    dot_product_a0_write(a[0]);
    dot_product_a1_write(a[1]);
    dot_product_a2_write(a[2]);
    dot_product_a3_write(a[3]);
    dot_product_a4_write(a[4]);
    dot_product_a5_write(a[5]);
    dot_product_a6_write(a[6]);
    dot_product_a7_write(a[7]);

    // Escrita nos registradores B
    dot_product_b0_write(b[0]);
    dot_product_b1_write(b[1]);
    dot_product_b2_write(b[2]);
    dot_product_b3_write(b[3]);
    dot_product_b4_write(b[4]);
    dot_product_b5_write(b[5]);
    dot_product_b6_write(b[6]);
    dot_product_b7_write(b[7]);

    // Inicia a operação
    dot_product_start_write(1);

    // Aguarda finalização
    while(!dot_product_done_read());

    // Desliga start
    dot_product_start_write(0);

    // Lê resultado final
    uint64_t result_raw = dot_product_result_read();
    *result_hw = (int64_t)result_raw;
}

static void test_dotproduct(void)
{
    int32_t a[N_ELEMENTS];
    int32_t b[N_ELEMENTS];
    
    char *input;
    char *token;
    int i;

    // Preenchendo vetor A
    printf("Digite %d elementos do vetor A separados por espaço: ", N_ELEMENTS);
    while ((input = readstr()) == NULL);  // espera o usuário digitar
    for (i = 0; i < N_ELEMENTS; i++) {
        token = get_token(&input);
        if (token == NULL) {
            printf("Número insuficiente. Reinicie o comando.\n");
            return;
        }
        a[i] = strtol(token, NULL, 10);
    }

    // Preenchendo vetor B
    printf("Digite %d elementos do vetor B separados por espaço: ", N_ELEMENTS);
    while ((input = readstr()) == NULL);
    for (i = 0; i < N_ELEMENTS; i++) {
        token = get_token(&input);
        if (token == NULL) {
            printf("Número insuficiente. Reinicie o comando.\n");
            return;
        }
        b[i] = strtol(token, NULL, 10);
    }

    int64_t result_sw = dotproduct_sw(a, b, N_ELEMENTS);
    int64_t result_hw;

    dotproduct_hw(a, b, &result_hw);

    printf("\n==== Teste do Acelerador de Produto Escalar ====\n");

    printf("[SOFTWARE] : %ld\n", (long)result_sw);
    printf("[HARDWARE] : %ld\n", (long)result_hw);

    if (result_sw == result_hw)
        printf("OK: valores iguais.\n");
    else
        printf("ERR: valores diferentes.\n");
}

static void console_service(void)
{
    char *str, *token;
    str = readstr();
    if(str == NULL) return;

    token = get_token(&str);
    if(strcmp(token, "help") == 0)
        help();
    else if(strcmp(token, "reboot") == 0)
        reboot();
    else if(strcmp(token, "led") == 0)
        toggle_led();
    else if(strcmp(token, "dot") == 0)
        test_dotproduct();
    else
        puts("Comando desconhecido. Digite 'help'.");

    prompt();
}

int main(void)
{
#ifdef CONFIG_CPU_HAS_INTERRUPT
    irq_setmask(0);
    irq_setie(1);
#endif
    uart_init();

    printf("Hellorld!\n");
    help();
    prompt();

    while(1)
        console_service();

    return 0;
}

