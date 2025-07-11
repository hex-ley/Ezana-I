.LOGICAL        $6000
.include "../../sources/isomer-16.asm"
.include "../testing.asm"

MAIN            ;; ---> inspect memory
                ;;      with "mem 1000"
                #LoadImmediateAt ISOMER.SP,  $0FFE
                #LoadImmediateAt ISOMER.LCL, $1030

                JSR ISOMER.start_execution

                #PHIMM $1234            ;   4660
                #PLLCL 0                ;
                #PHIMM $AFFE            ; -20482
                #PLLCL 1                ;
                #PHIMM $0000            ;      0
                #PLLCL 2                ;
                #PHIMM $1000            ;   4096
                #PLLCL 3                ;
                #PHIMM $0001            ;      1
                #PLLCL 4                ;
                #PHIMM $FF00            ;   -256
                #PLLCL 5                ;
                #PHIMM $00FF            ;    255
                #PLLCL 6                ;
                #PHIMM $FFFF            ;     -1
                #PLLCL 7                ;

                #PHLCL 0                ;   x1234
                #PHLCL 1                ; - xAFFE
                #WDSUB                  ; = x6236

                #PHLCL 1                ;   xAFFE
                #PHLCL 0                ; - x1234
                #WDSUB                  ; = x9DCA

                #PHLCL 1                ;   xAFFE
                #PHLCL 2                ; - x0000
                #WDSUB                  ; = xAFFE

                #PHLCL 2                ;   x0000
                #PHLCL 1                ; - xAFFE
                #WDSUB                  ; = x5002

                #PHLCL 5                ;   xFF00
                #PHLCL 6                ; - x00FF
                #WDSUB                  ; = xFE01

                #PHLCL 2                ;   x0000
                #PHLCL 4                ; - x0001
                #WDSUB                  ;
                #PHLCL 6                ; - x00FF
                #WDSUB                  ; = xFF00

                #PHLCL 3                ;   x1000
                #PHLCL 0                ; - x1234
                #WDSUB                  ; = xFDCC

                #PHLCL 0                ;   x1234
                #PHLCL 3                ; - x1000
                #WDSUB                  ; = x0234

                #VMEXT

                #TestcaseEnd

* = $FFFC
.WORD MAIN
.WORD 0
.ENDLOGICAL
