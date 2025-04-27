import os
import csv

import re


def count_effective_lines(file_path):
    effective_lines = 0
    with open(file_path, 'r', encoding='utf-8') as f:
        in_multiline_comment = False
        for line in f:
            stripped = line.strip()

            # 跳过空行
            if not stripped:
                continue

            # 检测多行注释开始和结束
            if in_multiline_comment:
                if "*/" in stripped:
                    in_multiline_comment = False
                continue
            if stripped.startswith("/*"):
                in_multiline_comment = True
                continue

            # 跳过单行注释
            if stripped.startswith("//"):
                continue

            # 计算有效代码行
            effective_lines += 1

    return effective_lines


def count_functions(file_path):
    with open(file_path, 'r', encoding='utf-8') as file:
        content = file.read()

    # 去掉注释（单行和多行）
    content = re.sub(r"//.*|/\*[\s\S]*?\*/", "", content)

    # 使用正则匹配函数定义
    functions = re.findall(r'\bfunction\b', content)
    return len(functions)


def count_transitions(file_path):
    with open(file_path, 'r', encoding='utf-8') as file:
        content = file.read()

    # 去掉注释（单行和多行）
    content = re.sub(r"//.*|/\*[\s\S]*?\*/", "", content)

    # 使用正则匹配函数定义
    transitions = re.findall(r'\bevent: \b', content)
    return len(transitions)

def count_effective_lines(file_path):
    """Count the effective lines in a Solidity file using regex for more accurate comment removal."""
    effective_lines = 0
    single_line_comment_pattern = re.compile(r'^\s*//.*$')
    multi_line_comment_pattern = re.compile(r'/\*.*?\*/', re.DOTALL)
    empty_line_pattern = re.compile(r'^\s*$')

    with open(file_path, 'r', encoding='utf-8') as file:
        content = file.read()
        # Remove all multi-line comments first
        content = multi_line_comment_pattern.sub('', content)

        for line in content.splitlines():
            stripped_line = line.strip()
            # Ignore empty lines and single line comments
            if not empty_line_pattern.match(stripped_line) and not single_line_comment_pattern.match(stripped_line):
                # Check for mixed code and single line comment on the same line
                if not stripped_line.startswith('//'):
                    effective_lines += 1

    return effective_lines

def calculate_byte_count(file_path, encoding='utf-8'):

    with open(file_path, 'r', encoding='utf-8') as file:
        content = file.read()
    return len(content.encode(encoding))


def traverse_directory4(directory):
    """Traverse the directory to find FSM.txt files and count their bytes."""
    results = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            # if file.endswith('.sol'):
            # if file.endswith('gemini-1.5-pro_generated_code.sol'):
            if file.endswith('FSM.txt'):
                file_path = os.path.join(root, file)
                byte_count = calculate_byte_count(file_path)
                # Get the deepest subdirectory name
                deepest_subdir = os.path.basename(os.path.dirname(file_path))
                results.append((deepest_subdir, byte_count))
    return results

def traverse_directory5(directory):
    """Traverse the directory to find FSM.txt files and count their bytes."""
    results = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            # if file.endswith('.sol'):
            if file.endswith('gemini-1.5-pro_generated_code.sol'):
            # if file.endswith('FSM.txt'):
                file_path = os.path.join(root, file)
                byte_count = calculate_byte_count(file_path)
                # Get the deepest subdirectory name
                deepest_subdir = os.path.basename(os.path.dirname(file_path))
                results.append((deepest_subdir, byte_count))
    return results

def traverse_directory(directory):
    """Traverse the directory to find .sol files and count their effective lines."""
    results = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            # if file.endswith('.sol'):
            # if file.endswith('gemini-1.5-pro_generated_code.sol'):
            if file.endswith('FSM.txt'):
                file_path = os.path.join(root, file)
                effective_lines = count_effective_lines(file_path)
                # Get the deepest subdirectory name
                deepest_subdir = os.path.basename(os.path.dirname(file_path))
                results.append((deepest_subdir, effective_lines))
    return results

