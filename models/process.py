import os
import time
import json
from model_requests import request_multiple_models

# 检查生成的代码是否完整
def check_code_completeness(code):
    # failed_patterns=[" similar ",'...',"Remaining ", "remaining "," similar pattern "]
    failed_patterns = []
    if any(pattern in code for pattern in failed_patterns):
        return False
    return True


# 处理并保存生成的Solidity代码
def process_result(contract_type, contract_name, model, result, max_retries=6):
    contract_dir = os.path.join('contracts', contract_type, contract_name)
    # generated_code_file = os.path.join(contract_dir, f'{model}_1-0.sol')
    # if model == "gpt-4":
    #     generated_code_file = os.path.join(contract_dir, f'{model}_1-0.sol')
    # else:
    generated_code_file = os.path.join(contract_dir, f'{model}_0-5.sol')
    # generated_code_file = os.path.join(contract_dir, f'{model}_generated_code.sol')
#     generated_code_file = os.path.join(contract_dir, f'{model}_zero_shot.sol')
    # generated_code_file = os.path.join(contract_dir, f'{model}_simple.sol')
    # if model == "gemini-1.5-pro" :
    #     # generated_code_file = os.path.join(contract_dir, f'{model}_zero_shot.sol')
    #     generated_code_file = os.path.join(contract_dir, f'{model}_1-0.sol')
    # else:
    #     generated_code_file = os.path.join(contract_dir, f'{model}_1-0.sol')
    # generated_code_file = os.path.join(contract_dir, f'{model}_zero_shot.sol')

    # 提取生成的代码
    print(model)
    print("llama3 result:",result)
    if model == "llama3":
        code=""
        for chunk in result:
            if chunk.choices[0].delta.content is not None:
                code+=chunk.choices[0].delta.content
        print("llama3 code:", code)
        code=code.split('```')[1].lstrip('solidity\n')
        # code = "".join([chunk['choices'][0]['delta']['content'] for chunk in result])
    else:
        code = result['choices'][0]['message']['content'].lstrip('```solidity').rstrip('```').strip()
        code=code.split('```')[0]



    # 检查生成的代码是否完整
    retries = 0
    while not check_code_completeness(code) and retries < max_retries:
        print(f"Generated code for {contract_name} with {model} is incomplete. Re-generating...")
        retries += 1
        time.sleep(8)
        results = request_multiple_models([model], generate_prompt(contract_type,contract_name))
        # code = results[0]['choices'][0]['message']['content'].lstrip('```solidity').rstrip('```').strip()

        if model == "llama3":
            code = ""
            for chunk in result:
                if chunk.choices[0].delta.content is not None:
                    code += chunk.choices[0].delta.content
            print("llama3 code:", code)
            try:
                code = code.split('```')[1].lstrip('solidity\n')
            except:
                code = code.split('```')[0].lstrip('solidity\n')
        else:
            code = result['choices'][0]['message']['content'].lstrip('```solidity').rstrip('```').strip()
            code = code.split('```')[0]

    if retries >= max_retries:
        print(f"Max retries reached for {contract_name} with {model}. Code might still be incomplete.")

    # 将代码保存到文件
    with open(generated_code_file, 'w') as f:
        f.write(code)
    print(f"Generated code for {model} saved to {generated_code_file}")


def generate_prompt(contract_type, contract_name):
    # 假设合约描述文件存放在 contract_type/contract_name 目录下
    contract_file_path = os.path.join('contracts', contract_type, contract_name, 'contract.txt')
    fsm_file_path = os.path.join('contracts', contract_type, contract_name, 'FSM.txt')

    with open(contract_file_path, 'r', encoding='utf-8') as f:
        contract_desc = f.read()

    with open(fsm_file_path, 'r', encoding='utf-8') as f:
        fsm_data = f.read()

    # 读取prompt模板
    with open('prompt_templates/default_prompt.txt', 'r', encoding='utf-8') as f:
        prompt_template = f.read()

    # 拼接最终的prompt
    prompt = prompt_template.replace("[FSM.txt]", fsm_data)
    # prompt = prompt_template.replace("[contract.txt]", contract_desc)
    print("prompt:",prompt)
    return prompt


