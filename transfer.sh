#!/usr/bin/env bash

set -o pipefail

usage() {
    echo "Usage:"
    echo "  transfer receive <port> [-o <output>]"
    echo "  transfer send <file> <ip> <port>"
    exit 1
}

if ! command -v nc >/dev/null 2>&1; then
    echo "Error: netcat (nc) is not installed." >&2
    exit 1
fi

has_pv() {
    command -v pv >/dev/null 2>&1
}

case "$1" in
    receive)
        port="$2"
        output="output"

        if [[ $# -eq 4 && "$3" == "-o" ]]; then
            output="$4"
        elif [[ $# -ne 2 ]]; then
            usage
        fi

        echo "Listening on port $port..."

        if has_pv; then
            nc -l -p "$port" | pv > "$output"
        else
            nc -l -p "$port" > "$output"
        fi

        status=$?

        if [[ $status -eq 0 ]]; then
            echo "Transfer finished."
            echo "Saved to: $(realpath -- "$output")"
        else
            echo "Transfer failed." >&2
        fi

        exit "$status"
        ;;

    send)
        [[ $# -eq 4 ]] || usage

        file="$2"
        ip="$3"
        port="$4"

        if [[ ! -f "$file" ]]; then
            echo "Error: File '$file' not found." >&2
            exit 1
        fi

        echo "Sending $file to $ip:$port..."

        if has_pv; then
            pv -- "$file" | nc -w 1 "$ip" "$port"
        else
            nc -w 1 "$ip" "$port" < "$file"
        fi

        status=$?

        if [[ $status -eq 0 ]]; then
            echo "Transfer finished."
        else
            echo "Transfer failed." >&2
        fi

        exit "$status"
        ;;
        
    *)
        usage
        ;;
esac
