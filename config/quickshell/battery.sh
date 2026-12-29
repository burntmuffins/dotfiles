#!/bin/sh
#apm | grep '%' | awk 'NR==1{print $4}' | sed 's/%//'
apm | grep '%' | awk 'NR==1{print $4}'
