import os
import chardet

contracts_root = './contracts'

def is_blank(line):
    return line.strip() == ''

for root, dirs, files in os.walk(contracts_root):
    for file in files:
        file_path = os.path.join(root, file)

        # 删除 _no_blank.json 文件
        if file.endswith('_no_blank.json'):
            try:
                os.remove(file_path)
                print(f"🗑️ 已删除: {file_path}")
            except Exception as e:
                print(f"❌ 删除失败: {file_path}，原因: {e}")
            continue

        # 处理原始 .json 文件
        if file.endswith('.json'):
            # 检测编码
            with open(file_path, 'rb') as f:
                raw_data = f.read()
                detected = chardet.detect(raw_data)
                encoding = detected['encoding']

            try:
                # 读取内容并保留换行符
                lines = raw_data.decode(encoding).splitlines(keepends=True)

                # 删除空行
                non_blank_lines = [line for line in lines if not is_blank(line)]

                # 覆盖写回原文件
                with open(file_path, 'w', encoding=encoding, newline='') as f:
                    f.writelines(non_blank_lines)

                print(f"✅ 处理完成: {file_path}")

            except Exception as e:
                print(f"❌ 处理失败: {file_path}，原因: {e}")

print("🎉 所有 .json 文件已清理空行，_no_blank 文件已删除。")
