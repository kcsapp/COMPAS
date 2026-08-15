#!/bin/bash

# This is a simple script to help determine a reasonable number of parallel jobs
# to run on a machine with CPU or memory limitations. It takes one optional argument:
# a user's estimate of the maximum memory used by the job, for which 2GB is chosen
# if no value is provided.
#
# Currently this is used during docker compilation.

if [ $# -gt 1 ]; then
  JOB_MEM_SIZE=$1
else
  JOB_MEM_SIZE=2
fi

MEM_JOBS=$(($(free -g | awk '/^Mem:/{print $2}') / $JOB_MEM_SIZE))
MEM_JOBS=$((MEM_JOBS < 1 ? 1 : MEM_JOBS))
CPU_JOBS=$(nproc)
echo $((MEM_JOBS < CPU_JOBS ? MEM_JOBS : CPU_JOBS))
