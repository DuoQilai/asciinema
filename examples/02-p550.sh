# GCC and LLVM compiler test for SiFive HiFive Premier P550.
# Run this scenario on the serial host after the board has booted and logged in.
# Set P550_SERIAL_DEVICE if the serial device differs from the July setup.
# Keep tio line timestamps disabled and use a terminal with room for all CPU information.
# RuyiSDK: 0.50.0; gnu-ruyisdk: 0.20260625.0; llvm-ruyisdk: 22.1.8-ruyi.20260625.

#$ expect \$
tio --mute --script 'tio.write("\r")' -b 115200 "${P550_SERIAL_DEVICE:-/dev/cu.usbserial-2102}"
#$ expect \$[ ]
cat /etc/os-release
#$ expect \$[ ]
uname -a | sed -E 's/ (Mon|Tue|Wed|Thu|Fri|Sat|Sun) .+ [0-9]{4} / [redacted] /'
#$ expect \$[ ]
clear
#$ expect \$[ ]
cat /proc/device-tree/model && echo
#$ expect \$[ ]
#$ snapshot device-model
clear
#$ expect \$[ ]
cat /proc/cpuinfo
#$ expect \$[ ]
#$ snapshot device-cpuinfo

ruyi venv -t 'gnu-ruyisdk(==0.20260625.0)' manual venv-gnu-ruyisdk
#$ expect \$[ ]
. venv-gnu-ruyisdk/bin/ruyi-activate
#$ expect \$[ ]
riscv64-ruyisdk-linux-gnu-gcc -v
#$ expect gcc version 16\.1\.1
#$ expect \$[ ]
cat > hello.c <<'EOF'
#include <stdio.h>

int main() {
    printf("Hello, World!\n");
    return 0;
}
EOF
#$ expect \$[ ]
clear
#$ expect \$[ ]
riscv64-ruyisdk-linux-gnu-gcc hello.c -o hello-gcc && ./hello-gcc
#$ expect Hello, World!
#$ expect \$[ ]
#$ snapshot gcc-hello
git clone https://github.com/eembc/coremark
#$ expect \$[ ]
cd coremark
#$ expect \$[ ]
make CC=riscv64-ruyisdk-linux-gnu-gcc XCFLAGS="-march=rv64imafdch_zicsr_zifencei_zca_zcd_zba_zbb" compile
#$ expect \$[ ]
clear
#$ expect \$[ ]
mv coremark.exe coremark-gcc && ./coremark-gcc
#$ expect Correct operation validated\.
#$ expect CoreMark 1\.0\s*:\s*[0-9]
#$ expect \$[ ]
#$ snapshot gcc-coremark
cd .. && ruyi-deactivate
#$ expect \$[ ]

ruyi venv -t 'llvm-ruyisdk(==22.1.8-ruyi.20260625)' manual --sysroot-from 'gnu-ruyisdk(==0.20260625.0)' venv-llvm-ruyisdk
#$ expect \$[ ]
. venv-llvm-ruyisdk/bin/ruyi-activate
#$ expect \$[ ]
clang -v
#$ expect clang version 22\.1\.8
#$ expect \$[ ]
clear
#$ expect \$[ ]
clang hello.c -o hello-llvm && ./hello-llvm
#$ expect Hello, World!
#$ expect \$[ ]
#$ snapshot llvm-hello
cd coremark && make clean
#$ expect \$[ ]
make CC=clang XCFLAGS="-march=rv64imafdch_zicsr_zifencei_zca_zcd_zba_zbb" compile
#$ expect \$[ ]
clear
#$ expect \$[ ]
mv coremark.exe coremark-llvm && ./coremark-llvm
#$ expect Correct operation validated\.
#$ expect CoreMark 1\.0\s*:\s*[0-9]
#$ expect \$[ ]
#$ snapshot llvm-coremark
cd .. && ruyi-deactivate
#$ expect \$[ ]

#$ sendcontrol t
#$ sendcharacter q
#$ expect \$[ ]
