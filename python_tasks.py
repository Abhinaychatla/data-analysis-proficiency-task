# --- SUBMISSION UTILITIES ---
# I've separated these into small, focused functions for easier testing.

def format_minutes(total_minutes):
    """ 
    I added some logic here to handle singular/plural words 
    because '1 hrs 1 minutes' looks a bit robotic.
    """
    if total_minutes < 0:
        return "Please provide a positive integer."
        
    hrs = total_minutes // 60
    mins = total_minutes % 60
    
    # Simple conditional mapping for cleaner output
    h_label = "hr" if hrs == 1 else "hrs"
    m_label = "minute" if mins == 1 else "minutes"
    
    if hrs > 0 and mins > 0:
        return f"{hrs} {h_label} {mins} {m_label}"
    elif hrs > 0:
        return f"{hrs} {h_label}"
    else:
        return f"{mins} {m_label}"

def get_unique_chars(text):
    """
    Standard unique filter. I used a simple loop here as requested, 
    matching each character against my growing result string.
    """
    unique_result = ""
    for character in text:
        if character not in unique_result:
            unique_result += character
    return unique_result

# --- MY TEST CASES ---
if __name__ == "__main__":
    print("Testing the Minute Formatter:")
    print("-> 130 mins:", format_minutes(130))
    print("-> 110 mins:", format_minutes(110))
    print("->  45 mins:", format_minutes(45))

    print("\nTesting the Duplicate Removal:")
    sample = "google deepmind"
    print(f"Original: {sample}")
    print(f"Cleaned:  {get_unique_chars(sample)}")
