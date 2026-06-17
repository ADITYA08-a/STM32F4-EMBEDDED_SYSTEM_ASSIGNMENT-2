import subprocess
import sys

# 1. Update this to the ABSOLUTE path of your course-provided QEMU if needed
# Example: "/home/hp/assignment_tools/qemu/bin/qemu-system-arm"
# Change this line in your speech_bridge.py
QEMU_BIN = "/home/hp/EMBEDDED/qemu-10.2.0/build/qemu-bundle/usr/local/bin/qemu-system-arm"

qemu_command = [
    QEMU_BIN,
    "-machine", "mps2-an386",
    "-cpu", "cortex-m4",
    "-kernel", "main.elf",
    "-nographic",
    "-net", "nic,model=lan9118",  # Adds the physical network card
    "-net", "user"                # Connects it to your host internet
]

print("--- Starting QEMU with Speech Bridge ---")
print("Requirement: Press 't' in the console to trigger NTP fetch.\n")

# Start QEMU process
process = subprocess.Popen(qemu_command, stdin = sys.stdin, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)

sentence = []

try:
    for line in iter(process.stdout.readline, ''):
        clean_line = line.strip()
        print(clean_line) # Echo everything to your terminal
        
        # Logic: If we see a TOKEN, extract the word and add it to our list
        if "TOKEN" in clean_line:
            parts = clean_line.split("TOKEN")
            if len(parts) > 1:
                word = parts[1].strip()
                sentence.append(word) # CRITICAL: You were missing this
        
        # Logic: When we see END, speak the full collected sentence
        elif "END" in clean_line:
            if sentence:
                full_phrase = " ".join(sentence)
                print(f" >>> Speaking Phrase: {full_phrase}")
                
                # Using espeak (Best for WSL). 
                # Install first: sudo apt-get install espeak
                subprocess.run(["espeak", "-v", "en-us", full_phrase])
                
                sentence = [] # Clear the list for the next request

except KeyboardInterrupt:
    process.terminate()
    print("\nBridge stopped by user.")
