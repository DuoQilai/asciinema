# GCC and LLVM compiler test for the A210 SODIMM V2.
# Configure non-interactive SSH on both hops before recording.
# RuyiSDK: 0.50.0; gnu-ruyisdk: 0.20260625.0; llvm-ruyisdk: 22.1.8-ruyi.20260625.

#$ expect \$
ssh -o BatchMode=yes -t tiaoban 'exec bash -i' || exit
#$ expect \$
ssh -o BatchMode=yes -t a210 'exec bash -i' || exit
#$ expect \$

cat /etc/os-release
#$ expect \$
uname -a
#$ expect \$
clear
#$ expect \$
cat /proc/device-tree/model && echo
#$ expect \$
#$ snapshot device-model
clear
#$ expect \$
cat /proc/cpuinfo
#$ expect \$
#$ snapshot device-cpuinfo

ruyi venv -t 'gnu-ruyisdk(==0.20260625.0)' manual venv-gnu-ruyisdk-a210-sodimm-v2
#$ expect \$
. venv-gnu-ruyisdk-a210-sodimm-v2/bin/ruyi-activate
#$ expect \$
riscv64-ruyisdk-linux-gnu-gcc -v
#$ expect 16\.1\.1
#$ expect \$
cat > hello.c <<'EOF'
#include <stdio.h>

int main() {
    printf("Hello, World!\n");
    return 0;
}
EOF
#$ expect \$
clear
#$ expect \$
riscv64-ruyisdk-linux-gnu-gcc hello.c -o hello-gcc && ./hello-gcc
#$ expect Hello, World!
#$ expect \$
#$ snapshot gcc-hello
git clone https://github.com/eembc/coremark
#$ expect \$
cd coremark
#$ expect \$
make CC=riscv64-ruyisdk-linux-gnu-gcc XCFLAGS="-mcpu=xt-c920" compile
#$ expect \$
clear
#$ expect \$
mv coremark.exe coremark-gcc && ./coremark-gcc
#$ expect Correct operation validated\.
#$ expect CoreMark 1\.0\s*:\s*[0-9]
#$ expect \$
#$ snapshot gcc-coremark
cd .. && ruyi-deactivate
#$ expect \$

ruyi venv -t 'llvm-ruyisdk(==22.1.8-ruyi.20260625)' manual --sysroot-from 'gnu-ruyisdk(==0.20260625.0)' venv-llvm-ruyisdk-a210-sodimm-v2
#$ expect \$
. venv-llvm-ruyisdk-a210-sodimm-v2/bin/ruyi-activate
#$ expect \$
clang -v
#$ expect 22\.1\.8
#$ expect \$
clear
#$ expect \$
clang hello.c -o hello-llvm && ./hello-llvm
#$ expect Hello, World!
#$ expect \$
#$ snapshot llvm-hello
cd coremark && make clean
#$ expect \$
make CC=clang XCFLAGS="-march=rv64imafdcv_zicntr_zicsr_zifencei_zihpm_zba_zbb_zbs_sscofpmf_svpbmt" compile
#$ expect \$
clear
#$ expect \$
mv coremark.exe coremark-llvm && ./coremark-llvm
#$ expect Correct operation validated\.
#$ expect CoreMark 1\.0\s*:\s*[0-9]
#$ expect \$
#$ snapshot llvm-coremark
cd .. && ruyi-deactivate
#$ expect \$

exit
#$ expect \$
exit
#$ expect \$
