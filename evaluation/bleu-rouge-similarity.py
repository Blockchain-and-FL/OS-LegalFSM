import os
import csv
import nltk
from nltk.translate.bleu_score import sentence_bleu, SmoothingFunction
from rouge import Rouge
import re
# nltk.download('punkt')

nltk.download('punkt', force=True)
nltk.download('punkt_tab')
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


def tokenize_code(code):
    """
    Tokenizes Solidity code by splitting on non-alphanumeric characters
    and removing excess whitespaces.
    """
    code = code.replace(';', ' ; ').replace('(', ' ( ').replace(')', ' ) ').replace(',', ' , ')
    tokens = nltk.word_tokenize(code)
    return [token for token in tokens if token.strip() != '']


def calculate_bleu(reference_code, generated_code):
    """
    Calculate BLEU-1, BLEU-2, BLEU-3, and BLEU-4 scores for the generated code against the reference code.
    """
    reference_tokens = tokenize_code(reference_code)
    generated_tokens = tokenize_code(generated_code)

    # BLEU requires the reference to be a list of token lists
    reference = [reference_tokens]

    # Smoothing function to handle cases where BLEU score might be zero
    smoothing = SmoothingFunction().method4

    bleu_1 = sentence_bleu(reference, generated_tokens, weights=(1, 0, 0, 0), smoothing_function=smoothing)
    bleu_2 = sentence_bleu(reference, generated_tokens, weights=(0.5, 0.5, 0, 0), smoothing_function=smoothing)
    bleu_3 = sentence_bleu(reference, generated_tokens, weights=(0.33, 0.33, 0.33, 0), smoothing_function=smoothing)
    bleu_4 = sentence_bleu(reference, generated_tokens, weights=(0.25, 0.25, 0.25, 0.25), smoothing_function=smoothing)

    return bleu_1, bleu_2, bleu_3, bleu_4


def calculate_rouge(reference_code, generated_code):
    """
    Calculate ROUGE scores for the generated code against the reference code.
    """
    reference_tokens = ' '.join(tokenize_code(reference_code))
    generated_tokens = ' '.join(tokenize_code(generated_code))

    # Initialize ROUGE scorer
    rouge = Rouge()
    scores = rouge.get_scores(generated_tokens, reference_tokens, avg=True)
    return scores


def read_code_file(file_path):
    """Read Solidity code from a file."""
    with open(file_path, 'r') as file:
        return file.read()


def process_directory(base_dir):
    """
    Process all subdirectories under the base directory, compute BLEU and ROUGE scores,
    and store results in a dictionary.
    """
    results = []
    for root, dirs, files in os.walk(base_dir):
        if 'GT.sol' in files:
            gt_path = os.path.join(root, 'GT.sol')
            reference_code = read_code_file(gt_path)
            reference_code = remove_comments_and_empty_lines(reference_code)

            # Generated code files
            generated_files = [
                ('gemini-1.5-pro', 'gemini-1.5-pro_generated_code.sol'),
                # ('gpt-4', 'gpt-4_generated_code.sol'),
                ('gpt-4o', 'gpt-4o_generated_code.sol'),
                ('llama3', 'llama3_generated_code.sol')
            ]

            for model_name, generated_file in generated_files:
                generated_path = os.path.join(root, generated_file)
                if os.path.exists(generated_path):
                    generated_code = read_code_file(generated_path)
                    generated_code = remove_comments_and_empty_lines(generated_code)

                    bleu_1, bleu_2, bleu_3, bleu_4 = calculate_bleu(reference_code, generated_code)
                    rouge_scores = calculate_rouge(reference_code, generated_code)

                    # Extract relevant ROUGE scores
                    rouge_1 = rouge_scores['rouge-1']['f']
                    rouge_2 = rouge_scores['rouge-2']['f']
                    rouge_l = rouge_scores['rouge-l']['f']

                    # Append results
                    results.append({
                        'Directory': os.path.basename(root),
                        'Model': model_name,
                        'BLEU-1': bleu_1,
                        'BLEU-2': bleu_2,
                        'BLEU-3': bleu_3,
                        'BLEU-4': bleu_4,
                        'ROUGE-1': rouge_1,
                        'ROUGE-2': rouge_2,
                        'ROUGE-L': rouge_l
                    })

    return results


def write_results_to_csv(results, output_file):
    """Write the comparison results to a CSV file."""
    with open(output_file, 'w', newline='') as csvfile:
        fieldnames = ['Directory', 'Model', 'BLEU-1', 'BLEU-2', 'BLEU-3', 'BLEU-4', 'ROUGE-1', 'ROUGE-2', 'ROUGE-L']
        writer = csv.DictWriter(csvfile, fieldnames=fieldnames)

        writer.writeheader()
        for row in results:
            writer.writerow(row)


if __name__ == "__main__":
    # Base directory containing Solidity contracts
    base_dir = '../contracts'

    # Process the directory and compute scores
    results = process_directory(base_dir)

    # Output to a CSV file
    output_csv = 'bleu_rouge_funcs_similarity_results_new3.csv'
    write_results_to_csv(results, output_csv)

    print(f"Results saved to {output_csv}")

