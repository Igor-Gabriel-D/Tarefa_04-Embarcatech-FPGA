# Tarefa 04 - SoC com LiteX: Acelerador de Produto Escalar via CSR

## Descrição do Projeto

Este projeto implementa um SoC baseado no framework **LiteX** sobre a **placa Colorlight i5** (target `i9v7.2`) com processador RISC-V, memória SDRAM, UART e outros periféricos padrão.  
O objetivo principal é integrar um **acelerador de hardware para cálculo de produto escalar (dot product)** de dois vetores de 8 elementos de 32 bits cada, utilizando o barramento **CSR** para comunicação com o firmware em C.

O acelerador permite que o produto escalar seja calculado de forma mais eficiente que em software, aproveitando paralelismo e reduzindo o tempo de execução da operação.

---

## Arquitetura do SoC e Mapa de CSR

O SoC é composto por:

- CPU RISC-V (conforme target Colorlight i5/i9)
- Memória SDR SDRAM
- UART para terminal serial
- LEDs e outros periféricos padrão
- Acelerador de produto escalar integrado via CSR

### Acelerador de Produto Escalar

**Especificação:**

- Operação: `result = Σ (A[i] * B[i])` para `i = 0..7`  
- Largura de operandos: 32 bits assinados  
- Resultado: 64 bits assinados  

**Interface via CSR:**

| Nome      | Tipo       | Largura | Descrição                            |
|-----------|------------|---------|--------------------------------------|
| `a0..a7`  | WRITE      | 32 bits | Elementos do vetor A                  |
| `b0..b7`  | WRITE      | 32 bits | Elementos do vetor B                  |
| `start`   | WRITE      | 1 bit   | Inicia o cálculo                      |
| `done`    | READ       | 1 bit   | 1 indica que o cálculo terminou       |
| `result`  | READ       | 64 bits | Resultado do produto escalar          |

**Fluxo de operação:**

1. Escrever os valores de `A` e `B` nos registradores `a0..a7` e `b0..b7`.
2. Setar `start = 1`.
3. Aguardar `done = 1`.
4. Ler `result` para obter o resultado final.

---

## Dependências do Projeto

Para compilar e executar o SoC e o firmware do acelerador de produto escalar, são necessárias as seguintes ferramentas e pacotes:

### Pacotes do sistema (Ubuntu/Debian)

- `automake`
- `autotools-dev`
- `build-essential`
- `ninja-build`
- `git`
- `cmake`
- `python3`
- `python3-pip`
- `wget`

### Toolchains e suítes de FPGA

- **OSS CAD Suite** (Yosys, NextPNR, ECPPACK, etc.)

- **RISC-V Toolchain**

- **LiteX** framework

- **Meson** (para builds adicionais): `pip3 install meson`

