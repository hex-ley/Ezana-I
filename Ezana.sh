#!/bin/bash

print() {
    local color=''
    local reset='\033[0m'

    case $1 in
        bold)
            color='\033[1m'
            ;;

        redbold)
            color='\033[1;31m'
            ;;

        greenbold)
            color='\033[1;32m'
            ;;

        green)
            color='\033[32m'
            ;;

        yellow)
            color='\033[33m'
            ;;

        *)
            echo "$@"
            return
            ;;
    esac

    printf "%b\n" "${color}${*:2}${reset}"
}

show_usage() {
    print bold Usage:
    print "$0" translate /path/to/vmcode/
    print "$0" cleanup
    exit 1
}

assert_installed() {
    local missing=()

    for tool in "$@"
    do
        if ! command -v "$tool" >/dev/null 2>&1
        then
            missing+=("$tool")
        fi
    done

    if (( ${#missing[@]} > 0 ))
    then
        print redbold Following Tools are required,
        print redbold but missing on your System:

        for tool in "${missing[@]}"
        do
            print "- $tool"
        done
        exit 1
    fi
}





main() {
    case $1 in



        translate)
            # check tool installation
            assert_installed 64tass swift make

            # check directory path
            if (( $# != 2 ))
            then
                show_usage
            fi

            # copy vm files into temporary folder
            declare script_dir
            declare source_dir
            declare target_dir

            script_dir=$( dirname -- "$( readlink -f -- "$0"; )"; )
            source_dir=$( readlink -f "$2" )
            target_dir="$script_dir/temporary/vmfiles"

            printf "%-29s %s\n" "... copying files from: " "$source_dir"
            printf "%-29s %s\n" "... into:               " "$target_dir"

            rm -rf "$target_dir"
            mkdir -p "$target_dir"
            if [ -z "$( ls -A "$source_dir" )" ]
            then
                print redbold "... source directory is empty"
                exit 1
            fi
            if ! cp "$source_dir/"*".vm" "$target_dir"
            then
                print redbold "... could not copy vmfiles"
                exit 1
            fi

            # build (swift) ezana translator
            print "... building Ezana"
            if make translator >/dev/null 2>&1
            then
                print green "... build successful"
            else
                print redbold "... build failed"
                print redbold ">>> check temporary/swift.log"
                exit 1
            fi
            
            # generate assembly from vmfiles
            local logfile="$script_dir/temporary/ezana.log"

            print "... translating into assembly"
            rm -f "$logfile"
            if make assembly >/dev/null 2>&1
            then
                print green "... translation successful"
            else
                print redbold "... translation failed"
                print redbold ">>> check temporary/ezana.log"
                exit 1
            fi

            # copy runtime into temporary folder
            declare ezana_dir
            declare build_dir

            ezana_dir="$script_dir/runtime/sources"
            build_dir="$script_dir/temporary/assembly"

            printf "%-29s %s\n" "... copying files from: " "$ezana_dir"
            printf "%-29s %s\n" "... into:               " "$build_dir"

            rm -rf "$build_dir"
            mkdir -p "$build_dir"
            if ! cp "$ezana_dir/"*".asm" "$build_dir"
            then
                print redbold "... could not copy runtime assembly"
                exit 1
            fi
            if ! mv "$script_dir/temporary/usercode.asm" "$build_dir"
            then
                print redbold "... could not copy usercode assembly"
                exit 1
            fi

            # assembling into final ROM
            print "... assembling binary"
            if make binary >/dev/null 2>&1
            then
                print green "... assembly successful"
            else
                print redbold "... assembly failed"
                print redbold ">>> check temporary/64tass.log"
                exit 1
            fi

            # copy binary into top level
            if ! cp "$script_dir/temporary/ROM.bin" "$script_dir"
            then
                print redbold "... could not copy binary"
                exit 1
            else
                print greenbold ">>> the binary is located in: $script_dir"
            fi

            exit 0
            ;;



        cleanup)
            declare script_dir
            script_dir=$( dirname -- "$( readlink -f -- "$0"; )"; )

            print yellow ... deleting generated output
            rm -rf "$script_dir/.vscode"
            rm -rf "$script_dir/temporary"
            rm -f "$script_dir/ROM.bin"
            print greenbold ">>> deleted generated output"

            exit 0
            ;;



        *)
            show_usage
            ;;

    esac
}

main "$@"
