# BICS 2304 - Computer Architecture & Assembly Language (CAAL)
# Project : Wearable Heat Stroke & Dehydration Prevention System
# Module  : 2 - Hydration Reminder
# Do By: Nur Adilah binti Azri 2415666

# REGISTER MAP:
#   $s0  = hydrationTimer      (seconds of active movement, init=0)
#   $s1  = accelerationSensor  (user input: 0=inactive, >0=active)
#   $s2  = THRESHOLD (900)     (15 minutes * 60 seconds, constant)
#   $t0  = temporary / comparison
# ================================================================
        .data

# --- Project Header Strings ---
str_title:      .asciiz "\n========================================================\n"
str_proj:       .asciiz " Wearable Heat Stroke & Dehydration Prevention System\n"
str_module:     .asciiz " MODULE 2: Hydration Reminder\n"

# --- Input Prompt ---
str_accel_prompt: .asciiz "\nEnter accelerationSensor value (0 = no movement, >0 = active): "

# --- Status Outputs ---
str_safe:       .asciiz "\n[Status: SAFE]\n"
str_drink:      .asciiz "\n[Reminder: Drink Water!]\n"

# --- Supporting Output Messages ---
str_timer_lbl:  .asciiz " \nhydrationTimer (seconds) : "
str_threshold:  .asciiz " THRESHOLD (seconds)      : 900\n"
str_increment:  .asciiz " >> Acceleration detected. Incrementing hydrationTimer...\n"
str_led:        .asciiz " >> Triggering LED/Vibration Reminder!\n"
str_reset:      .asciiz " >> 15-minute counter reset to 0.\n"
str_check:      .asciiz " >> Checking: has 15 minutes of active movement passed?\n"
str_not_yet:    .asciiz " >> Not yet. Displaying [Status: SAFE].\n"
str_reached:    .asciiz " >> YES! 15 minutes reached. Triggering hydration reminder.\n"

# --- Loop Control ---
str_again:      .asciiz "\nContinue monitoring? (1 = Yes, 0 = No): "
str_end:        .asciiz "\n====================================================\n Module 2 ended. Stay hydrated!\n====================================================\n"
str_newline:    .asciiz "\n"

# --- Constants ---
THRESHOLD:      .word 900       # 15 minutes = 900 seconds

        .text
        .globl  main

# ================================================================
# MAIN - Display header, initialize registers, enter monitor loop
# ================================================================
main:
        # --- Display project header ---
        li      $v0, 4
        la      $a0, str_title
        syscall

        li      $v0, 4
        la      $a0, str_proj
        syscall

        li      $v0, 4
        la      $a0, str_module
        syscall

        # --- Initialize registers ---
        li      $s0, 0              # hydrationTimer = 0
        lw      $s2, THRESHOLD      # $s2 = 900 (threshold constant)

# ================================================================
# READ_SENSOR: Top of monitoring loop (maps to "Read sensor inputs")
# ================================================================
read_sensor:
        # Prompt for accelerationSensor input
        li      $v0, 4
        la      $a0, str_accel_prompt
        syscall

        li      $v0, 5              # read integer
        syscall
        move    $s1, $v0            # $s1 = accelerationSensor value

        # Print current timer state
        li      $v0, 4
        la      $a0, str_timer_lbl
        syscall
        li      $v0, 1
        move    $a0, $s0
        syscall
        li      $v0, 4
        la      $a0, str_newline
        syscall

        li      $v0, 4
        la      $a0, str_threshold
        syscall

# ================================================================
# DECISION 1: Is acceleration > 0?
#   YES → increment timer, check 15-minute threshold
#   NO  → Display [Status: SAFE], loop back
# ================================================================
        blez    $s1, display_safe       # if $s1 <= 0, go to SAFE

# ================================================================
# ACTIVE: acceleration > 0
# Increment hydrationTimer ($s0)
# ================================================================
increment_timer:
        li      $v0, 4
        la      $a0, str_increment
        syscall

        add     $s0, $s0, $s1           # hydrationTimer += accelerationSensor value

        # Print updated timer
        li      $v0, 4
        la      $a0, str_timer_lbl
        syscall
        li      $v0, 1
        move    $a0, $s0
        syscall
        li      $v0, 4
        la      $a0, str_newline
        syscall

# ================================================================
# DECISION 2: Has 15 minutes of active movement passed?
#             (hydrationTimer >= THRESHOLD)
#   YES → Trigger reminder, reset timer
#   NO  → Display [Status: SAFE], loop back
# ================================================================
check_threshold:
        li      $v0, 4
        la      $a0, str_check
        syscall

        blt     $s0, $s2, not_yet       # if timer < 900, not yet

# ================================================================
# YES: 15 minutes reached
# Trigger hydration LED/vibration reminder
# Display [Reminder: Drink Water!]
# Reset counter
# ================================================================
trigger_reminder:
        li      $v0, 4
        la      $a0, str_reached
        syscall

        # Trigger LED/vibration (hardware call represented by print)
        li      $v0, 4
        la      $a0, str_led
        syscall

        # Display [Reminder: Drink Water!]  <-- as shown in flowchart
        li      $v0, 4
        la      $a0, str_drink
        syscall

        # Reset 15-minute counter
        li      $s0, 0                  # hydrationTimer = 0

        li      $v0, 4
        la      $a0, str_reset
        syscall

        j       ask_continue            # loop back to sensor read

# ================================================================
# NOT YET: Timer < threshold, no reminder yet
# Display [Status: SAFE]
# ================================================================
not_yet:
        li      $v0, 4
        la      $a0, str_not_yet
        syscall
        j       display_safe            # explicit jump, avoid fall-through from no-movement path

# ================================================================
# SAFE: No movement OR threshold not reached
# Display [Status: SAFE] 
# ================================================================
display_safe:
        li      $v0, 4
        la      $a0, str_safe
        syscall

# ================================================================
# ASK_CONTINUE: Loop control - continue monitoring?
# ================================================================
ask_continue:
        li      $v0, 4
        la      $a0, str_again
        syscall

        li      $v0, 5
        syscall
        move    $t0, $v0

        beqz    $t0, end_module         # if 0, exit
        j       read_sensor             # else loop back

# ================================================================
# END: Exit module
# ================================================================
end_module:
        li      $v0, 4
        la      $a0, str_end
        syscall

        li      $v0, 10                 # exit syscall
        syscall
