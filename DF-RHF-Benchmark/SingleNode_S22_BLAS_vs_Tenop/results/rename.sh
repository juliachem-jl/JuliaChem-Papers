#!/bin/bash
for f in *.data; do
    # echo "$f" 
    mv -- ${f} "${f//S22_Static_vs_dynamic_/S22_BLASvTensor_}"
    # "${f%.txt}.pdf"
done
