# ============================================================
# BICS 2304 - Computer Architecture & Assembly Language (CAAL)
# Project : Wearable Heat Stroke & Dehydration Prevention System
# Module  : Intgration of Module 1 (Heat Stress Detection), Module 2 (Hydration Reminder) and Module 3 (Fall Detection)
# Do By: Nursyuhada Athirah binti Supardi 2414722
#
# REGISTER ALLOCATION:
#   $s0  = heartRate              (M1 input)
#   $s1  = bodyTemp               (M1 input)
#   $s2  = HR_THRESHOLD  (130)    (M1 constant)
#   $s3  = TEMP_THRESHOLD (38)    (M1 constant)
#   $s4  = hydrationTimer         (M2, persists across cycles)
#   $s5  = HYD_THRESHOLD (900)    (M2 constant)
# ============================================================

        .data

# -------------------------------------------------------
# SHARED HEADER STRINGS
# -------------------------------------------------------
str_line:         .asciiz "\n============================================================\n"
str_title:        .asciiz "   Wearable Heat Stroke & Dehydration Prevention System\n"
str_subtitle:     .asciiz "   BICS 2304 | Section 1 | Group Venus\n"
str_members:      .asciiz "   Nursyuhada Athirah (2414722) | Irdina Aliyah (2415246)\n   Nur Adilah (2415666) | Nur Akalili Dahlia (2416464)\n"
str_lecturer:     .asciiz "   Lecturer: Asst. Prof. Hafizah binti Mansor\n"
str_separator:    .asciiz "------------------------------------------------------------\n"
str_read_sensors: .asciiz "\n[SYSTEM] Reading all sensor inputs...\n"

# -------------------------------------------------------
# MODULE 3: Fall Detection Strings
# -------------------------------------------------------
str_m3_header:    .asciiz "\n--- MODULE 3: Fall Detection & Emergency Response ---\n"
str_spike_prompt: .asciiz "[SENSOR - MPU6050] Enter Accelerometer Impact Spike (G-Force, 1-10): "
str_still_prompt: .asciiz "[SENSOR - MPU6050] Enter Post-Impact Movement (0 = No Motion, 1 = Moving): "
str_err_val:      .asciiz "  >> [ERROR] Invalid input. Please enter a valid integer within range.\n"
str_m3_check:     .asciiz "  >> Checking: Is accelerometer spike + zero movement detected?\n"
str_m3_yes:       .asciiz "  >> YES! Severe fall detected. Triggering Immediate SOS!\n"
str_m3_no:        .asciiz "  >> NO. No fall detected. Proceeding to heat stress check.\n"
str_m3_critical:  .asciiz "\n[Status: CRITICAL]\n"
str_sos_alert:    .asciiz "[SOS ALERT] Triggering Immediate SOS!\n"
str_buzzer_act:   .asciiz "  >> [ACTUATOR - Active Buzzer 5V] Sounding continuous alarm!\n"
str_gps_log:      .asciiz "  >> [ACTUATOR - GY-NEO6MV2 GPS] Broadcasting SOS coordinates...\n"
str_end_fall:     .asciiz "\n============================================================\n   SYSTEM HALT: Emergency response complete. Program ended.\n============================================================\n"

str_dialog_title: .asciiz "CRITICAL EMERGENCY BROADCAST"
str_dialog_body:  .asciiz "ALERT! A severe fall impact has been detected.\nWorker exhibits zero post-impact movement.\n\n[SOS SENT]: GPS Coordinates broadcasted to Monitoring Console!\n"

FALL_THRESHOLD:   .word 5        # Severe impact threshold = 5 Gs

