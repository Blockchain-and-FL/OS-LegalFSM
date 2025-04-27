import os
import shutil

# 定义路径
contracts_folder = './contracts'  # L1 层所在的根目录
target_folder = './extracted_GT'  # 目标文件夹，GT.sol 文件将被复制到这里

# 创建目标文件夹（如果它不存在的话）
if not os.path.exists(target_folder):
    os.makedirs(target_folder)

# 初始化序号
file_counter = 1

# 遍历 L1 层文件夹
for l1_folder_name in os.listdir(contracts_folder):
    l1_folder_path = os.path.join(contracts_folder, l1_folder_name)

    # 检查是否为目录
    if os.path.isdir(l1_folder_path):
        # 遍历 L2 层文件夹
        for root, dirs, files in os.walk(l1_folder_path):
            for file in files:
                if file == 'GT.sol':
                    source_file_path = os.path.join(root, file)

                    # 构造新文件名
                    new_filename = f"{l1_folder_name}_{file_counter}.sol"
                    target_file_path = os.path.join(target_folder, new_filename)

                    # 复制并重命名文件
                    shutil.copy(source_file_path, target_file_path)

                    # 增加序号
                    file_counter += 1

print("处理完成！")