def traverse_directory2(directory):
    """Traverse the directory to find .sol files and count their effective lines."""
    results = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            # if file.endswith('.sol'):
            if file.endswith('gemini-1.5-pro_zero_shot.sol'):
             # if file.endswith('gemini-1.5-pro_generated_code.sol'):
            # if file.endswith('FSM.txt'):
                file_path = os.path.join(root, file)
                functions_count = count_functions(file_path)
                # Get the deepest subdirectory name
                deepest_subdir = os.path.basename(os.path.dirname(file_path))
                results.append((deepest_subdir, functions_count))
    return results

def traverse_directory20(directory):
    """Traverse the directory to find .sol files and count their effective lines."""
    results = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            # if file.endswith('.sol'):
            # if file.endswith('gemini-1.5-pro_zero_shot.sol'):
            # if file.endswith('llama3_generated_code.sol'):
            # if file.endswith('gpt-4o_zero_shot.sol'):
            # if file.endswith('gpt-4_generated_code.sol'):
            if file.endswith('llama3_zero_shot.sol'):
            # if file.endswith('llama3_1-0.sol'):
            # if file.endswith('llama3_0-5.sol'):
            # if file.endswith('gemini-1.5-pro_1-0.sol'):
            # if file.endswith('gpt-4o_generated_code.sol'):
            # if file.endswith('gpt-4o_1-0.sol'):
            # if file.endswith('gpt-4o_0-5.sol'):
            #  if file.endswith('gemini-1.5-pro_generated_code.sol'):
            # if file.endswith('gemini-1.5-pro_1-0.sol'):
            # if file.endswith('FSM.txt'):
                file_path = os.path.join(root, file)
                sol_ELOC_count = count_effective_lines(file_path)
                # Get the deepest subdirectory name
                deepest_subdir = os.path.basename(os.path.dirname(file_path))
                results.append((deepest_subdir, sol_ELOC_count))
    return results

def traverse_directory3(directory):
    """Traverse the directory to find .sol files and count their effective lines."""
    results = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            # if file.endswith('.sol'):
            # if file.endswith('gemini-1.5-pro_generated_code.sol'):
            if file.endswith('FSM.txt'):
                file_path = os.path.join(root, file)
                transitions_count = count_transitions(file_path)
                # Get the deepest subdirectory name
                deepest_subdir = os.path.basename(os.path.dirname(file_path))
                results.append((deepest_subdir, transitions_count))
    return results

def export_to_csv(results, output_file='gemini_fsm_nloc.csv'):
    """Export the results to a CSV file."""
    with open(output_file, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['Contracts', 'Effective FSM Lines'])
        writer.writerows(results)

# gpt4o_sol_nloc.csv
# llama3_sol_nloc.csv
# gemini_sol_nloc.csv
# gemini_0-5_sol_nloc.csv
# gemini_sol_zeroShot_nloc.csv
def export_to_csv10(results, output_file='llama3_sol_zeroShot_nloc.csv'):
    """Export the results to a CSV file."""
    with open(output_file, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['Contracts', 'Effective SOL Lines'])
        writer.writerows(results)

def export_to_csv2(results, output_file='gemini_func_num.csv'):
    """Export the results to a CSV file."""
    with open(output_file, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['Contracts', 'Function numbers'])
        writer.writerows(results)

def export_to_csv3(results, output_file='fsm_trans_num.csv'):
    """Export the results to a CSV file."""
    with open(output_file, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['Contracts', 'FSM transition counts'])
        writer.writerows(results)

def export_to_csv4(results, output_file='fsm_byte_num.csv'):
    """Export the results to a CSV file."""
    with open(output_file, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['Contracts', 'FSM byte counts'])
        writer.writerows(results)

def export_to_csv5(results, output_file='gemini_byte_num.csv'):
    """Export the results to a CSV file."""
    with open(output_file, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['Contracts', 'gemini byte counts'])
        writer.writerows(results)

if __name__ == "__main__":
    directory = '..\contracts'  # Change this to your target directory
    # gemini zero shot ELOC
    results = traverse_directory20(directory)
    export_to_csv10(results)
    #
    # results = traverse_directory5(directory)
    # export_to_csv5(results)
    print("Export completed.")


