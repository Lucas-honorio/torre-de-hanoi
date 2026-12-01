global _start ;ponto de entrada do código

;constantes->equ é a mesma coisa que = ou define
SYS_READ    equ 0 ;leitura de dados = 0 
SYS_WRITE   equ 1 ;escrita de dados = 1
SYS_EXIT    equ 60 ;sair do código = 60
STDIN       equ 0 ;entrada = 0
STDOUT      equ 1 ;saída = 1

;para ler dadoas com o teclado -> 0 - 0
;para escrever dados na Tela -> 1 - 1
;para terminar os comandos -> 60 

; posições dentro do modelo da linha "Mova disco X da Torre Y para a Torre Z"
IDX_DISCO   equ 11          ; "Mova disco " tem 11 caracteres
IDX_ORIG    equ 22          ; após " da Torre "
IDX_DEST    equ 37          ; após " para a Torre "

;Mova_disco A da torre X para a torre Y
;01234567890123456789012345678901234567

section .data
;textos pre-prontos, mensagens de erros, titulos e linhas
; db reserva um byte de memoria para cada caractere que está dentro do ""
; o "print na tela é feito assim para o Assembly saber quantos bytes são usados na operação e saber onde parou e vai continuar a proxima operação 
prompt      db "Digite o numero de discos (1-9): "
prompt_len  equ $ - prompt
; 10 na tabela ASCII é o "Enter", para pelar a linha nos proximos comando a serem exibidos 
erro        db "Entrada invalida! Digite um algarismo de 1 a 9.", 10
erro_len    equ $ - erro

; título montado em 3 partes contíguas; o dígito do meio é substituído
titulo      db "Algoritmo da Torre de Hanoi com " ;primiera parte da frase
titulo_n    db "0" ;numero de discos que o usuario digitou
            db " discos", 10 ;segunda parte frase
titulo_len  equ $ - titulo

; modelo da linha de movimento; os campos '0', 'A' e 'C' são sobrescritos
linha       db "Mova disco 0 da Torre A para a Torre C", 10
linha_len   equ $ - linha

fim         db "Concluido!", 10
fim_len     equ $ - fim

section .bss                ; Reserva espaço para usar quando o programa está sendo executado
buffer      resb 16         ; buffer de leitura do teclado reserva 16bytes vazios na memoria

section .text               ;Onde deve ser escrito as instruções do programa

_start:                        ; Aparti daqui deve ser executado as intruções, como o main() do C/C++
    ;pede o número de discos
    mov     rax, SYS_WRITE  ;rax = acomulador => SYS_WRITE = 1, logo rax = 1. "quero escrever"
    mov     rdi, STDOUT     ;rdi = contador => STDOUNT = 1, logo rdi = 1. "na tela"
    mov     rsi, prompt     ;rsi = source index => joga a string de prompt no registrador rsi
    mov     rdx, prompt_len ;rdx = dados(operações) => joga o tamnaho da string de prompt em rdx
    syscall                 ;manda o kernel ler os registradores

    ; mov move de uma variavel para um registrador

    ;lê a entrada do usuário
    mov     rax, SYS_READ  ; SYS_READ =0, define a ação de ler
    mov     rdi, STDIN     ; STDIN = 0, define de onde vai ler, "teclado"
    mov     rsi, buffer    ; mandar guardar o endereço de memoria do valor que foi digitado
    mov     rdx, 16        ; limita o quanto deve ser lido, 16bytes
    syscall                ; manda o kernel ler os registradores

    ;valida: o primeiro caractere deve estar entre '1' e '9'
    movzx   rbx, byte [buffer]      ;movzx é um mov que zera os ultimos bytes da mensagem apenas pegando o primeiro byte
    cmp     rbx, '1'                ;cmp faz um sub invisivel (rbx - 1), se for zero ok, se for menor da erro, se for maior passa 
    jb      entrada_invalida        ;caso cmp der menor, jb pula para entrda inavalida, uma função que mostra mensagem de erro
    cmp     rbx, '9'                ;faz a sub novamente (rbx - 9)
    ja      entrada_invalida        ;caso seja maior, ja pula pra mensagem de erro

    mov     [titulo_n], bl          ; coloca o dígito no título
    sub     rbx, '0'                ; converte ASCII -> número (N)

    ;imprime "Algoritmo da Torre de Hanoi com N discos"
    mov     rax, SYS_WRITE      ;define a ação de escrever
    mov     rdi, STDOUT         ;define onde vai escrever, na "tela"
    mov     rsi, titulo         ;passa o endereço de memoria de onde o texto está guardado
    mov     rdx, titulo_len     ;define o tamanho do do titulo
    syscall                     ;manda o kernel ler os registradoores

    ;hanoi(N, 'A', 'C', 'B')
    mov     rdi, rbx                ; rdi = numero de dicos escolhido pelo usuario
    mov     rsi, 'A'                ; rsi = torre de origem
    mov     rdx, 'C'                ; rdx = torre de destino
    mov     rcx, 'B'                ; rcx = torre auxiliar
    call    hanoi                   ; salva o caminho de volta, salva na pilha o endereço de memoria de onde deve continuar depois de executar a função hanoi e depois da um jump de memoria para hanoi, executando a função 

    ;imprime "Concluido!"
    mov     rax, SYS_WRITE          ;define a ação de escrita
    mov     rdi, STDOUT             ;define o lugar de onde vai escrever, na "tela"
    mov     rsi, fim                ;passa o endereço de memoria da mensagem pre definida "fim"
    mov     rdx, fim_len            ;passa o tamanho da frase a ser exibida na tela 
    syscall                         ;manda o kernel ler os registradores
    jmp     sair                    ;salta para o bloco de codigo "sair" que encerra o codigo