# -------------------------------------------------------
# MODULE 1: Heat Stress Detection Strings
# -------------------------------------------------------
str_m1_header:    .asciiz "\n--- MODULE 1: Heat Stress Detection ---\n"
str_hr_prompt:    .asciiz "[SENSOR - Pulse Sensor Amped] Enter Heart Rate (BPM): "
str_temp_prompt:  .asciiz "[SENSOR - DS18B20] Enter Body Temperature (degrees C): "
str_m1_check:     .asciiz "  >> Checking: Is Heart Rate > 130 BPM AND Temp > 38 degrees C?\n"
str_m1_yes:       .asciiz "  >> YES! Both thresholds exceeded. Critical heat stress detected!\n"
str_m1_no:        .asciiz "  >> NO. Heat stress conditions not met.\n"
str_vibration:    .asciiz "  >> [ACTUATOR - 3V Coin Vibration Motor] Mandatory rest haptic alert ON!\n"
str_fan:          .asciiz "  >> [ACTUATOR - 5V DC Cooling Fan 25x25mm] Cooling vest activated! Temp > 38 degrees C.\n"
str_take_break:   .asciiz "\n[Status: TAKE BREAK]\n"
str_rest_alert:   .asciiz "[Alert: MANDATORY REST REQUIRED!]\n"

HR_THRESHOLD:     .word 130      # Critical heart rate > 130 BPM
TEMP_THRESHOLD:   .word 38       # Critical temperature > 38 degrees C

# -------------------------------------------------------
# MODULE 2: Hydration Reminder Strings
# -------------------------------------------------------
str_m2_header:    .asciiz "\n--- MODULE 2: Hydration Reminder ---\n"
str_accel_prompt: .asciiz "[SENSOR - Grove GSR] Enter Acceleration value (0 = inactive, >0 = active): "
str_timer_lbl:    .asciiz "  >> hydrationTimer (seconds): "
str_threshold_lbl:.asciiz "  >> THRESHOLD: 900 seconds (15 minutes)\n"
str_increment:    .asciiz "  >> Active movement detected. Incrementing hydrationTimer...\n"
str_m2_check:     .asciiz "  >> Checking: Has 15 minutes of active movement passed?\n"
str_m2_yes:       .asciiz "  >> YES! 15 minutes reached. Triggering hydration reminder!\n"
str_m2_no:        .asciiz "  >> NOT YET. Timer below threshold.\n"
str_led:          .asciiz "  >> [ACTUATOR - Hydration LED + Vibration Motor] Reminder ON!\n"
str_drink:        .asciiz "\n[Reminder: Drink Water!]\n"
str_reset:        .asciiz "  >> 15-minute counter reset to 0.\n"
str_no_move:      .asciiz "  >> No active movement detected. Timer not incremented.\n"
str_safe:         .asciiz "\n[Status: SAFE]\n"

HYD_THRESHOLD:    .word 900      # 15 minutes = 900 seconds

# -------------------------------------------------------
# LOOP CONTROL
# -------------------------------------------------------
str_again:        .asciiz "\nContinue monitoring? (1 = Yes, 0 = No): "
str_exit:         .asciiz "\n============================================================\n   System shutdown. Stay safe!\n============================================================\n"
str_newline:      .asciiz "\n"

        .text
        .globl  main

# ============================================================
# MAIN: Display header, initialize variables, enter loop
# ============================================================
main:
        # Display project header
        li      $v0, 4
        la      $a0, str_line
        syscall
        li      $v0, 4
        la      $a0, str_title
        syscall
        li      $v0, 4
        la      $a0, str_subtitle
        syscall
        li      $v0, 4
        la      $a0, str_members
        syscall
        li      $v0, 4
        la      $a0, str_lecturer
        syscall
        li      $v0, 4
        la      $a0, str_line
        syscall

        # Initialize all variables
        lw      $s2, HR_THRESHOLD       # $s2 = 130
        lw      $s3, TEMP_THRESHOLD     # $s3 = 38
        li      $s4, 0                  # hydrationTimer = 0
        lw      $s5, HYD_THRESHOLD      # $s5 = 900

# ============================================================
# READ_SENSORS: Loop re-entry point (matches flowchart)
# ============================================================
read_sensors:
        li      $v0, 4
        la      $a0, str_read_sensors
        syscall
        li      $v0, 4
        la      $a0, str_separator
        syscall

# ------------------------------------------------------------
# MODULE 3: Fall Detection (runs first, highest priority)
# ------------------------------------------------------------
        li      $v0, 4
        la      $a0, str_m3_header
        syscall

        jal     module3_fall_detection  # Returns $v1: 1=fall, 0=no fall

        # YES branch: fall detected -> SOS -> END (matches flowchart)
        bnez    $v1, fall_end

# ------------------------------------------------------------
# MODULE 1: Heat Stress Detection (no fall -> check heat stress)
# ------------------------------------------------------------
        li      $v0, 4
        la      $a0, str_m1_header
        syscall

        jal     module1_heat_stress     # Returns $v1: 1=critical, 0=safe

        # YES branch: heat critical -> display TAKE BREAK -> loop
        bnez    $v1, loop_control

# ------------------------------------------------------------
# MODULE 2: Hydration Reminder (no heat stress -> check hydration)
# ------------------------------------------------------------
        li      $v0, 4
        la      $a0, str_m2_header
        syscall

        jal     module2_hydration       # hydrationTimer updated inside

# ------------------------------------------------------------
# LOOP CONTROL: Continue monitoring? (matches flowchart loop-back)
# ------------------------------------------------------------
loop_control:
        li      $v0, 4
        la      $a0, str_again
        syscall

        li      $v0, 5
        syscall
        move    $t0, $v0

        beqz    $t0, system_exit        # 0 = exit
        j       read_sensors            # 1 = loop back to read sensors

# ------------------------------------------------------------
# FALL END: Terminate program after SOS (matches flowchart "End")
# ------------------------------------------------------------
fall_end:
        li      $v0, 4
        la      $a0, str_end_fall
        syscall
        li      $v0, 10
        syscall

# ------------------------------------------------------------
# SYSTEM EXIT: Normal shutdown
# ------------------------------------------------------------
system_exit:
        li      $v0, 4
        la      $a0, str_exit
        syscall
        li      $v0, 10
        syscall


# ============================================================
# SUBROUTINE: module3_fall_detection
# Returns: $v1 = 1 (fall detected -> End), $v1 = 0 (no fall -> continue)
# ============================================================
module3_fall_detection:
        subu    $sp, $sp, 4
        sw      $ra, 0($sp)

m3_poll_spike:
        li      $v0, 4
        la      $a0, str_spike_prompt
        syscall
        li      $v0, 5
        syscall
        move    $t0, $v0                # $t0 = G-Force spike

        blez    $t0, m3_err_spike
        j       m3_poll_stillness

m3_err_spike:
        li      $v0, 4
        la      $a0, str_err_val
        syscall
        j       m3_poll_spike

m3_poll_stillness:
        li      $v0, 4
        la      $a0, str_still_prompt
        syscall
        li      $v0, 5
        syscall
        move    $t1, $v0                # $t1 = post-impact motion (0 or 1)

        bltz    $t1, m3_err_still
        li      $t2, 1
        bgt     $t1, $t2, m3_err_still
        j       m3_evaluate

m3_err_still:
        li      $v0, 4
        la      $a0, str_err_val
        syscall
        j       m3_poll_stillness

m3_evaluate:
        li      $v0, 4
        la      $a0, str_m3_check
        syscall

        lw      $t3, FALL_THRESHOLD     # $t3 = 5
        blt     $t0, $t3, m3_no_fall    # Spike < 5 Gs -> no fall
        bnez    $t1, m3_no_fall         # Still moving -> no fall

m3_fall_true:
        # Display YES message
        li      $v0, 4
        la      $a0, str_m3_yes
        syscall

        # Trigger Immediate SOS
        li      $v0, 4
        la      $a0, str_sos_alert
        syscall

        # Display [Status: CRITICAL]
        li      $v0, 4
        la      $a0, str_m3_critical
        syscall

        # Buzzer actuator
        li      $v0, 4
        la      $a0, str_buzzer_act
        syscall

        # GPS actuator
        li      $v0, 4
        la      $a0, str_gps_log
        syscall

        # MARS popup dialog
        li      $v0, 59
        la      $a0, str_dialog_body
        la      $a1, str_dialog_title
        syscall

        li      $v1, 1                  # Return: fall detected
        j       m3_exit

m3_no_fall:
        li      $v0, 4
        la      $a0, str_m3_no
        syscall
        li      $v1, 0                  # Return: no fall

m3_exit:
        lw      $ra, 0($sp)
        addu    $sp, $sp, 4
        jr      $ra


# ============================================================
# SUBROUTINE: module1_heat_stress
# Returns: $v1 = 1 (critical/take break), $v1 = 0 (safe -> go to M2)
# ============================================================
module1_heat_stress:
        subu    $sp, $sp, 4
        sw      $ra, 0($sp)

        # Read Heart Rate
        li      $v0, 4
        la      $a0, str_hr_prompt
        syscall
        li      $v0, 5
        syscall
        move    $s0, $v0                # $s0 = heartRate

        # Read Body Temperature
        li      $v0, 4
        la      $a0, str_temp_prompt
        syscall
        li      $v0, 5
        syscall
        move    $s1, $v0                # $s1 = bodyTemp

        # Check thresholds
        li      $v0, 4
        la      $a0, str_m1_check
        syscall

        ble     $s0, $s2, m1_safe       # HR <= 130 -> safe
        ble     $s1, $s3, m1_safe       # Temp <= 38 -> safe

m1_critical:
        li      $v0, 4
        la      $a0, str_m1_yes
        syscall

        # Trigger Mandatory Rest Alert - Vibration Motor
        li      $v0, 4
        la      $a0, str_vibration
        syscall

        # Trigger Cooling Vest Fan (Temp > 38 degrees C condition met)
        li      $v0, 4
        la      $a0, str_fan
        syscall

        # Display [Status: TAKE BREAK]
        li      $v0, 4
        la      $a0, str_take_break
        syscall

        li      $v0, 4
        la      $a0, str_rest_alert
        syscall

        li      $v1, 1                  # Return: critical
        j       m1_exit

m1_safe:
        li      $v0, 4
        la      $a0, str_m1_no
        syscall
        li      $v1, 0                  # Return: safe -> proceed to M2

m1_exit:
        lw      $ra, 0($sp)
        addu    $sp, $sp, 4
        jr      $ra


# ============================================================
# SUBROUTINE: module2_hydration
# No return flag needed - always falls through to loop_control
# Uses: $s4 = hydrationTimer (persists across cycles), $s5 = threshold
# ============================================================
module2_hydration:
        subu    $sp, $sp, 4
        sw      $ra, 0($sp)

        # Read acceleration sensor
        li      $v0, 4
        la      $a0, str_accel_prompt
        syscall
        li      $v0, 5
        syscall
        move    $t4, $v0                # $t4 = acceleration input

        # Print current timer
        li      $v0, 4
        la      $a0, str_timer_lbl
        syscall
        li      $v0, 1
        move    $a0, $s4
        syscall
        li      $v0, 4
        la      $a0, str_newline
        syscall
        li      $v0, 4
        la      $a0, str_threshold_lbl
        syscall

        blez    $t4, m2_no_move         # No movement -> safe

m2_increment:
        # Increment timer when acceleration > 0
        li      $v0, 4
        la      $a0, str_increment
        syscall
        add     $s4, $s4, $t4           # hydrationTimer += acceleration value (simulates elapsed seconds)

        # Print updated timer
        li      $v0, 4
        la      $a0, str_timer_lbl
        syscall
        li      $v0, 1
        move    $a0, $s4
        syscall
        li      $v0, 4
        la      $a0, str_newline
        syscall

m2_check_threshold:
        li      $v0, 4
        la      $a0, str_m2_check
        syscall

        blt     $s4, $s5, m2_not_yet    # timer < 900 -> not yet

m2_remind:
        # YES: 15 minutes passed -> trigger reminder
        li      $v0, 4
        la      $a0, str_m2_yes
        syscall

        li      $v0, 4
        la      $a0, str_led
        syscall

        # Display [Reminder: Drink Water!]
        li      $v0, 4
        la      $a0, str_drink
        syscall

        # Reset 15-minute counter
        li      $s4, 0
        li      $v0, 4
        la      $a0, str_reset
        syscall

        j       m2_exit

m2_not_yet:
        li      $v0, 4
        la      $a0, str_m2_no
        syscall
        j       m2_display_safe         # Jump directly to SAFE, skip no_move message

m2_no_move:
        li      $v0, 4
        la      $a0, str_no_move
        syscall

m2_display_safe:
        # Display [Status: SAFE]
        li      $v0, 4
        la      $a0, str_safe
        syscall

m2_exit:
        lw      $ra, 0($sp)
        addu    $sp, $sp, 4
        jr      $ra
