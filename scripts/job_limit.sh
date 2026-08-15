#!/bin/bash

# This is a simple script to help determine a reasonable number of parallel jobs
# to run on a machine with CPU or memory limitations. It takes one optional argument:
# a user's estimate of the maximum memory used by the job, for which 2GB is chosen
# if no value is provided.
#
# Currently this is used during docker compilation.

if [ $# -gt 0 ]; then
  JOB_MEM_SIZE=$1
else
  JOB_MEM_SIZE=2
fi

UNAME_S=$(uname -s)

if [ "$UNAME_S" = "Darwin" ]; then
  # macOS has neither `free` nor `nproc`; hw.memsize/hw.ncpu via sysctl are
  # the portable equivalents.
  TOTAL_MEM_GB=$(($(sysctl -n hw.memsize) / 1024 / 1024 / 1024))
  CPU_JOBS=$(sysctl -n hw.ncpu)
else
  TOTAL_MEM_GB=$(free -g | awk '/^Mem:/{print $2}')
  CPU_JOBS=$(nproc)
fi

MEM_JOBS=$((TOTAL_MEM_GB / JOB_MEM_SIZE))
MEM_JOBS=$((MEM_JOBS < 1 ? 1 : MEM_JOBS))
echo $((MEM_JOBS < CPU_JOBS ? MEM_JOBS : CPU_JOBS))
