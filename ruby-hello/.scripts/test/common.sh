#!/bin/sh

check_output()
{
    tr -d '\r' < "$1" | grep -Fxq 'Hello, world!'
}
