#!/bin/sh
apm | grep 'AC Line status' | awk '{print $4}'
