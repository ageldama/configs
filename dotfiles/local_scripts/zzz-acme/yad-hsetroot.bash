#!/usr/bin/env bash

COLOR=$(yad --color)
EXITCODE=$?

if [[ $EXITCODE -eq 0 ]]; then
    hsetroot -solid $COLOR
fi

