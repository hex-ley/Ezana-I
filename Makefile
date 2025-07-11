# \/ do not modify below \/

TASS_COMMON_ARGS	= --mw65c02 --nostart --quiet
TASS_DISASM_ARGS	= -L temporary/disassembly.txt
TASS_OUTPUT_ARGS	= -o temporary/ROM.bin
64TASS				= @64tass ${TASS_COMMON_ARGS} ${TASS_DISASM_ARGS} ${TASS_OUTPUT_ARGS}

STYLE_BOLD			= \033[1m
COLOR_GREEN			= \033[0;32m
COLOR_RED			= \033[0;33m
COLOR_RESET			= \033[0m



default:
	@echo "> $(COLOR_RED)no action specified !$(COLOR_RESET)"
	@echo "> choose one of the following:"
	@echo "    translator       - builds the ezana translator"
	@echo "    assembly         - translates the provided files into assembly"
	@echo "    binary           - builds a ROM image from the generated assembly"
	@echo "    all-clean        - cleans all generated and temporary files"
	@echo "    translator-clean - cleans the ezana translator build files"

translator:
	@swift build --package-path translator/ > temporary/swift.log 2>&1
	@cp translator/.build/debug/ezana temporary/ezana

translator-clean:
	rm -rf translator/.build
	rm -rf translator/.swiftpm
	rm -rf translator/.vscode
	rm -f translator/Package.resolved
	rm -f temporary/ezana

assembly:
	temporary/ezana temporary/vmfiles temporary/usercode.asm>temporary/ezana.log 2>&1

binary:
	${64TASS} temporary/assembly/ROM.asm>temporary/64tass.log 2>&1

all-clean:
	rm -rf .vscode
	rm -rf temporary
	rm -rf translator/.build
	rm -rf translator/.swiftpm
	rm -rf translator/.vscode
	rm -f translator/Package.resolved
	rm -f runtime/usercode.asm


.PHONY: translator
.PHONY: translator-clean
.PHONY: assembly
.PHONY: binary
.PHONY: all-clean
