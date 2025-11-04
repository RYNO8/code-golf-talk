#!/bin/bash

# Debug script for any task - shows input, expected, and got results side by side
# Usage: ./debug_task.sh <task_number>
# Example: ./debug_task.sh 5
# Colors non-zero numbers for better visualization
# Automatically tests ALL datasets (train, test, arc-gen)

# =============================================================================
# CONFIGURATION - Edit these paths as needed
# =============================================================================
TEST_DATA_FOLDER="data/"
SOLUTION_FOLDER="."
FUNCTION_NAME="p"
# =============================================================================

if [[ $# -eq 0 ]]; then
    echo "Usage: $0 <task_number>"
    echo "Example: $0 5"
    echo ""
    echo "Configuration:"
    echo "  Test data folder: $TEST_DATA_FOLDER"
    echo "  Solution folder:  $SOLUTION_FOLDER"
    echo "  Function name:    $FUNCTION_NAME"
    echo ""
    echo "Note: Automatically tests ALL datasets (train, test, arc-gen)"
    echo "      Shows detailed view for first 3 tests + any failures"
    exit 1
fi

task_num=$1
task_padded=$(printf '%03d' $task_num)

echo "Task${task_padded} Debug - Testing ALL datasets"
echo "=============================================="

python3 -c "
import json
import sys
import copy
import numpy as np

task_num = '$task_num'
task_padded = '$(printf '%03d' $task_num)'
test_data_folder = '$TEST_DATA_FOLDER'
solution_folder = '$SOLUTION_FOLDER'
function_name = '$FUNCTION_NAME'

# ANSI color codes - mapping based on ARC color palette
def colorize(s):
    result = ''
    for char in s:
        if char == '0':
            result += '\033[30m' + char + '\033[0m'  # Black
        elif char == '1':
            result += '\033[94m' + char + '\033[0m'  # Blue
        elif char == '2':
            result += '\033[91m' + char + '\033[0m'  # Red  
        elif char == '3':
            result += '\033[92m' + char + '\033[0m'  # Light green
        elif char == '4':
            result += '\033[93m' + char + '\033[0m'  # Yellow
        elif char == '5':
            result += '\033[1;37m' + char + '\033[0m'  # Bright white
        elif char == '6':
            result += '\033[95m' + char + '\033[0m'  # Pink/Magenta
        elif char == '7':
            result += '\033[1;93m' + char + '\033[0m'  # Bold/Thick yellow
        elif char == '8':
            result += '\033[96m' + char + '\033[0m'  # Light blue/Cyan
        elif char == '9':
            result += '\033[35m' + char + '\033[0m'  # Violet/Purple
        else:
            result += char
    return result

try:
    solution = open(f'{solution_folder}/task{task_padded}.py').read()
except FileNotFoundError:
    print(f'Error: {solution_folder}/task{task_padded}.py not found')
    sys.exit(1)

try:
    with open(f'{test_data_folder}/task{task_padded}.json') as f:
        data = json.load(f)
except FileNotFoundError:
    print(f'Error: {test_data_folder}/task{task_padded}.json not found')
    sys.exit(1)

# Test all datasets
datasets = ['train', 'test', 'arc-gen']
total_tests = 0
total_passed = 0
all_results = {}

MAX_TESTS=-1
test=cnt=0

for ds_name in datasets:
    if ds_name not in data or not data[ds_name]:
        continue

    ds_data = data[ds_name]
    ds_passed = 0
    ds_total = len(ds_data)

    MAX_GRID_SHOW=10
    grid_show_cnt = 0

    print(f'\\n=== {ds_name.upper()} DATASET ({ds_total} tests) ===')

    for test_idx in range(ds_total):
        if 0 <= MAX_TESTS <= cnt: break
        cnt+=1
        # Store original input BEFORE calling the function
        original_inp = ds_data[test_idx]['input']
        expected = ds_data[test_idx]['output']

        # Make a deep copy for the function call to avoid modifying original
        inp_copy = copy.deepcopy(original_inp)

        try:
            # Call the function dynamically by name on the copy
            exec(solution+f'\\nresult={function_name}({inp_copy})')
            result = globals()['result']
            result = json.dumps(result)
            result = result.replace('true', '1').replace('false', '0')
            result = json.loads(result)

            # Check if result matches expected
            test_passed = np.array_equal(np.array(result), np.array(expected))
            if test_passed:
                ds_passed += 1
                total_passed += 1

            total_tests += 1

            # Show detailed output for first 3 tests OR any failures
            show_details = test_idx < 3

            if show_details:
                print(f'\\n--- Test {test_idx + 1} ---')

                # Handle different grid dimensions
                h_inp = len(original_inp)
                h_exp = len(expected)
                h_got = len(result)
                max_h = max(h_inp, h_exp, h_got)

                print(f'Dimensions: Input({h_inp}x{len(original_inp[0]) if h_inp > 0 else 0}), Expected({h_exp}x{len(expected[0]) if h_exp > 0 else 0}), Got({h_got}x{len(result[0]) if h_got > 0 else 0})')

            if (grid_show_cnt < MAX_GRID_SHOW and (test_idx < 3 or not test_passed)):
                grid_show_cnt += 1
                for i in range(max_h):
                    # Get row strings, handling missing rows - use ORIGINAL input
                    inp_str = ''.join(str(x) for x in original_inp[i]) if i < h_inp else ''
                    exp_str = ''.join(str(x) for x in expected[i]) if i < h_exp else ''
                    got_str = ''.join(str(x) for x in result[i]) if i < h_got else ''

                    # Colorize the strings
                    inp_colored = colorize(inp_str) if inp_str else ''
                    exp_colored = colorize(exp_str) if exp_str else ''
                    got_colored = colorize(got_str) if got_str else ''

                    # Calculate max width for each column
                    max_inp_w = max(len(original_inp[j]) for j in range(h_inp)) if h_inp > 0 else 0
                    max_exp_w = max(len(expected[j]) for j in range(h_exp)) if h_exp > 0 else 0

                    # Add spacing for alignment
                    inp_padded = inp_colored + ' ' * (max_inp_w - len(inp_str) + 2)
                    exp_padded = exp_colored + ' ' * (max_exp_w - len(exp_str) + 2)

                    # Match indicator (only if both expected and got exist)
                    if i < h_exp and i < h_got:
                        match_indicator = '\033[92m✓\033[0m' if exp_str == got_str else '\033[91m✗\033[0m'
                    else:
                        match_indicator = ''

                    print(f'{inp_padded} | {exp_padded} | {got_colored} {match_indicator}')

            # Show pass/fail status
            status_color = '\033[92m' if test_passed else '\033[91m'
            status_text = '✓ PASS' if test_passed else '✗ FAIL'
            print(f'Test {test_idx + 1}: {status_color}{status_text}\033[0m')

        except Exception as e:
            print(f'\\nTest {test_idx + 1}: \033[91m✗ ERROR\033[0m - {str(e)}')
            total_tests += 1

    # Dataset summary
    ds_pct = ds_passed/ds_total*100 if ds_total > 0 else 0
    ds_color = '\033[92m' if ds_passed == ds_total else '\033[91m'
    print(f'\\n{ds_name.upper()} Summary: {ds_color}{ds_passed}/{ds_total} ({ds_pct:.1f}%)\033[0m')
    all_results[ds_name] = (ds_passed, ds_total)

# Overall summary
print(f'\\n=== OVERALL SUMMARY ===')
for ds_name, (passed, total) in all_results.items():
    pct = passed/total*100 if total > 0 else 0
    color = '\033[92m' if passed == total else '\033[91m'
    print(f'{ds_name}: {color}{passed}/{total} ({pct:.1f}%)\033[0m')

total_pct = total_passed/total_tests*100 if total_tests > 0 else 0
overall_color = '\033[92m' if total_passed == total_tests else '\033[91m'
print(f'\\nTotal: {overall_color}{total_passed}/{total_tests} ({total_pct:.1f}%)\033[0m')
"
