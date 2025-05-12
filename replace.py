import os

contracts_root = './contracts'

for root, dirs, files in os.walk(contracts_root):
    for file in files:
        if file == 'ast.json':  # 精确匹配文件名
            old_path = os.path.join(root, file)
            new_path = os.path.join(root, 'gemini_ast.json')
            try:
                os.rename(old_path, new_path)
                print(f"✅ 已重命名: {old_path} → {new_path}")
            except Exception as e:
                print(f"❌ 重命名失败: {old_path}，原因: {e}")

print("🎉 所有 ast.json 文件已成功重命名为 gemini_ast.json。")
