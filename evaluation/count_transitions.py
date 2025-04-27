import os
import csv

def count_events_in_fsm(file_path):
    """统计FSM.txt文件中'event:'出现的次数"""
    event_count = 0
    with open(file_path, 'r', encoding='utf-8') as file:
        for line in file:
            if 'event:' in line:
                event_count += 1
    return event_count

# 定义路径
contracts_folder = './contracts'  # L1 层所在的根目录
output_csv = './FSM_event_counts.csv'  # 输出的 CSV 文件路径

# 准备 CSV 文件并写入表头
with open(output_csv, 'w', newline='', encoding='utf-8') as csvfile:
    writer = csv.writer(csvfile)
    writer.writerow(['L1层文件名', 'L2层文件名', 'FSM状态转移个数'])

    # 遍历 L1 层文件夹
    for l1_folder_name in os.listdir(contracts_folder):
        l1_folder_path = os.path.join(contracts_folder, l1_folder_name)

        # 检查是否为目录
        if os.path.isdir(l1_folder_path):
            # 遍历 L2 层文件夹
            for l2_folder_name in os.listdir(l1_folder_path):
                l2_folder_path = os.path.join(l1_folder_path, l2_folder_name)

                # 检查是否为目录
                if os.path.isdir(l2_folder_path):
                    fsm_file_path = os.path.join(l2_folder_path, 'FSM.txt')

                    # 如果 FSM.txt 存在，则进行处理
                    if os.path.exists(fsm_file_path):
                        event_count = count_events_in_fsm(fsm_file_path)
                        writer.writerow([l1_folder_name, l2_folder_name, event_count])

print("处理完成！")