# change to point towards your local c65 binary
C65_PATH			= ../../../Software/c65/c65

# \/ do not modify below \/
TASS_COMMON_ARGS	= --mw65c02 --nostart --quiet
TASS_SIMLBL_ARGS	= --labels ../.output/labels.txt --vice-labels
TASS_DISASM_ARGS	= -L ../.output/disasm.txt
TASS_OUTPUT_ARGS	= -o ../.output/test.bin

64TASS				= @64tass ${TASS_COMMON_ARGS} ${TASS_DISASM_ARGS} ${TASS_OUTPUT_ARGS}
C65					= @${C65_PATH} -g -r ../.output/test.bin

STYLE_BOLD			= \033[1m
COLOR_GREEN			= \033[0;32m
COLOR_RED			= \033[0;33m
COLOR_RESET			= \033[0m

default_message:
	@echo "> $(COLOR_RED)no test case specified !$(COLOR_RESET)"
	@echo "> choose one of the following:"
	@echo "\ttest_pushConstant"
	@echo "\ttest_pushIndirect"
	@echo "\ttest_pullIndirect"
	@echo "\ttest_calcAddition"
	@echo "\ttest_calcSubtraction"
	@echo "\ttest_compLessThan"
	@echo "\ttest_compGreaterThan"
	@echo "\ttest_funcFibonacci"
	@echo "\ttest_funcMultiply"
	@echo "\ttest_funcDivide"

clean:
	rm -f ../.output/disasm.txt
	rm -f ../.output/labels.txt
	rm -f ../.output/test.bin
	rm -f .c65
	clear
	@echo "> $(COLOR_GREEN)deleted assembler and simulator output$(COLOR_RESET)"

# MARK: \/ test cases below \/
test_pushConstant:
	${64TASS} sms16/pushConstant.asm
	${C65}

test_pushIndirect:
	${64TASS} sms16/pushIndirect.asm
	${C65}

test_pullIndirect:
	${64TASS} sms16/pullIndirect.asm
	${C65}

test_calcAddition:
	${64TASS} sms16/calcAddition.asm
	${C65}

test_calcSubtraction:
	${64TASS} sms16/calcSubtraction.asm
	${C65}

test_compLessThan:
	${64TASS} sms16/compLessThan.asm
	${C65}

test_compGreaterThan:
	${64TASS} sms16/compGreaterThan.asm
	${C65}

test_funcFibonacci:
	${64TASS} sms16/funcFibonacci.asm
	${C65}

test_funcMultiply:
	${64TASS} sms16/funcMultiply.asm
	${C65}

test_funcDivide:
	${64TASS} sms16/funcDivide.asm
	${C65}

.PHONY: default_message
.PHONY: clean
.PHONY: test_pushConstant
.PHONY: test_vmsystem
.PHONY: test_pushIndirect
.PHONY: test_pullIndirect
.PHONY: test_calcAddition
.PHONY: test_calcSubtraction
.PHONY: test_compLessThan
.PHONY: test_compGreaterThan
.PHONY: test_funcFibonacci
.PHONY: test_funcMultiply
.PHONY: test_funcDivide
