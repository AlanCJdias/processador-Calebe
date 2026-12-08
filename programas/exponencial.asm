.globl main

.text
main:
	# teste: pot(2, 5)
	# entradas: a0 = 2, a1 = 5
	# resultado esperado em a0 (x10): 32 (0x00000020)
	lui  sp, 0x00004	 #aqui é apenas por conta que o professor definiu 
	addi sp, sp, -4          # sp = 0x00003FFC chega no valor de reset. 

	addi a0, x0, 2           # base = 2
	addi a1, x0, 5           # exp  = 5, resultado: 32
	jal  ra, pot

    ebreak

# pot(base, exp): a0 = base, a1 = exp - retorna base^exp em a0
pot:
	blt  x0, a1, rec         # se exp > 0, continua recursão
	addi a0, x0, 1           # base^0 = 1
	jalr x0, ra, 0

rec:
	addi sp, sp, -16	 # poderia ser apenas 8
	#só que o padrãpo define que sp tenha que ter semrpe um multiplo de 16.
	sw   ra, 12(sp)          # salva endereço de retorno
	sw   a0,  8(sp)          # salva base

	addi a1, a1, -1          # exp - 1
	jal  ra, pot             # a0 = pot(base, exp - 1)

	lw   t0,  8(sp)          # recupera base
	lw   ra, 12(sp)          # recupera retorno
	addi sp, sp, 16

	mul  a0, t0, a0          # a0 = base * pot(base, exp - 1)
	jalr x0, ra, 0