.text

.globl main



# Addresses from your Ripes I/O setup

.equ LED_RED, 0xf0000000 # LED 0

.equ LED_GREEN, 0xf0000004 # LED 1

.equ LED_YELLOW, 0xf0000008 # LED 2

.equ SW_BASE, 0xf000000c # Switch register



# Colors (RRGGBB)

.equ RED, 0xFF0000

.equ GREEN, 0x00FF00

.equ YELLOW, 0xFFFF00

.equ OFF, 0x000000



main:

li s0, 0 # Current State: 0=RED, 1=GREEN, 2=YELLOW

li s1, LED_RED

li s2, LED_GREEN

li s3, LED_YELLOW

li s4, SW_BASE



loop:

# --- STEP 1: Check Switches (Manual Override) ---

lw t0, 0(s4)

andi t1, t0, 1 # Switch 0

bnez t1, DO_RED

andi t1, t0, 2 # Switch 1

bnez t1, DO_GREEN



# --- STEP 2: Automatic Cycle Logic ---

li t1, 0

beq s0, t1, DO_RED

li t1, 1

beq s0, t1, DO_GREEN

li t1, 2

beq s0, t1, DO_YELLOW



# Increment state for next time (0->1->2->0)

addi s0, s0, 1

li t1, 3

rem s0, s0, t1

j loop



# --- Light Control Sections ---



DO_RED:

li t2, RED

sw t2, 0(s1)

sw zero, 0(s2)

sw zero, 0(s3)

jal ra, delay # Wait so we can see it

li s0, 1 # Next state should be Green

j loop



DO_GREEN:

sw zero, 0(s1)

li t2, GREEN

sw t2, 0(s2)

sw zero, 0(s3)

jal ra, delay

li s0, 2 # Next state should be Yellow

j loop



DO_YELLOW:

sw zero, 0(s1)

sw zero, 0(s2)

li t2, YELLOW

sw t2, 0(s3)

jal ra, delay

li s0, 0 # Next state should be Red

j loop



# --- Delay Subroutine ---

delay:

# Adjust this constant (5000) to change speed.

# Larger number = Slower light changes.

li t5, 5000

d_loop:

addi t5, t5, -1

bnez t5, d_loop

ret

