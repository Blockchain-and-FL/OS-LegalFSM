import argparse
import os
import time

from model_requests import request_multiple_models
from process import process_result, generate_prompt

# 读取合约信息
def load_contract_data(contract_name):
    contract_file = os.path.join('contracts', contract_name, 'contract.txt')
    with open(contract_file, 'r') as f:
        contract_data = f.read()
    fsm_file = os.path.join('contracts', contract_name, 'FSM.txt')
    with open(fsm_file, 'r') as f:
        fsm_data = f.read()
    return contract_data, fsm_data


# 获取所有合约类型和合约名称
def get_contracts(contract_root='contracts'):
    contracts = {}
    for root, dirs, files in os.walk(contract_root):
        if root != contract_root:
            # 获取相对路径
            rel_path = os.path.relpath(root, contract_root)
            path_parts = rel_path.split(os.sep)

            if len(path_parts) == 2:
                contract_type = path_parts[0]
                contract_name = path_parts[1]

                # 确保字典中存在合约类型，并为其添加合约名称
                if contract_type not in contracts:
                    contracts[contract_type] = []
                contracts[contract_type].append(contract_name)
    return contracts


# 主函数
def main():
    # 设置命令行参数解析
    parser = argparse.ArgumentParser(description="Generate Solidity contracts using LLMs")

    # 添加命令行参数
    parser.add_argument(
        '--batch',
        action='store_true',
        help='Enable batch mode to generate all contracts'
    )
    parser.add_argument(
        '--contract',
        type=str,
        help='Specify a single contract directory to generate code for'
    )
    parser.add_argument(
        '--models',
        type=str,
        nargs='+',
        default=["gpt-4o", "gemini-1.5-pro", "llama3"],  # 默认使用所有模型
        help='Specify one or more models to use for code generation (e.g., gpt-4 gemini-1.5-pro)'
    )
    parser.add_argument(
        '--contract_type',
        type=str,
        help='Specify the contract type (e.g., erc20, erc721) to generate all contracts of that type'
    )

    # 解析命令行参数
    args = parser.parse_args()

    # 获取所有合约类型和具体合约
    contracts = get_contracts()

    print("main func contracts:",contracts)

    # 读取要使用的模型
    models = args.models
    print("main func:",models)

    if args.batch:
        # 批量生成所有合约代码
        print(f"Batch mode: Generating code for all contracts using models: {', '.join(models)}")
        for contract_type, contract_names in contracts.items():
            if args.contract_type and args.contract_type != contract_type:
                continue  # 如果指定了合约类型，只处理匹配的类型
            for contract_name in contract_names:
                print(f"Processing contract: {contract_name}")
                prompt = generate_prompt(contract_type, contract_name)
                start=time.time()
                results = request_multiple_models(models, prompt)
                end=time.time()

                for model, result in zip(models, results):
                    print("before processing model:",model)
                    process_result(contract_type, contract_name, model, result)
                    print("API call time cost(s):", end - start)
    elif args.contract:
        # 生成指定合约的代码
        contract_found = False
        for contract_type, contract_names in contracts.items():
            if args.contract in contract_names:
                contract_found = True
                print(f"Processing contract: {args.contract} of type {contract_type} using models: {', '.join(models)}")
                prompt = generate_prompt(contract_type, args.contract)
                start=time.time()
                results = request_multiple_models(models, prompt)
                end=time.time()
                for model, result in zip(models, results):
                    process_result(contract_type, args.contract, model, result)
                    print("API call time cost(s):", end-start)
                break
        if not contract_found:
            print(f"Contract {args.contract} not found in contracts directory.")
    else:
        print(
            "Please specify either --batch for batch mode or --contract <contract_name> for single contract generation.")


if __name__ == "__main__":
    main()

