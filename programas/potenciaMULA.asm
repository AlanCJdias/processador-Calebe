.globl main

.text
main:
	lui  sp, 0x00004
	addi sp, sp, -4          # sp = 0x00003FFC (SP_INIT)

	addi a0, x0, 5           # exp = 5 -> espera-se 2^5 = 32 (0x00000020)
	jal  ra, pot2

	# Resultado final em a0 = 32 (0x00000020)
	ebreak

# ----------------------------------------------------------------------------
# int pot2(int exp)  retorna potencias de 2.
# tem que usar a minha extensão MULa
# sem ela, isso daqi vai dar erro.
# ----------------------------------------------------------------------------

pot2:
	blt  x0, a0, rec         # se exp > 0, vai para o passo recursivo
	addi a0, x0, 1           # caso base: 2^0 = 1
	jalr x0, ra, 0

rec:

	addi sp, sp, -16
	sw   ra, 12(sp)          # salva apenas 'ra' (nao precisa salvar a base)

	addi a0, a0, -1          # exp - 1
	jal  ra, pot2            # ao voltar, a0 = 2**(exp - 1)

	lw   ra, 12(sp)          # restaura 'ra'
	addi sp, sp, 16
	
	#professor, é aqui que o senhor define a base.
	# o senhor deve trocar esse nop pelo cídifo que o senhor que fazer.
	# o opcode é o custom 0 (0001011)
	#o rd é o 10000
	#funct3 é 000
	#o rd1 é o 10000
	# e nos ultimos 12 bits, você passa o valor da base. 
	
	#deixo um atalho para poder mudar a base livrimente:
	
	#002	5050B
	
	# os últimos 5 não muda. o senhor pode mudar a base para receber qualquer coisa com aqueles 3 iniciais que está 002.
	# pode fazer divisão e qualquer coisa do tipo, entretando esse não é o foco desse código atual.
	
	# mula a0, a0, 2         #é aqui que entra a minha extensão.
	nop 			 # eu vou adicionar lá no .hex
    
	jalr x0, ra, 0