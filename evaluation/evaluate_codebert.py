import os
import torch
from transformers import RobertaTokenizer, RobertaModel
from sklearn.metrics.pairwise import cosine_similarity
import pandas as pd
import re

# Step 1: Load CodeBERT model and tokenizer from Hugging Face
model_name = "microsoft/codebert-base"
tokenizer = RobertaTokenizer.from_pretrained(model_name)
model = RobertaModel.from_pretrained(model_name)


def remove_comments_and_empty_lines(solidity_code: str) -> str:
    # 去除单行注释
    solidity_code = re.sub(r'//.*', '', solidity_code)
    # 去除多行注释
    solidity_code = re.sub(r'/\*[\s\S]*?\*/', '', solidity_code)
    # 去除空行
    solidity_code = re.sub(r'\n\s*\n', '\n', solidity_code)
    # 去除行末的空格
    solidity_code = re.sub(r'[ \t]+$', '', solidity_code, flags=re.M)
    return solidity_code.strip()


# Step 2: Function to tokenize and encode Solidity code using CodeBERT
def encode_code(code):
    inputs = tokenizer(code, return_tensors="pt", max_length=512, truncation=True, padding=True)
    with torch.no_grad():
        embeddings = model(**inputs).last_hidden_state.mean(dim=1)  # Average pooling over token embeddings
    return embeddings


# Step 3: Function to compute cosine similarity between two code embeddings
def compute_similarity(code1, code2):
    # Encode both code snippets
    embedding1 = encode_code(code1)
    embedding2 = encode_code(code2)

    # Compute cosine similarity
    similarity = cosine_similarity(embedding1.numpy(), embedding2.numpy())
    return similarity[0][0]


# Step 4: Function to read Solidity code from a file
def read_solidity_code(file_path):
    with open(file_path, 'r', encoding='utf-8') as file:
        return file.read()


# Step 5: Function to compare the generated contracts with GT.sol in each directory
def compare_contracts_in_directory(directory):
    # Initialize an empty list to store the comparison results
    comparison_results = []

    # Path to the GT.sol file
    gt_file_path = os.path.join(directory, 'GT.sol')

    # Read the GT.sol code
    gt_code = read_solidity_code(gt_file_path)
    gt_code=remove_comments_and_empty_lines(gt_code)

    # Define the three generated code filenames for comparison
    generated_files = [
        'llama3_generated_code.sol',
        # 'gpt-4_generated_code.sol',
        'gemini-1.5-pro_generated_code.sol',
        'gpt-4o_generated_code.sol'
    ]

    # Iterate over the generated code files and compare with GT.sol
    for generated_file in generated_files:
        generated_file_path = os.path.join(directory, generated_file)
        if os.path.exists(generated_file_path):
            generated_code = read_solidity_code(generated_file_path)

            generated_code = remove_comments_and_empty_lines(generated_code)

            # Compute the similarity between GT.sol and the generated contract
            similarity_score = compute_similarity(gt_code, generated_code)

            # Store the result with the directory name and generated code file name
            comparison_results.append({
                'Directory': os.path.basename(directory),  # This will be the second-level directory (e.g., 'dir2')
                'Generated Code': generated_file,
                'Similarity Score': similarity_score
            })

    return comparison_results


# Step 6: Compare all directories and compile the results into a DataFrame
def compare_all_contracts(base_directory='..\contracts'):
    all_comparisons = []

    # Iterate over all second-level subdirectories in the contracts directory
    for subdirectory in os.listdir(base_directory):
        subdirectory_path = os.path.join(base_directory, subdirectory)

        # Check if it's a directory and also contains subdirectories (the second-level directories)
        if os.path.isdir(subdirectory_path):
            for inner_subdir in os.listdir(subdirectory_path):
                inner_subdir_path = os.path.join(subdirectory_path, inner_subdir)
                if os.path.isdir(inner_subdir_path):
                    comparison_results = compare_contracts_in_directory(inner_subdir_path)
                    all_comparisons.extend(comparison_results)

    # Convert results to a pandas DataFrame for easy viewing and manipulation
    df = pd.DataFrame(all_comparisons)

    # Pivot the table to get a table with directories as rows and each generated code as columns
    comparison_df_pivot = df.pivot_table(
        index='Directory',
        columns='Generated Code',
        values='Similarity Score',
        aggfunc='mean'
    ).reset_index()

    return comparison_df_pivot


# Step 7: Run the comparison and save the results to a CSV file
def save_comparison_results():
    comparison_df = compare_all_contracts()

    # Save the results to a CSV file
    comparison_df.to_csv('codebert_results_new.csv', index=False)
    print("Comparison results saved to 'codebert_results_new.csv'.")


# Step 8: Execute the function to compare and save results
save_comparison_results()
