import os
import subprocess
import json


def generate_ast_for_sol_file(sol_file_path, output_dir):
    # 使用solc生成AST并将其保存到相应的输出目录
    command = f"set SOLC_VERSION=0.8.0;solc --ast-compact-json {sol_file_path} > ast.json"
    result = subprocess.run(command, shell=True, capture_output=True, text=True)

    if result.returncode != 0:
        print(f"Error generating AST for {sol_file_path}: {result.stderr}")
        return


    # # 获取生成的AST内容
    # ast_output = result.stdout

    # # 删除非JSON格式的前几行（通常是solc输出的额外信息）
    # lines = ast_output.splitlines()
    # json_start_index = 0
    # for i, line in enumerate(lines):
    #     if line.strip().startswith('{'):
    #         json_start_index = i
    #         break
    #
    # # 从找到的JSON开始位置重新拼接内容
    # cleaned_ast_output = '\n'.join(lines[json_start_index:])

    # # 确保输出目录存在
    # os.makedirs(output_dir, exist_ok=True)
    #
    # # 保存为ast.json文件
    # ast_file_path = os.path.join(output_dir, 'ast.json')
    # with open(ast_file_path, 'w') as f:
    #     # f.write(cleaned_ast_output)
    #     f.write(ast_output)
    #
    #
    # print(f"AST saved to {ast_file_path}")


def process_directory(base_dir):
    # 遍历 contracts 目录
    for root, dirs, files in os.walk(base_dir):
        for file in files:
            if file.endswith('gemini-1.5-pro_generated_code.sol'):
                sol_file_path = os.path.join(root, file)
                # 生成AST并存储到当前子目录
                generate_ast_for_sol_file(sol_file_path, root)


if __name__ == "__main__":
    base_dir = '..\contracts'  # 根目录（根据实际情况调整）
    process_directory(base_dir)
