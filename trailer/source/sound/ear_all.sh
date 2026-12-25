#!/bin/bash
# ear_all.sh names... : what the game wants to be heard in each scene, three at a time
cd /root/bpn; export PATH=$PATH:/root/bpn/tools/bin
printf '%s\n' "$@" | xargs -P 3 -I{} sh -c 'timeout 300 lune run tools/lune/earshot -- /root/trailer/specs/{}.json /root/trailer/ear/{} > /root/trailer/ear/{}.log 2>&1; grep -h "pictures\|error\|fx " /root/trailer/ear/{}.log | tail -2'
