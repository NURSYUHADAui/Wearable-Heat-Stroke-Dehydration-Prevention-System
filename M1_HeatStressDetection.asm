# BICS 2304 - Computer Architecture & Assembly Language (CAAL)
# Project : Wearable Heat Stroke & Dehydration Prevention System
# Module  : 1 - Heat Stress Detection
# Do By: Nur Akalili Dahlia binti Nazli 2416464

# REGISTER MAP:
#   $s0  = heartRate          (user input: Beats Per Minute)
#   $s1  = bodyTemp           (user input: Core Temperature in °C)
#   $s2  = HR_THRESHOLD (130)  (Heart Rate threshold, constant)
#   $s3  = TEMP_THRESHOLD (38) (Temperature threshold, constant)
#   $t0  = temporary / comparison
# ================================================================
        .data

# --- Project Header Strings ---
str_title:      .asciiz "\n========================================================\n"
str_proj:       .asciiz " Wearable Heat Stroke & Dehydration Prevention System\n"
str_module:     .asciiz " MODULE 1: Heat Stress Detection\n"

# --- Input Prompts ---
str_hr_prompt:   .asciiz "\nEnter Heart Rate value (BPM): "
str_temp_prompt: .asciiz "Enter Body Temperature value (°C): "

# --- Status Outputs ---
str_critical:   .asciiz "\n[Status: TAKE BREAK]\n"
str_rest_alert: .asciiz "[Alert: MANDATORY REST REQUIRED!]\n"
str_safe:       .asciiz "\n[Status: SAFE]\n"

# --- Supporting Output Messages ---
str_check:      .asciiz " >> Checking conditions: Is Heart Rate > 130 BPM AND Temp > 38°C?\n"
str_not_met:    .asciiz " >> NO. Sensor conditions are stable. Displaying [Status: SAFE].\n"
str_reached:    .asciiz " >> YES! Both thresholds exceeded. Critical heat stress detected!\n"
str_vibration:  .asciiz " >> Triggering Haptic Vibration Motor! (Hardware: ON)\n"

# --- Loop Control ---
str_again:      .asciiz "\nContinue monitoring? (1 = Yes, 0 = No): "
str_end:        .asciiz "\n====================================================\n Module 1 ended. Stay safe and cool!\n====================================================\n"

# --- Constants ---
HR_THRESHOLD:   .word 130       # Critical Heart Rate > 130 BPM
TEMP_THRESHOLD: .word 38        # Critical Temperature > 38 °C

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

        li      $v0, 4
        la      $a0, str_title
        syscall

        # --- Initialize threshold constants into saved registers ---
        lw      $s2, HR_THRESHOLD   # $s2 = 130
        lw      $s3, TEMP_THRESHOLD # $s3 = 38

# ================================================================
# READ_SENSORS: Top of monitoring loop
# ================================================================
read_sensors:
        # Prompt and read Heart Rate (BPM)
        li      $v0, 4
        la      $a0, str_hr_prompt
        syscall

        li      $v0, 5              # read integer
        syscall
        move    $s0, $v0            # $s0 = heartRate

        # Prompt and read Body Temperature (°C)
        li      $v0, 4
        la      $a0, str_temp_prompt
        syscall

        li      $v0, 5              # read integer
        syscall
        move    $s1, $v0            # $s1 = bodyTemp

# ================================================================
# DECISION LOGIC: Is Heart Rate > 130 AND Temp > 38?
# ================================================================
check_thresholds:
        li      $v0, 4
        la      $a0, str_check
        syscall

        # Condition 1: Is Heart Rate > 130? 
        # If heartRate ($s0) <= 130 ($s2), condition fails -> safe
        ble     $s0, $s2, condition_not_met

        # Condition 2: Is Temp > 38?
        # If bodyTemp ($s1) <= 38 ($s3), condition fails -> safe
        ble     $s1, $s3, condition_not_met

# ================================================================
# YES BRANCH: Both conditions met (HR > 130 AND Temp > 38)
# Trigger Mandatory Rest, Turn Vibration Motor ON, Status = CRITICAL
# ================================================================
condition_met:
        li      $v0, 4
        la      $a0, str_reached
        syscall

        # Simulate turning the vibration motor hardware ON
        li      $v0, 4
        la      $a0, str_vibration
        syscall

        # Display [Status: CRITICAL]
        li      $v0, 4
        la      $a0, str_critical
        syscall

        # Display [Alert: MANDATORY REST REQUIRED!]
        li      $v0, 4
        la      $a0, str_rest_alert
        syscall

        j       ask_continue        # Jump directly to loop control

# ================================================================
# NO BRANCH: One or both thresholds not exceeded
# Display [Status: SAFE]
# ================================================================
condition_not_met:
        li      $v0, 4
        la      $a0, str_not_met
        syscall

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

        li      $v0, 5              # read integer decision
        syscall
        move    $t0, $v0

        beqz    $t0, end_module     # If user enters 0, exit program
        j       read_sensors        # Else if 1, loop back to read sensors

# ================================================================
# END: Exit module safely
# ================================================================
end_module:
        li      $v0, 4
        la      $a0, str_end
        syscall

        li      $v0, 10             # Exit syscall code
        syscall
