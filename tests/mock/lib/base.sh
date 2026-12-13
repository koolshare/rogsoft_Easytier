#!/bin/sh
ACTION="$1"

alias echo_date='echo "【$(date "+%Y年%m月%d日 %H:%M:%S")】:"'

http_response() {
    echo "$1"
}