# # 主函数
# def main():
#     # 设置命令行参数解析
#     parser = argparse.ArgumentParser(description="Generate Solidity contracts using LLMs")
#
#     # 添加命令行参数
#     parser.add_argument(
#         '--batch',
#         action='store_true',
#         help='Enable batch mode to generate all contracts'
#     )
#     parser.add_argument(
#         '--contract',
#         type=str,
#         help='Specify a single contract directory to generate code for'
#     )
#     parser.add_argument(
#         '--models',
#         type=str,
#         nargs='+',
#         default=["gpt-4", "gemini-1.5-pro", "llama3"],  # 默认使用所有模型
#         help='Specify one or more models to use for code generation (e.g., gpt-4 gemini-1.5-pro)'
#     )
#     parser.add_argument(
#         '--contract_type',
#         type=str,
#         help='Specify the contract type (e.g., erc20, erc721) to generate all contracts of that type'
#     )
#
#     # 解析命令行参数
#     args = parser.parse_args()
#
#     # 获取所有合约类型和具体合约
#     contracts = get_contracts()
#
#     # 读取要使用的模型
#     models = args.models
#
#     if args.batch:
#         # 批量生成所有合约代码
#         print(f"Batch mode: Generating code for all contracts using models: {', '.join(models)}")
#         for contract_type, contract_names in contracts.items():
#             if args.contract_type and args.contract_type != contract_type:
#                 continue  # 如果指定了合约类型，只处理匹配的类型
#             for contract_name in contract_names:
#                 print(f"Processing contract: {contract_name}")
#                 prompt = generate_prompt(contract_type, contract_name)
#                 results = request_multiple_models(models, prompt)
#                 for model, result in zip(models, results):
#                     process_result(contract_type, contract_name, model, result)
#     elif args.contract:
#         # 生成指定合约的代码
#         contract_found = False
#         for contract_type, contract_names in contracts.items():
#             if args.contract in contract_names:
#                 contract_found = True
#                 print(f"Processing contract: {args.contract} of type {contract_type} using models: {', '.join(models)}")
#                 prompt = generate_prompt(contract_type, args.contract)
#                 results = request_multiple_models(models, prompt)
#                 for model, result in zip(models, results):
#                     process_result(contract_type, args.contract, model, result)
#                 break
#         if not contract_found:
#             print(f"Contract {args.contract} not found in contracts directory.")
#     else:
#         print(
#             "Please specify either --batch for batch mode or --contract <contract_name> for single contract generation.")
#
#
# if __name__ == "__main__":
#     main()


# # 主函数
# def main():
#     # 设置命令行参数解析
#     parser = argparse.ArgumentParser(description="Generate Solidity contracts using LLMs")
#
#     # 添加命令行参数
#     parser.add_argument(
#         '--batch',
#         action='store_true',
#         help='Enable batch mode to generate all contracts'
#     )
#     parser.add_argument(
#         '--contract',
#         type=str,
#         help='Specify a single contract directory to generate code for'
#     )
#     parser.add_argument(
#         '--models',
#         type=str,
#         nargs='+',
#         default=["gpt-4", "gemini-1.5-pro", "llama3"],  # 默认使用所有模型
#         help='Specify one or more models to use for code generation (e.g., gpt-4 gemini-1.5-pro)'
#     )
#
#     # 解析命令行参数
#     args = parser.parse_args()
#
#     # 获取合约目录
#     contract_names = [contract_name for contract_name in os.listdir('contracts') if
#                       os.path.isdir(os.path.join('contracts', contract_name))]
#
#     # 读取要使用的模型
#     models = args.models
#
#     if args.batch:
#         # 批量生成合约代码
#         print(f"Batch mode: Generating code for all contracts using models: {', '.join(models)}")
#         for contract_name in contract_names:
#             print(f"Processing contract: {contract_name}")
#             prompt = generate_prompt(contract_name)
#             results = request_multiple_models(models, prompt)
#             for model, result in zip(models, results):
#                 process_result(contract_name, model, result)
#     elif args.contract:
#         # 生成指定合约的代码
#         selected_contract = args.contract
#         if selected_contract in contract_names:
#             print(f"Processing contract: {selected_contract} using models: {', '.join(models)}")
#             prompt = generate_prompt(selected_contract)
#             results = request_multiple_models(models, prompt)
#             for model, result in zip(models, results):
#                 process_result(selected_contract, model, result)
#         else:
#             print(f"Contract {selected_contract} not found in contracts directory.")
#     else:
#         print(
#             "Please specify either --batch for batch mode or --contract <contract_name> for single contract generation.")
#
#
# if __name__ == "__main__":
#     main()
