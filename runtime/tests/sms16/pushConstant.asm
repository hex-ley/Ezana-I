.LOGICAL        $6000
.include "../../sources/isomer-16.asm"
.include "../testing.asm"

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"
                #LoadImmediateAt ISOMER.SP, $0FFE
                
                JSR ISOMER.start_execution
                #PHIMM 255
                #PHIMM 256
                #PHIMM $FEAF
                #PHIMM $3412
                #VMEXT

                #TestcaseEnd

* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL