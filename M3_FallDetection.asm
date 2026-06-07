# =============================================================================================
# BICS 2304 - Computer Architecture & Assembly Language (CAAL)
# Project : Wearable Heat Stroke & Dehydration Prevention System
# Module 3 : Fall Detection & Emergency Response
# Do By: Irdina Aliyah binti Izham 2415246

# HARDWARE MAPPING:
#   - Input: MPU6050 Accelerometer (Simulated via Integer G-Force Input)
#   - Output 1: Active Buzzer 5V (Simulated via Console Warning)
#   - Output 2: GY NEO6MV2 GPS Module (Simulated via MARS Pop-up Message Dialog)
# =============================================================================================

        .data
# --- Sensor Input Prompts ---
str_spike_prompt: .asciiz "\n[SENSOR] Enter Accelerometer Impact Spike (G-Force Integer, e.g. 1-10): "
str_still_prompt: .asciiz "[SENSOR] Enter Post-Impact Movement (0 = Stillness/No Motion, 1 = Moving): "

# --- Input Validation Errors ---
str_err_val:      .asciiz "  >> [ERROR] Invalid input. Please enter a valid integer within range.\n"

# --- Status & Actuator Outputs ---
str_crit_status:  .asciiz "\n>>> USER SAFETY STATUS: [Status: CRITICAL] <<<\n"
str_buzzer_act:   .asciiz "  >> [ACTUATOR] Buzzer: Sounding high-frequency continuous alarm tone!\n"
str_gps_log:      .asciiz "  >> [ACTUATOR] GPS: Extracting coordinates and preparing emergency relay...\n"

# --- High-Priority Pop-up Dialog Box ---
str_dialog_title: .asciiz "CRITICAL EMERGENCY BROADCAST"
str_dialog_body:  .asciiz "ALERT! A severe fall impact has been detected.\nWorker exhibits zero post-impact movement.\n\n[SOS SENT]: GPS Coordinates broadcasted to the Monitoring Console!\n"

# --- Constants ---
THRESHOLD:        .word 5               # Severe Impact Threshold = 5 Gs

        .text
        .globl  fall_detection_module

# =============================================================================================
# SUBROUTINE: fall_detection_module
# Returns:
#   $v1 = Fall Status Flag (1 = Fall Detected/Program Exits, 0 = No Fall/Proceed to Module 1)
# =============================================================================================
fall_detection_module:
        # Preserve return address on the stack to maintain structural modularity
        subu    $sp, $sp, 4
        sw      $ra, 0($sp)

# ---------------------------------------------------------------------------------------------
# 1. READ SENSOR INPUTS & INPUT VALIDATION
# ---------------------------------------------------------------------------------------------
poll_spike:
        li      $v0, 4
        la      $a0, str_spike_prompt
        syscall
	
        li      $v0, 5                  # Read integer input for impact G-Force
        syscall
        move    $t0, $v0                # $t0 = Acceleration Spike Value
	
        # Validation: Input shouldn't be zero or negative for an impact
        blez    $t0, err_spike
        j       poll_stillness

err_spike:
        li      $v0, 4
        la      $a0, str_err_val
        syscall
        j       poll_spike              

poll_stillness:
        li      $v0, 4
        la      $a0, str_still_prompt
        syscall
	
        li      $v0, 5                  # Read integer input for motion status
        syscall
        move    $t1, $v0                # $t1 = Post-Impact Motion (0 or 1)
	
        # Validation: Must be strictly 0 or 1
        bltz    $t1, err_stillness
        li      $t2, 1
        bgt     $t1, $t2, err_stillness
        j       evaluate_fall_logic

err_stillness:
        li      $v0, 4
        la      $a0, str_err_val
        syscall
        j       poll_stillness          # Force re-prompt loop

# ---------------------------------------------------------------------------------------------
# 2. DECISION LOGIC: "Is accelerometer value spikes followed by zero movement?"
# ---------------------------------------------------------------------------------------------
evaluate_fall_logic:
        lw      $t3, THRESHOLD          # Load threshold constant (5) from data memory into $t3
        
        blt     $t0, $t3, no_fall       # Condition A: If Impact Spike < 5 Gs, bypass emergency
        bnez    $t1, no_fall            # Condition B: If worker is moving ($t1 != 0), bypass emergency

# ---------------------------------------------------------------------------------------------
# 3. TRUE BRANCH: Trigger Immediate SOS & Display [Status: CRITICAL]
# ---------------------------------------------------------------------------------------------
fall_true:
        # Display [Status: CRITICAL]
        li      $v0, 4
        la      $a0, str_crit_status
        syscall
	
        # Hardware simulation log for Buzzer
        li      $v0, 4
        la      $a0, str_buzzer_act
        syscall
	
        # Hardware simulation log for GPS module
        li      $v0, 4
        la      $a0, str_gps_log
        syscall
	
        # Visual Pop-up Actuator Window
        li      $v0, 59                 # MARS Syscall for MessageDialogString
        la      $a0, str_dialog_body    
        la      $a1, str_dialog_title   
        syscall
	
        li      $v1, 1                  # Set flag to 1  (Fall detected)
        j       exit_module

# ---------------------------------------------------------------------------------------------
# 4. FALSE BRANCH: Pass control (No fall detected)
# ---------------------------------------------------------------------------------------------
no_fall:
        li      $v1, 0                  # Set flag to 0  (No fall detected)
        j       exit_module

exit_module:
        # Pop stack and return
        lw      $ra, 0($sp)
        addu    $sp, $sp, 4
        jr      $ra
        
