.LOGICAL        $6000
.include "../../sources/isomer-16.asm"
.include "../testing.asm"

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"
                #LoadImmediateAt ISOMER.SP,   $0FFE
                #LoadImmediateAt ISOMER.LCL,  $100A
                #LoadImmediateAt ISOMER.ARG,  $1000

                JSR ISOMER.start_execution

                #PHIMM 2
                #FNCAL 1, fibonacci
                #VMEXT
                #TestcaseEnd

testfunc
                #PHIMM $FEAF
                #FNRET







                #PHIMM $62F7 ; return address (check disassembly)
                #PHIMM $AAAA ; dummy LCL
                #PHIMM $BBBB ; dummy ARG
                #PHIMM $CCCC ; dummy THIS
                #PHIMM $DDDD ; dummy THAT
                #PHIMM $FEAF ; dummy return value
                #FNRET
return
                #VMEXT
                #TestcaseEnd





fibonacci       
                #PHARG 0
                #PHIMM 2
                #WDLET
                #IGOTO IF_TRUE0
                #JGOTO IF_FALSE0
IF_TRUE0
                #PHARG 0
                #FNRET
IF_FALSE0
                #PHARG 0
                #PHIMM 1
                #WDSUB
                #FNCAL 1, fibonacci
                #PHARG 0
                #PHIMM 2
                #WDSUB
                #FNCAL 1, fibonacci
                #WDADD
                #FNRET


* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL