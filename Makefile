CC = arm-none-eabi-gcc

#sets variable CC . What this does is, instead of compiling code to run on laptop, it tells the system to use the "cross-compiler" built for the ARM Cortex processors.


# Added standard lwIP include paths (adjust based on your actual folder structure)
CFLAGS = -mcpu=cortex-m4 -mthumb -O0 -g -Wall \
         -Iinclude -Iconfig -Ifreertos -Ifreertos/include -Inetwork \
         -Ilwip/include -Ilwip/include/ipv4 \
         -mfloat-abi=hard -mfpu=fpv4-sp-d16 -D__FPU_PRESENT=1
# Added map file generation

# -mcpu=cortex-m4 -mthumb : Tells the compiler to generate machine code strictly for the Cortex-M4 chip using the Thumb instruction set
# -O0 - It tells the compiler not to rearrange or delete any code to make it faster.
# -g :  Adds debug symbols so as to step through the code later in QEMU/GDB

#-Wall : Turns on "All Warnings" so the compiler alerts you to sloppy code or typos 


# -I Flags or Include flags : Map for the compiler.  -Iinclude , -Ifreertos -Iconfig tells the compiler to check inside include/ , freertos/ , config/ folders before giving up and throwing an error. Without it, the compiler does not know where that is. 

LDFLAGS = -mcpu=cortex-m4 -mthumb -T linker/stm32.ld -nostartfiles -Wl,-Map=main.elf.map -Wl,--defsym=end=_ebss -mfloat-abi=hard -mfpu=fpv4-sp-d16 -D__FPU_PRESENT=1 --specs=nosys.specs
#The FPU  Setup : It forces the compiler to use hardware registers for math instead of software emulation.

# -T linker/stm32.ld is the memory map. It tells the linker exactly where Flash memory starts and where RAM starts.

# -nostartfiles : This tells the linker to not use the default C startup sequence. instead the custom assembly file startup_stm32.s is used to boot the chip.

# --specs=nosys.specs : The baremetal flag that prevents the linker from crashing when it realizes there is no Windows/ Linux OS to handle commands like printf or exit 

# -W1 , -Map=main.elf.map : Generates a .map text file

# Source files
# Source files



C_SOURCES = \
src/main.c \
src/key_task.c \
src/ntp_task.c \
src/speech_task.c \
network/lwip_init.c \
network/ntp_client.c \
network/netif_qemu.c \
freertos/tasks.c \
freertos/queue.c \
freertos/list.c \
freertos/heap_4.c \
freertos/port.c \
lwip/core/init.c \
lwip/core/def.c \
lwip/core/udp.c \
lwip/core/memp.c \
lwip/core/netif.c \
lwip/core/pbuf.c \
lwip/core/ipv4/ip4.c \
lwip/core/ipv4/ip4_addr.c \
lwip/core/mem.c \
lwip/core/timeouts.c \
lwip/core/inet_chksum.c \
lwip/core/dns.c \
lwip/core/ip.c \
lwip/core/ipv4/icmp.c \
lwip/core/ipv4/etharp.c \
lwip/core/ipv4/ip4_frag.c \
lwip/netif/ethernet.c \
lwip/core/ipv4/dhcp.c \
lwip/core/ipv4/acd.c \
lwip/api/tcpip.c \
lwip/api/api_lib.c \
lwip/api/api_msg.c \
lwip/api/err.c \
lwip/api/netbuf.c
# ... Make sure to add your lwIP core source files here ...

ASM_SOURCES = startup/startup_stm32.s

# Object files
OBJECTS = $(C_SOURCES:.c=.o) $(ASM_SOURCES:.s=.o)

# Output
TARGET = main.elf

# Default rule
all: $(TARGET)

# Compile C files
%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

# Compile ASM
%.o: %.s
	$(CC) $(CFLAGS) -c $< -o $@

# Link
$(TARGET): $(OBJECTS)
	$(CC) $(OBJECTS) $(LDFLAGS) -o $(TARGET)

# Clean
clean:
	rm -f $(OBJECTS) $(TARGET) $(TARGET).map
