import pandas as pd

# 读取原始CSV文件
df = pd.read_csv("bleu_rouge_funcs_similarity_results_new3.csv")

# 按模型分组并保存为单独文件
for model_name, group_df in df.groupby('Model'):
    # 生成文件名（例如：gemini-1.5-pro.csv）
    filename = f"{model_name.replace('.', '_')}bleu_rouge_similarity.csv"  # 替换特殊字符避免文件名冲突
    group_df.to_csv(filename, index=False)

    # 打印处理进度（可选）
    print(f"已生成 {filename}，包含 {len(group_df)} 行数据")


import pandas as pd

# 定义模型列表（根据分表文件名）
models = ["gemini-1_5-pro", "gpt-4o", "llama3"]  # 注意文件名中的特殊字符处理

# 创建结果存储字典
avg_results = {
    "Model": [],
    "BLEU-1_avg": [],
    "ROUGE-1_avg": [],
    "ROUGE-L_avg": []
}

# 遍历每个模型分表
for model in models:
    # 读取分表数据
    df = pd.read_csv(f"{model}.csv")

    # 计算各列均值（自动跳过非数值列）
    bleu_avg = df["BLEU-1"].mean()
    rouge1_avg = df["ROUGE-1"].mean()
    rougel_avg = df["ROUGE-L"].mean()

    # 存储结果
    avg_results["Model"].append(model.replace("_", "-"))  # 还原原始模型名称
    avg_results["BLEU-1_avg"].append(round(bleu_avg, 4))
    avg_results["ROUGE-1_avg"].append(round(rouge1_avg, 4))
    avg_results["ROUGE-L_avg"].append(round(rougel_avg, 4))

# 转换为DataFrame并输出
result_df = pd.DataFrame(avg_results)
print("\n模型评估指标平均值:")
print(result_df.to_string(index=False))

# 保存为CSV文件（可选）
result_df.to_csv("model_bleu_rouge_average.csv", index=False)