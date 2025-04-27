import time

import requests
import json
import openai
from concurrent.futures import ThreadPoolExecutor

# 读取配置文件
def load_config():
    with open('config/llm_config.json', 'r', encoding='utf-8') as f:
        return json.load(f)

def time_delay(delay=2):
    def decroator(func):
        def wrapper(*args,**kwargs):
            result=func(*args,**kwargs)
            time.sleep(delay)
            return result
        return wrapper
    return decroator




# GPT模型调用
# @time_delay()
# @time_cal
def request_gpt(model, prompt, api_config):
    payload = json.dumps({
        "model": model,
        "messages": [{"role": "user", "content": prompt}],
        "temperature": api_config["temperature"],
        "top_p": api_config["top_p"]
    })
    url = api_config["api_base"] + "/v1/chat/completions"
    headers = {
        'Accept': 'application/json',
        'Authorization': f'Bearer {api_config["api_key"]}',
        'User-Agent': 'Apifox/1.0.0 (https://apifox.com)',
        'Content-Type': 'application/json'
    }
    # response = requests.post(api_config["api_url"], headers=headers, data=payload)
    # if model=="gpt-4":
    #     response = requests.request("POST", url, headers=headers, data=payload,stream=True)
    # else:
    #     response = requests.request("POST", url, headers=headers, data=payload)
    response = requests.request("POST", url, headers=headers, data=payload)
    response.raise_for_status()
    if not response.text:
        raise ValueError("Received empty response from the API")
    return response.json()

# Llama3模型调用，支持动态选择模型
def request_llama3(prompt, api_config):
    model_name = api_config["model_name"]  # 获取配置中的 Llama3 模型名
    client = openai.OpenAI(base_url=api_config["api_url"], api_key=api_config["api_key"])
    completion = client.chat.completions.create(
        model=model_name,  # 动态使用配置中的模型
        messages=[{"role": "user", "content": prompt}],
        temperature=api_config["temperature"],
        top_p=api_config["top_p"],
        max_tokens=4096,
        stream=True
    )
    return completion

# 异步请求多个模型
def request_multiple_models(models, prompt):
    config = load_config()
    with ThreadPoolExecutor(max_workers=5) as executor:
        futures = []
        for model in models:
            if model == "llama3":
                futures.append(executor.submit(request_llama3, prompt, config[model]))
            else:
                futures.append(executor.submit(request_gpt, model, prompt, config[model]))
        results = [future.result() for future in futures]
        print("pool results:", results)
    return results
