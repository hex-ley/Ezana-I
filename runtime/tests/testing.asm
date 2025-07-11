LoadImmediateAt .macro address, immediate
                LDA #<(\immediate)
                STA \address
                LDA #>(\immediate)
                STA \address + 1
                .endmacro

TestcaseEnd     .macro
                LDA #$FF
                LDX #$FF
                LDY #$FF
                BRK
                .endmacro