entrada_invalida:
    mov     rax, SYS_WRITE          ;define a ação de escrita
    mov     rdi, STDOUT             ;define o lugar onde vai escrever, na "TELA"
    mov     rsi, erro               ;Passa o endereço de memoria que está a mensagem de erro
    mov     rdx, erro_len           ;define o tamnho da mensagem de erro
    syscall                         ;manda o kernel ler os registradores

sair:
    mov     rax, SYS_EXIT           ;SYS_EXIT = 60; para rax
    xor     rdi, rdi                ;faz a operação de rdi XOR entre rdi e rdi, um XOR de dois numeros iguais força um zero
    syscall                         ;chama o kernel para finalizar o codigo
hanoi:
    cmp     rdi, 0                  ;caso base: nenhum disco para mover
    je      .retorna                ;je -> pula se for igual, finaliza o hanoi sem fazer nenhuma mudança

    ; salva os parâmetros na pilha (a syscall e as chamadas recursivas
    ; destroem os registradores). Layout após os 4 pushes:
    push    rdi         ; rdi = n           => [rsp+24]
    push    rsi         ; rsi = original            => [rsp+16]                 
    push    rdx         ; rdx = destino         => [rsp+8]
    push    rcx         ; rcx = aux         => [rsp]

    ;1 chamada: hanoi(n-1, origem, auxiliar, destino) -> joga o disco para uma torre aux
    dec     rdi                     ; rdi = n-1 => dec vai subitrair 1 de um registrador ou da memoria
    mov     r8, rdx                 ; troca destino <-> auxiliar 
    mov     rdx, rcx                ; rdx = auxiliar (novo destino)
    mov     rcx, r8                 ; rcx = destino  (novo auxíliar)
    call    hanoi                   ; salva onde parou e pula pra outra parte do codigo, de forma recursiva

    ;imprime o movimento ds discos
    mov     rax, [rsp+24]           ; moveo numero do disco n salvo no topo da pilha
    add     al, '0'                 ; número -> caractere ASCII faz o numero + 48 para representar o numero em ASCII
    mov     [linha + IDX_DISCO], al ; vai encaixar o caractere do disco na frase pre-definida em .data
    mov     al, [rsp+16]            ; resgata o nome da torre de origem
    mov     [linha + IDX_ORIG], al  ; combina a frase mais o caractere 
    mov     al, [rsp+8]             ; regata o nome da torre destino 
    mov     [linha + IDX_DEST], al  ; combina o nome da torre destino 

    mov     rax, SYS_WRITE          ;define a função de escrita
    mov     rdi, STDOUT             ;define o lugar onde vai escrever, na "TELA"
    mov     rsi, linha              ;passa o endereço de memoria onde está a texto de movimentar os discos 
    mov     rdx, linha_len          ;define o tamanho do texto de "linhas"
    syscall                         ;manda o kernel ler os registradores

    ;2 chamada: hanoi(n-1, auxiliar, destino, origem) -> leva o disco aux para o destino 
    mov     rdi, [rsp+24]           ; pega o que esta no começo 
    dec     rdi                     ; n-1
    mov     rsi, [rsp]              ; origem  = auxiliar
    mov     rdx, [rsp+8]            ; destino = destino
    mov     rcx, [rsp+16]           ; auxiliar = origem
    call    hanoi                   ; salva onde parou de faz a recursão voltando ao começo do algoritmo novamente

    add     rsp, 32                 ; libera os 32 bytes de memoria de, n, origem, destino e auxiliar 
.retorna:                           ; quando a quantidade de disco é zero,pula pra ca, encerrando o cpdigo
    ret                             ; "return"