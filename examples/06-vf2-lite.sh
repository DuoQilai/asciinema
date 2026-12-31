# Run with the repository's asciinema expect command on the recording host.
# The SSH alias vf2-lite and ~/vf2-coremark.tar on the board are prepared first.
#$ expect \$
ssh -o BatchMode=yes -o LogLevel=ERROR -t vf2-lite 'exec env LC_ALL=C PS1="vf2> " bash --noprofile --norc -i' || exit 1
#$ expect vf2>[\x20]\z
clear
#$ expect vf2>
cat /proc/device-tree/model && echo
#$ expect StarFive VisionFive 2 Lite
#$ expect vf2>
#$ snapshot device-model
cat /etc/os-release
#$ expect vf2>
uname -a | sed -E 's/(Mon|Tue|Wed|Thu|Fri|Sat|Sun) [A-Z][a-z]{2} +[0-9]{1,2} [0-9:]{8} [A-Z]+( [0-9]{4})?/[build time hidden]/g'
#$ expect vf2>
clear
#$ expect vf2>
cat /proc/cpuinfo
#$ expect vf2>
#$ snapshot device-cpuinfo

work=$(mktemp -d "$HOME/vf2-test.XXXXXX") && cd "$work" && tar -xf "$HOME/vf2-coremark.tar" || exit 1
#$ expect vf2>
ruyi venv -t 'gnu-ruyisdk(==0.20260625.0)' manual venv-gnu-ruyisdk || exit 1
#$ expect vf2>
. venv-gnu-ruyisdk/bin/ruyi-activate || exit 1
#$ expect vf2>
command -v riscv64-ruyisdk-linux-gnu-gcc
#$ expect vf2>
riscv64-ruyisdk-linux-gnu-gcc -v
#$ expect gcc version 16\.1\.1
#$ expect vf2>
cat > hello.c <<'EOF'
#include <stdio.h>

int main(void) {
    puts("Hello, World!");
    return 0;
}
EOF
#$ expect vf2>
clear
#$ expect vf2>
riscv64-ruyisdk-linux-gnu-gcc hello.c -o hello-gcc && ./hello-gcc
#$ expect Hello, World!
#$ expect vf2>
#$ snapshot gcc-hello
cd coremark && make CC=riscv64-ruyisdk-linux-gnu-gcc XCFLAGS="-march=rv64gc_zba_zbb" compile && mv coremark.exe coremark-gcc || exit 1
#$ expect vf2>
clear
#$ expect vf2>
./coremark-gcc
#$ expect Correct operation validated\.
#$ expect CoreMark 1\.0\s*:\s*[0-9]
#$ expect vf2>
#$ snapshot gcc-coremark
cd .. && ruyi-deactivate
#$ expect vf2>

ruyi venv -t 'llvm-ruyisdk(==22.1.8-ruyi.20260625)' manual --sysroot-from 'gnu-ruyisdk(==0.20260625.0)' venv-llvm-ruyisdk || exit 1
#$ expect vf2>
. venv-llvm-ruyisdk/bin/ruyi-activate || exit 1
#$ expect vf2>
command -v clang
#$ expect vf2>
clang -v
#$ expect clang version 22\.1\.8
#$ expect vf2>
clear
#$ expect vf2>
clang hello.c -o hello-llvm && ./hello-llvm
#$ expect Hello, World!
#$ expect vf2>
#$ snapshot llvm-hello
cd coremark && make clean && make CC=clang XCFLAGS="-march=rv64gc_zba_zbb" compile && mv coremark.exe coremark-llvm || exit 1
#$ expect vf2>
clear
#$ expect vf2>
./coremark-llvm
#$ expect Correct operation validated\.
#$ expect CoreMark 1\.0\s*:\s*[0-9]
#$ expect vf2>
#$ snapshot llvm-coremark
cd .. && ruyi-deactivate
#$ expect vf2>
exit 0
#$ expect \$
